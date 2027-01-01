import Foundation

enum Report: Encodable {
  case preparing
  case ready
  case partial(String)
  case final([String])
  case languages([String])

  private enum Key: String, CodingKey {
    case type, text, readings, languages
  }

  func encode(to encoder: Encoder) throws {
    var fields = encoder.container(keyedBy: Key.self)
    switch self {
    case .preparing:
      try fields.encode("preparing", forKey: .type)
    case .ready:
      try fields.encode("ready", forKey: .type)
    case .partial(let text):
      try fields.encode("partial", forKey: .type)
      try fields.encode(text, forKey: .text)
    case .final(let readings):
      try fields.encode("final", forKey: .type)
      try fields.encode(readings, forKey: .readings)
    case .languages(let languages):
      try fields.encode("languages", forKey: .type)
      try fields.encode(languages, forKey: .languages)
    }
  }

  func send() throws {
    var line = try JSONEncoder().encode(self)
    line.append(UInt8(ascii: "\n"))
    try FileHandle.standardOutput.write(contentsOf: line)
  }
}
