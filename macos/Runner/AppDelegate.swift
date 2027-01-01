import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  let openedFolders = OpenedFolders()

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func application(_ application: NSApplication, open urls: [URL]) {
    urls.filter(\.hasDirectoryPath).forEach { openedFolders.add($0.path) }
  }
}
