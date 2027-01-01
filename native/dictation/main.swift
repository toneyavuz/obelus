import Foundation
import Speech

guard let request = CommandLine.arguments.dropFirst().first else { exit(64) }

if request == "languages" {
  let locales = await DictationTranscriber.supportedLocales
  try Report.languages(locales.map { $0.identifier(.bcp47) }.sorted()).send()
} else {
  try await Listener(locale: Locale(identifier: request)).run(MessageReader.messages())
}
