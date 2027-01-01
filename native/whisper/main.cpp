#include <whisper.h>

#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <thread>
#include <vector>

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#endif

namespace {

constexpr int kSampleRate = 16000;
constexpr int kFrameSamples = 512;
constexpr float kFramesPerSecond = static_cast<float>(kSampleRate) / kFrameSamples;
constexpr int kMostPromptTokens = 200;
constexpr std::string_view kSpeechWithoutWords = "\u2026";

struct Message {
  char type;
  std::string body;
};

std::optional<Message> readMessage() {
  uint8_t header[5];
  if (std::fread(header, 1, sizeof header, stdin) != sizeof header) return std::nullopt;
  const uint32_t length = header[1] | header[2] << 8 | header[3] << 16 | uint32_t{header[4]} << 24;
  Message message{static_cast<char>(header[0]), std::string(length, '\0')};
  if (std::fread(message.body.data(), 1, length, stdin) != length) return std::nullopt;
  return message;
}

std::string quote(std::string_view text) {
  std::string quoted = "\"";
  for (const char letter : text) {
    if (letter == '"' || letter == '\\') quoted += '\\';
    quoted += static_cast<unsigned char>(letter) < 0x20 ? ' ' : letter;
  }
  return quoted + '"';
}

void report(const std::string& line) {
  std::printf("%s\n", line.c_str());
  std::fflush(stdout);
}

void reportPartial(std::string_view text) {
  report(R"({"type":"partial","text":)" + quote(text) + "}");
}

void reportFinal(std::string_view text) {
  report(R"({"type":"final","readings":[)" + quote(text) + "]}");
}

class VoiceDetector {
 public:
  explicit VoiceDetector(const char* model)
      : context_(whisper_vad_init_from_file_with_params(model, parameters()), whisper_vad_free) {}

  bool isOpen() const { return context_ != nullptr; }

  float likelihood(const float* frame) {
    if (!whisper_vad_detect_speech_no_reset(context_.get(), frame, kFrameSamples)) return 0;
    const int count = whisper_vad_n_probs(context_.get());
    return count == 0 ? 0 : whisper_vad_probs(context_.get())[count - 1];
  }

  void forget() { whisper_vad_reset_state(context_.get()); }

 private:
  static whisper_vad_context_params parameters() {
    auto parameters = whisper_vad_default_context_params();
    parameters.n_threads = 1;
    parameters.use_gpu = false;
    return parameters;
  }

  std::unique_ptr<whisper_vad_context, decltype(&whisper_vad_free)> context_;
};

class PhraseSplitter {
 public:
  bool isSpeaking() const { return spokenFrames_ > 0; }

  std::optional<std::vector<float>> add(const float* frame, float likelihood) {
    sound_.insert(sound_.end(), frame, frame + kFrameSamples);
    if (likelihood >= (isSpeaking() ? kSpeechGoesOnAt : kSpeechStartsAt)) {
      spokenFrames_++;
      silentFrames_ = 0;
    } else if (isSpeaking()) {
      silentFrames_++;
    } else {
      if (frameCount() > kLeadFrames) sound_.erase(sound_.begin(), sound_.begin() + kFrameSamples);
      return std::nullopt;
    }
    if (silentFrames_ < kPauseFrames && frameCount() < kLongestFrames) return std::nullopt;
    const bool isPhrase = spokenFrames_ >= kShortestSpeechFrames;
    auto phrase = std::move(sound_);
    forget();
    if (!isPhrase) phrase.clear();
    return phrase;
  }

  void forget() {
    sound_.clear();
    spokenFrames_ = 0;
    silentFrames_ = 0;
  }

 private:
  static constexpr float kLeadFrames = 0.35f * kFramesPerSecond;
  static constexpr float kPauseFrames = 0.6f * kFramesPerSecond;
  static constexpr float kShortestSpeechFrames = 0.2f * kFramesPerSecond;
  static constexpr float kLongestFrames = 28 * kFramesPerSecond;
  static constexpr float kSpeechStartsAt = 0.5f;
  static constexpr float kSpeechGoesOnAt = 0.35f;

  float frameCount() const { return static_cast<float>(sound_.size() / kFrameSamples); }

  std::vector<float> sound_;
  int spokenFrames_ = 0;
  int silentFrames_ = 0;
};

class Writer {
 public:
  Writer(const char* model, std::string language)
      : context_(whisper_init_from_file_with_params(model, whisper_context_default_params()),
                 whisper_free),
        language_(std::move(language)) {}

  bool isOpen() const { return context_ != nullptr; }

  void expect(const std::string& words) {
    std::string prompt = " ";
    for (const char letter : words) {
      if (letter == '\n') prompt += ", ";
      else prompt += letter;
    }
    prompt += '.';
    prompt_.resize(prompt.size() + 1);
    const int count = whisper_tokenize(context_.get(), prompt.c_str(), prompt_.data(),
                                       static_cast<int>(prompt_.size()));
    prompt_.resize(std::clamp(count, 0, kMostPromptTokens));
  }

  std::string write(const std::vector<float>& sound) {
    auto parameters = whisper_full_default_params(WHISPER_SAMPLING_GREEDY);
    parameters.language = language_.c_str();
    parameters.n_threads = std::clamp<int>(std::thread::hardware_concurrency() / 2, 1, 8);
    parameters.no_context = true;
    parameters.no_timestamps = true;
    parameters.single_segment = true;
    parameters.suppress_nst = true;
    parameters.print_progress = false;
    parameters.print_realtime = false;
    parameters.print_timestamps = false;
    parameters.prompt_tokens = prompt_.data();
    parameters.prompt_n_tokens = static_cast<int>(prompt_.size());
    const int size = static_cast<int>(sound.size());
    if (whisper_full(context_.get(), parameters, sound.data(), size) != 0) return "";
    std::string text;
    for (int index = 0; index < whisper_full_n_segments(context_.get()); index++) {
      text += whisper_full_get_segment_text(context_.get(), index);
    }
    const auto start = text.find_first_not_of(' ');
    return start == std::string::npos ? "" : text.substr(start);
  }

 private:
  std::unique_ptr<whisper_context, decltype(&whisper_free)> context_;
  std::string language_;
  std::vector<whisper_token> prompt_;
};

class Listener {
 public:
  Listener(VoiceDetector& detector, Writer& writer) : detector_(detector), writer_(writer) {}

  void hear(const std::string& body) {
    for (size_t index = 0; index + 1 < body.size(); index += 2) {
      const auto low = static_cast<uint8_t>(body[index]);
      const auto high = static_cast<uint8_t>(body[index + 1]);
      waiting_.push_back(static_cast<int16_t>(low | high << 8) / 32768.0f);
    }
    size_t start = 0;
    for (; start + kFrameSamples <= waiting_.size(); start += kFrameSamples) {
      hearFrame(waiting_.data() + start);
    }
    waiting_.erase(waiting_.begin(), waiting_.begin() + static_cast<std::ptrdiff_t>(start));
  }

  void forget() {
    splitter_.forget();
    detector_.forget();
    waiting_.clear();
  }

 private:
  void hearFrame(const float* frame) {
    const bool wasSpeaking = splitter_.isSpeaking();
    const auto phrase = splitter_.add(frame, detector_.likelihood(frame));
    if (!wasSpeaking && splitter_.isSpeaking()) reportPartial(kSpeechWithoutWords);
    if (!phrase) return;
    const std::string text = phrase->empty() ? "" : writer_.write(*phrase);
    if (text.empty()) reportPartial("");
    else reportFinal(text);
  }

  VoiceDetector& detector_;
  Writer& writer_;
  PhraseSplitter splitter_;
  std::vector<float> waiting_;
};

}  // namespace

int main(int count, char** arguments) {
  if (count != 4) {
    std::fprintf(stderr, "usage: obelus-whisper <speech model> <voice model> <language>\n");
    return 64;
  }
#ifdef _WIN32
  _setmode(_fileno(stdin), _O_BINARY);
#endif
  whisper_log_set([](ggml_log_level, const char*, void*) {}, nullptr);
  Writer writer(arguments[1], arguments[3]);
  VoiceDetector detector(arguments[2]);
  if (!writer.isOpen() || !detector.isOpen()) return 1;
  Listener listener(detector, writer);
  report(R"({"type":"ready"})");
  while (const auto message = readMessage()) {
    if (message->type == 'S') listener.hear(message->body);
    else if (message->type == 'W') writer.expect(message->body);
    else if (message->type == 'F') listener.forget();
  }
}
