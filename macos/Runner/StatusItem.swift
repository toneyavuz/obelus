import Cocoa
import FlutterMacOS

final class StatusItem: NSObject {
  private static let side = 18.0

  private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "obelus/status", binaryMessenger: messenger)
    super.init()
    item.button?.image = Self.mark
    item.button?.setAccessibilityLabel("Obelus")
    channel.setMethodCallHandler { [unowned self] call, result in
      guard call.method == "show" else { return result(FlutterMethodNotImplemented) }
      show(call.arguments)
      result(nil)
    }
  }

  private func show(_ arguments: Any?) {
    let menu = NSMenu()
    for group in arguments as? [[[String: String]]] ?? [] {
      if menu.numberOfItems > 0 { menu.addItem(.separator()) }
      for entry in group {
        guard let id = entry["id"], let label = entry["label"], let key = entry["key"] else {
          continue
        }
        let choice = NSMenuItem(title: label, action: #selector(choose), keyEquivalent: key)
        choice.target = self
        choice.representedObject = id
        menu.addItem(choice)
      }
    }
    item.menu = menu
  }

  @objc private func choose(_ choice: NSMenuItem) {
    channel.invokeMethod("choose", arguments: choice.representedObject)
  }

  private static let mark: NSImage = {
    let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { _ in
      NSColor.black.set()
      let line = NSBezierPath()
      line.lineWidth = 2
      line.lineCapStyle = .round
      line.move(to: NSPoint(x: 3, y: side / 2))
      line.line(to: NSPoint(x: side - 3, y: side / 2))
      line.stroke()
      for y in [side / 2 + 4.6, side / 2 - 4.6] {
        NSBezierPath(ovalIn: NSRect(x: side / 2 - 1.6, y: y - 1.6, width: 3.2, height: 3.2)).fill()
      }
      return true
    }
    image.isTemplate = true
    return image
  }()
}
