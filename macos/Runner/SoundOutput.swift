import CoreAudio
import FlutterMacOS

struct SoundDevice {
  static let system = SoundDevice(id: AudioObjectID(kAudioObjectSystemObject))

  let id: AudioObjectID

  static var output: SoundDevice? {
    system.value(kAudioHardwarePropertyDefaultOutputDevice).map(SoundDevice.init)
  }

  static var all: [SoundDevice] {
    let address = system.address(kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal)
    let count = system.size(of: address) / MemoryLayout<AudioObjectID>.stride
    return withUnsafeTemporaryAllocation(of: AudioObjectID.self, capacity: count) { ids in
      var address = address
      var size = UInt32(count * MemoryLayout<AudioObjectID>.stride)
      let status = AudioObjectGetPropertyData(
        system.id, &address, 0, nil, &size, ids.baseAddress!)
      return status == noErr ? ids.map(SoundDevice.init) : []
    }
  }

  var transport: UInt32 { value(kAudioDevicePropertyTransportType) ?? 0 }

  var source: UInt32 {
    value(kAudioDevicePropertyDataSource, kAudioObjectPropertyScopeOutput) ?? 0
  }

  var hasInput: Bool {
    size(of: address(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput)) > 0
  }

  // A Bluetooth headset is two devices with one address: "…:input" and "…:output".
  var hasMicrophone: Bool {
    guard let own = bluetoothAddress else { return hasInput }
    return Self.all.contains { $0.hasInput && $0.bluetoothAddress == own }
  }

  private var bluetoothAddress: Substring? {
    guard transport == kAudioDeviceTransportTypeBluetooth else { return nil }
    let name: Unmanaged<CFString>? = value(kAudioDevicePropertyDeviceUID)
    return name.map { $0.takeRetainedValue() as String }?.split(separator: ":").first
  }

  private func value<Value: BitwiseCopyable>(
    _ selector: AudioObjectPropertySelector,
    _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
  ) -> Value? {
    var address = address(selector, scope)
    var size = UInt32(MemoryLayout<Value>.size)
    return withUnsafeTemporaryAllocation(of: Value.self, capacity: 1) { value in
      let status = AudioObjectGetPropertyData(id, &address, 0, nil, &size, value.baseAddress!)
      return status == noErr ? value[0] : nil
    }
  }

  private func address(
    _ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope
  ) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(
      mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
  }

  private func size(of address: AudioObjectPropertyAddress) -> Int {
    var address = address
    var size: UInt32 = 0
    return AudioObjectGetPropertyDataSize(id, &address, 0, nil, &size) == noErr ? Int(size) : 0
  }
}

enum SoundOutput {
  static func connect(to messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "obelus/sound", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        result(call.method == "describeOutput" ? describe() : FlutterMethodNotImplemented)
      }
  }

  private static func describe() -> [String: Any]? {
    guard let output = SoundDevice.output else { return nil }
    return [
      "transport": text(output.transport),
      "source": text(output.source),
      "hasMicrophone": output.hasMicrophone,
    ]
  }

  private static func text(_ code: UInt32) -> String {
    let letters = [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: code >> $0) }.filter { $0 > 0 }
    return String(decoding: letters, as: UTF8.self)
  }
}
