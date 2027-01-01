import Foundation

enum Message: Sendable {
  case sound(Data)
  case words([String])
  case forget
}

struct MessageReader: Sendable {
  private static let headerLength = 5

  static func messages() -> AsyncStream<Message> {
    AsyncStream { continuation in
      Thread.detachNewThread {
        while let message = next() { continuation.yield(message) }
        continuation.finish()
      }
    }
  }

  private static func next() -> Message? {
    guard let header = read(headerLength) else { return nil }
    let length = header.dropFirst().reversed().reduce(0) { $0 << 8 | Int($1) }
    guard let body = length == 0 ? Data() : read(length) else { return nil }
    switch header.first {
    case UInt8(ascii: "S"): return .sound(body)
    case UInt8(ascii: "W"):
      return .words(String(decoding: body, as: UTF8.self).split(separator: "\n").map(String.init))
    case UInt8(ascii: "F"): return .forget
    default: return nil
    }
  }

  private static func read(_ count: Int) -> Data? {
    var collected = Data()
    while collected.count < count {
      let missing = count - collected.count
      guard let part = try? FileHandle.standardInput.read(upToCount: missing), !part.isEmpty else {
        return nil
      }
      collected.append(part)
    }
    return collected
  }
}
