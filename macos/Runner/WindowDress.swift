import Cocoa
import FlutterMacOS

// What a window wears until Flutter has drawn its first picture. The program tells it whenever its
// look or language changes, and it is kept for the next start.
struct WindowDress {
  private static let key = "windowDress"

  let title: String
  let isDark: Bool
  let room: Int

  init?(_ message: Any?) {
    guard let message = message as? [String: Any], let title = message["title"] as? String,
      let isDark = message["isDark"] as? Bool, let room = message["room"] as? Int
    else { return nil }
    (self.title, self.isDark, self.room) = (title, isDark, room)
  }

  static var last: WindowDress? {
    get { WindowDress(UserDefaults.standard.dictionary(forKey: key)) }
    set { UserDefaults.standard.set(newValue?.message, forKey: key) }
  }

  func put(on window: NSWindow) {
    let color = NSColor(
      srgbRed: CGFloat(room >> 16 & 0xFF) / 255, green: CGFloat(room >> 8 & 0xFF) / 255,
      blue: CGFloat(room & 0xFF) / 255, alpha: 1)
    window.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
    window.backgroundColor = color
    (window.contentViewController as? FlutterViewController)?.backgroundColor = color
  }

  private var message: [String: Any] {
    ["title": title, "isDark": isDark, "room": room]
  }
}
