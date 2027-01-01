import FlutterMacOS

final class OpenedFolders: NSObject, FlutterStreamHandler {
  private var waiting: [String] = []
  private var sink: FlutterEventSink?

  func connect(to messenger: FlutterBinaryMessenger) {
    FlutterEventChannel(name: "obelus/folder", binaryMessenger: messenger).setStreamHandler(self)
  }

  func add(_ folder: String) {
    if let sink {
      sink(folder)
    } else {
      waiting.append(folder)
    }
  }

  func onListen(
    withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    sink = events
    waiting.forEach(events)
    waiting = []
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }
}
