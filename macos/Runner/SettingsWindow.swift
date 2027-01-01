import Cocoa
import FlutterMacOS

// The settings have a window and an engine of their own. The two engines talk over one channel, and
// this class carries the messages of each to the other.
final class SettingsWindow: NSObject, NSWindowDelegate {
  private static let channelName = "obelus/settings"
  private static let entrypoint = "showSettings"
  private static let size = NSSize(width: 760, height: 510)

  private let program: FlutterMethodChannel
  private var page: FlutterMethodChannel?
  private var engine: FlutterEngine?
  private var window: NSWindow?

  init(messenger: FlutterBinaryMessenger) {
    program = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    super.init()
    program.setMethodCallHandler { [unowned self] call, result in
      switch call.method {
      case "open": open()
      case "dress":
        WindowDress.last = WindowDress(call.arguments)
        putOnDress()
      default: return pass(call, to: page, result)
      }
      result(nil)
    }
  }

  func close() {
    window?.close()
  }

  func windowWillClose(_ notification: Notification) {
    page?.setMethodCallHandler(nil)
    page = nil
    window?.contentViewController = nil
    window = nil
    engine?.shutDownEngine()
    engine = nil
  }

  private func open() {
    if window == nil { createWindow() }
    NSApp.activate(ignoringOtherApps: true)
    window?.makeKeyAndOrderFront(nil)
  }

  private func createWindow() {
    let engine = FlutterEngine(name: "settings", project: nil, allowHeadlessExecution: false)
    let page = FlutterMethodChannel(
      name: Self.channelName, binaryMessenger: engine.binaryMessenger)
    page.setMethodCallHandler { [unowned self] call, result in
      guard call.method == "close" else { return pass(call, to: program, result) }
      DispatchQueue.main.async { [weak self] in self?.close() }
      result(nil)
    }
    let window = SettingsPanel(
      contentRect: NSRect(origin: .zero, size: Self.size), styleMask: [.titled, .closable],
      backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.titlebarAppearsTransparent = true
    window.delegate = self
    window.contentViewController = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
    window.setContentSize(Self.size)
    window.center()
    engine.run(withEntrypoint: Self.entrypoint)
    (self.engine, self.page, self.window) = (engine, page, window)
    putOnDress()
  }

  private func putOnDress() {
    guard let window, let dress = WindowDress.last else { return }
    window.title = dress.title
    dress.put(on: window)
  }

  private func pass(
    _ call: FlutterMethodCall, to channel: FlutterMethodChannel?, _ result: @escaping FlutterResult
  ) {
    guard let channel else { return result(nil) }
    channel.invokeMethod(call.method, arguments: call.arguments, result: result)
  }
}

private final class SettingsPanel: NSWindow {
  override func performKeyEquivalent(with event: NSEvent) -> Bool {
    let keys = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
    if keys == .command, event.charactersIgnoringModifiers == "w" {
      performClose(nil)
      return true
    }
    return super.performKeyEquivalent(with: event)
  }
}
