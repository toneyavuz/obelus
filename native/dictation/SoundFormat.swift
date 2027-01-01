import AVFoundation

struct SoundFormat: Sendable {
  private static let sampleRate = 16_000.0
  private static let bytesPerSample = 2

  private let source: AVAudioFormat
  private let target: AVAudioFormat
  private let converter: AVAudioConverter?

  init?(target: AVAudioFormat) {
    guard
      let source = AVAudioFormat(
        commonFormat: .pcmFormatInt16, sampleRate: Self.sampleRate, channels: 1, interleaved: true)
    else { return nil }
    self.source = source
    self.target = target
    converter = source == target ? nil : AVAudioConverter(from: source, to: target)
  }

  func buffer(from sound: Data) -> AVAudioPCMBuffer? {
    let count = AVAudioFrameCount(sound.count / Self.bytesPerSample)
    guard count > 0, let buffer = AVAudioPCMBuffer(pcmFormat: source, frameCapacity: count),
      let samples = buffer.int16ChannelData
    else { return nil }
    buffer.frameLength = count
    sound.withUnsafeBytes { bytes in
      _ = memcpy(samples[0], bytes.baseAddress, Int(count) * Self.bytesPerSample)
    }
    return converter.flatMap { convert(buffer, with: $0) } ?? buffer
  }

  private func convert(_ buffer: AVAudioPCMBuffer, with converter: AVAudioConverter)
    -> AVAudioPCMBuffer?
  {
    let ratio = target.sampleRate / source.sampleRate
    let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up))
    guard let converted = AVAudioPCMBuffer(pcmFormat: target, frameCapacity: capacity) else {
      return nil
    }
    var isGiven = false
    converter.convert(to: converted, error: nil) { _, status in
      status.pointee = isGiven ? .noDataNow : .haveData
      isGiven = true
      return buffer
    }
    return converted
  }
}
