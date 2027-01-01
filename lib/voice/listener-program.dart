import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

sealed class ListenerEvent {
  const ListenerEvent();
}

final class ListenerPreparing extends ListenerEvent {
  const ListenerPreparing();
}

final class ListenerReady extends ListenerEvent {
  const ListenerReady();
}

final class PartlyHeard extends ListenerEvent {
  const PartlyHeard(this.text);

  final String text;
}

final class PhraseHeard extends ListenerEvent {
  const PhraseHeard(this.readings);

  final List<String> readings;
}

final class ListenerEnded extends ListenerEvent {
  const ListenerEnded();
}

final class ListenerProgram {
  ListenerProgram._(this._process);

  static const _headerLength = 5;

  final Process _process;

  static Future<ListenerProgram> start(String program, List<String> arguments) async {
    final process = await Process.start(program, arguments);
    process.stdin.done.ignore();
    unawaited(process.stderr.drain<void>());
    return ListenerProgram._(process);
  }

  Stream<ListenerEvent> get events async* {
    final lines = _process.stdout.transform(utf8.decoder).transform(const LineSplitter());
    yield* lines.map(_read).where((event) => event != null).cast();
    yield const ListenerEnded();
  }

  void hear(Uint8List sound) => _send('S', sound);

  void expect(List<String> words) => _send('W', utf8.encode(words.join('\n')));

  void forget() => _send('F', Uint8List(0));

  Future<void> close() async {
    _process.kill();
    await _process.exitCode;
  }

  void _send(String type, Uint8List body) {
    final header = Uint8List(_headerLength);
    ByteData.sublistView(header)
      ..setUint8(0, type.codeUnitAt(0))
      ..setUint32(1, body.length, Endian.little);
    _process.stdin
      ..add(header)
      ..add(body);
  }

  static ListenerEvent? _read(String line) => switch (_decode(line)) {
    {'type': 'preparing'} => const ListenerPreparing(),
    {'type': 'ready'} => const ListenerReady(),
    {'type': 'partial', 'text': final String text} => PartlyHeard(text),
    {'type': 'final', 'readings': final List<Object?> readings} => PhraseHeard(
      readings.whereType<String>().toList(),
    ),
    _ => null,
  };

  static Object? _decode(String line) {
    try {
      return jsonDecode(line);
    } on FormatException {
      return null;
    }
  }
}
