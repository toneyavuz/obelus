import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

final class DownloadFailure implements Exception {
  const DownloadFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

Future<void> downloadVerified(
  String url,
  String target, {
  required String expectedSha256,
  required void Function(int count) onBytes,
  required Future<void> cancelled,
}) async {
  final client = HttpClient();
  unawaited(cancelled.then((_) => client.close(force: true)));
  final draft = File('$target.part');
  try {
    final response = await (await client.getUrl(Uri.parse(url))).close();
    if (response.statusCode != HttpStatus.ok) {
      throw DownloadFailure('${response.statusCode} from $url');
    }
    final output = await draft.open(mode: FileMode.write);
    final Digest digest;
    try {
      digest = await sha256
          .bind(
            response.asyncMap((part) async {
              await output.writeFrom(part);
              onBytes(part.length);
              return Uint8List.fromList(part);
            }),
          )
          .single;
    } finally {
      await output.close();
    }
    if (digest.toString() != expectedSha256) throw DownloadFailure('unexpected content from $url');
    await draft.rename(target);
  } finally {
    client.close(force: true);
    if (await draft.exists()) await draft.delete();
  }
}
