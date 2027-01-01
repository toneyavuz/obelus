import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var settings: SettingsWindow?
  private var status: StatusItem?

  private static let firstSize = NSSize(width: 1360, height: 860)
  private static let smallestSize = NSSize(width: 900, height: 560)

  override func awakeFromNib() {
    let controller = FlutterViewController()
    contentViewController = controller
    controller.backgroundColor = backgroundColor
    WindowDress.last?.put(on: self)
    titlebarAppearsTransparent = true
    titleVisibility = .hidden
    styleMask.insert(.fullSizeContentView)
    minSize = Self.smallestSize
    setContentSize(Self.firstSize)
    center()
    setFrameAutosaveName("Obelus")

    RegisterGeneratedPlugins(registry: controller)
    let openedFolders = (NSApp.delegate as? AppDelegate)?.openedFolders
    openedFolders?.connect(to: controller.engine.binaryMessenger)
    SoundOutput.connect(to: controller.engine.binaryMessenger)
    CodeFonts.connect(to: controller.engine.binaryMessenger)
    settings = SettingsWindow(messenger: controller.engine.binaryMessenger)
    status = StatusItem(messenger: controller.engine.binaryMessenger)

    super.awakeFromNib()
  }

  override func close() {
    settings?.close()
    super.close()
  }
}
