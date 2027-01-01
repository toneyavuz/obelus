import Cocoa
import FlutterMacOS

enum CodeFonts {
  static func connect(to messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "obelus/font", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        result(call.method == "listCodeFonts" ? list() : FlutterMethodNotImplemented)
      }
  }

  private static func list() -> [String] {
    let names = NSFontManager.shared.availableFontNames(with: .fixedPitchFontMask) ?? []
    let latin = CharacterSet(charactersIn: "a0_{")
    let families = names.compactMap { name -> String? in
      guard let font = NSFont(name: name, size: 12), !name.hasPrefix("."),
        latin.isSubset(of: font.coveredCharacterSet)
      else { return nil }
      return font.familyName
    }
    return Set(families).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
  }
}
