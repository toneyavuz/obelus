import AVFoundation
import Speech

actor Listener {
  private static let gathering = Duration.milliseconds(120)

  private let transcriber: DictationTranscriber
  private let analyzer: SpeechAnalyzer
  private var parts: [[String]] = []
  private var gatherer: Task<Void, Never>?

  init(locale: Locale) {
    transcriber = DictationTranscriber(
      locale: locale,
      contentHints: [.shortForm],
      transcriptionOptions: [],
      reportingOptions: [.volatileResults, .alternativeTranscriptions],
      attributeOptions: [])
    let detector = SpeechDetector(
      detectionOptions: .init(sensitivityLevel: .medium), reportResults: false)
    analyzer = SpeechAnalyzer(modules: [detector, transcriber])
  }

  func run(_ messages: AsyncStream<Message>) async throws {
    if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
      try Report.preparing.send()
      try await request.downloadAndInstall()
    }
    let natural = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber])
    guard let natural, let format = SoundFormat(target: natural) else { throw Failure.noFormat }

    let (sound, feed) = AsyncStream<AnalyzerInput>.makeStream()
    try await analyzer.start(inputSequence: sound)
    let following = Task { try await self.follow() }
    try Report.ready.send()

    for await message in messages {
      switch message {
      case .sound(let data):
        if let buffer = format.buffer(from: data) { feed.yield(AnalyzerInput(buffer: buffer)) }
      case .words(let words):
        let context = AnalysisContext()
        context.contextualStrings[.general] = words
        try await analyzer.setContext(context)
      case .forget:
        parts = []
      }
    }
    feed.finish()
    try await analyzer.finalizeAndFinishThroughEndOfInput()
    try await following.value
    gatherer?.cancel()
    reportParts()
  }

  private func follow() async throws {
    for try await result in transcriber.results {
      let text = String(result.text.characters)
      if result.isFinal {
        let others = result.alternatives.map { String($0.characters) }.filter { $0 != text }
        parts.append([text] + others)
        gather()
      } else {
        try Report.partial(text.trimmingCharacters(in: .whitespaces)).send()
      }
    }
  }

  private func gather() {
    gatherer?.cancel()
    gatherer = Task {
      guard (try? await Task.sleep(for: Self.gathering)) != nil else { return }
      reportParts()
    }
  }

  private func reportParts() {
    let count = parts.map(\.count).max() ?? 0
    var readings: [String] = []
    for index in 0..<count {
      let reading = parts.map { $0[index < $0.count ? index : 0] }.joined()
        .trimmingCharacters(in: .whitespaces)
      if !reading.isEmpty, !readings.contains(reading) { readings.append(reading) }
    }
    parts = []
    if !readings.isEmpty { try? Report.final(readings).send() }
  }

  enum Failure: Error {
    case noFormat
  }
}
