import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import 'verified-download.dart';

const _reportInterval = Duration(milliseconds: 250);

final class ModelFile {
  const ModelFile({required this.url, required this.bytes, required this.sha256});

  final String url;
  final int bytes;
  final String sha256;
}

const _whisper =
    'https://huggingface.co/ggerganov/whisper.cpp/resolve/'
    '5359861c739e955e79d9a303bcbc70fb988958b1';

const _accurateWhisper = ModelFile(
  url: '$_whisper/ggml-large-v3-turbo-q5_0.bin',
  bytes: 574041195,
  sha256: '394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2',
);

const _quickWhisper = ModelFile(
  url: '$_whisper/ggml-small-q5_1.bin',
  bytes: 190085487,
  sha256: 'ae85e4a935d7a567bd102fe55afc16bb595bdb618e11b2fc7591bc08120411bb',
);

final _isFastMac = Abi.current() == Abi.macosArm64;

final whisperModel = _isFastMac ? _accurateWhisper : _quickWhisper;

final whisperName = _isFastMac ? 'Whisper large-v3-turbo' : 'Whisper small';

const voiceDetectorModel = ModelFile(
  url:
      'https://huggingface.co/ggml-org/whisper-vad/resolve/'
      '9ffd54a1e1ee413ddf265af9913beaf518d1639b/ggml-silero-v6.2.0.bin',
  bytes: 885098,
  sha256: '2aa269b785eeb53a82983a20501ddf7c1d9c48e33ab63a41391ac6c9f7fb6987',
);

const _supertonic =
    'https://huggingface.co/csukuangfj2/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/resolve/'
    'cca5a0e6c96e1d2c720986bf7e75fcc81dee3ae4';

abstract final class NaturalVoiceModel {
  static const name = 'Supertonic 3';
  static const languages = {'en', 'hi', 'es', 'ar', 'fr', 'pt', 'ru', 'id', 'tr'};
  static const durationPredictor = ModelFile(
    url: '$_supertonic/duration_predictor.int8.onnx',
    bytes: 3700147,
    sha256: 'c3eb91414d5ff8a7a239b7fe9e34e7e2bf8a8140d8375ffb14718b1c639325db',
  );
  static const textEncoder = ModelFile(
    url: '$_supertonic/text_encoder.int8.onnx',
    bytes: 36416150,
    sha256: 'c7befd5ea8c3119769e8a6c1486c4edc6a3bc8365c67621c881bbb774b9902ff',
  );
  static const vectorEstimator = ModelFile(
    url: '$_supertonic/vector_estimator.int8.onnx',
    bytes: 78400833,
    sha256: '20cd86fa5c6effedfda0e7cffe5b0569ca401c440a0c3a1d72bf39286c0db3fd',
  );
  static const vocoder = ModelFile(
    url: '$_supertonic/vocoder.int8.onnx',
    bytes: 25991073,
    sha256: 'e923d60f53f95eb1ce235f1dc33ec56d9c057823c96fa6f8acf98f32b0da6152',
  );
  static const settings = ModelFile(
    url: '$_supertonic/tts.json',
    bytes: 8253,
    sha256: '42078d3aef1cd43ab43021f3c54f47d2d75ceb4e75f627f118890128b06a0d09',
  );
  static const letters = ModelFile(
    url: '$_supertonic/unicode_indexer.bin',
    bytes: 262144,
    sha256: '8402ca48e5189a8950138580b0fff64db6f072f24ac07cd54ba8b2fbb9883b30',
  );
  static const speakers = ModelFile(
    url: '$_supertonic/voice.bin',
    bytes: 517168,
    sha256: '67d5209b0ee8ce6c74105ffbe12fe6a7628aea3b4ba2fcb308a4a67938a93ce8',
  );

  static const files = [
    durationPredictor,
    textEncoder,
    vectorEstimator,
    vocoder,
    settings,
    letters,
    speakers,
  ];
}

sealed class SpeechModelState {
  const SpeechModelState();
}

final class ModelAbsent extends SpeechModelState {
  const ModelAbsent({this.hasFailed = false});

  final bool hasFailed;
}

final class ModelDownloading extends SpeechModelState {
  const ModelDownloading(this.receivedBytes);

  final int receivedBytes;
}

final class ModelReady extends SpeechModelState {
  const ModelReady();
}

typedef _Job = ({List<(ModelFile, String)> files, SendPort messages});

Future<void> _fetch(_Job job) async {
  final orders = ReceivePort();
  final cancelled = orders.first;
  job.messages.send(orders.sendPort);
  var received = 0;
  final sinceReport = Stopwatch()..start();
  for (final (file, target) in job.files) {
    await downloadVerified(
      file.url,
      target,
      expectedSha256: file.sha256,
      cancelled: cancelled,
      onBytes: (count) {
        received += count;
        if (sinceReport.elapsed < _reportInterval) return;
        sinceReport.reset();
        job.messages.send(received);
      },
    );
  }
  Isolate.exit();
}

final class _Fetching {
  _Fetching(this.files);

  final List<(ModelFile, String)> files;
  SendPort? _worker;
  bool isCancelled = false;

  Stream<int> run() async* {
    final messages = ReceivePort();
    await Isolate.spawn(
      _fetch,
      (files: files, messages: messages.sendPort),
      onError: messages.sendPort,
      onExit: messages.sendPort,
    );
    await for (final message in messages) {
      if (message is SendPort) {
        _worker = message;
        if (isCancelled) cancel();
      } else if (message is int) {
        yield message;
      } else {
        return;
      }
    }
  }

  void cancel() {
    isCancelled = true;
    _worker?.send(null);
  }
}

final class SpeechModel {
  SpeechModel(this.folder, {List<ModelFile>? files})
    : files = files ?? [whisperModel, voiceDetectorModel, ...NaturalVoiceModel.files];

  final String folder;
  final List<ModelFile> files;
  final StreamController<SpeechModelState> _changes = StreamController.broadcast(sync: true);
  late SpeechModelState _state = _stateOnDisk();
  _Fetching? _fetching;
  Future<void>? _downloading;

  Stream<SpeechModelState> get changes => _changes.stream;

  SpeechModelState get state => _state;

  int get totalBytes => _sizeOf(files);

  int get missingBytes => _sizeOf(files.whereNot(_has).toList());

  String pathOf(ModelFile file) => p.join(folder, '${file.sha256}${p.extension(file.url)}');

  Future<void> download() async {
    if (_state is ModelAbsent) await (_downloading = _download());
  }

  Future<void> remove() async {
    _fetching?.cancel();
    await _downloading;
    final kept = Directory(folder);
    if (await kept.exists()) await kept.delete(recursive: true);
    _change(const ModelAbsent());
  }

  Future<void> _download() async {
    final missing = files.whereNot(_has).toList();
    final present = totalBytes - _sizeOf(missing);
    final fetching = _fetching = _Fetching([for (final file in missing) (file, pathOf(file))]);
    _change(ModelDownloading(present));
    await Directory(folder).create(recursive: true);
    await for (final received in fetching.run()) {
      if (!fetching.isCancelled) _change(ModelDownloading(present + received));
    }
    _fetching = null;
    if (fetching.isCancelled) return;
    final reached = _stateOnDisk();
    _change(reached is ModelReady ? reached : const ModelAbsent(hasFailed: true));
  }

  void _change(SpeechModelState state) {
    _state = state;
    _changes.add(state);
  }

  SpeechModelState _stateOnDisk() => files.every(_has) ? const ModelReady() : const ModelAbsent();

  bool _has(ModelFile file) {
    final kept = File(pathOf(file));
    return kept.existsSync() && kept.lengthSync() == file.bytes;
  }

  static int _sizeOf(List<ModelFile> files) => files.map((file) => file.bytes).sum;
}
