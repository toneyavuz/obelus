import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../review/review-provider.dart';
import '../review/standing-bar.dart';
import '../review/standing-look.dart';
import '../setting/setting-store.dart';
import '../shared/file-icon.dart';
import '../shared/select.dart';
import '../stage/ask-line.dart';
import '../stage/stage-layout.dart';
import '../theme/file-icon-theme.dart';
import '../theme/look.dart';
import '../walk/walk.dart';
import '../walk/wayfinder.dart';
import 'board-view.dart';
import 'board.dart';
import 'caption-writer.dart';
import 'lane-view.dart';
import 'map-header.dart';
import 'map-text.dart';
import 'map-view-kind.dart';
import 'mark-view.dart';
import 'square-layout.dart';
import 'story-lanes.dart';
import 'wave-layout.dart';

const _boardShare = 0.45;
const _rowMargin = 8.0;
const _headingGap = 6.0;
const _fadeHeight = 44.0;
const _viewWidth = 150.0;
const _arrivalTime = Duration(milliseconds: 320);

final class ProjectMap extends ConsumerStatefulWidget {
  const ProjectMap({super.key});

  @override
  ConsumerState<ProjectMap> createState() => _ProjectMapState();
}

final class _ProjectMapState extends ConsumerState<ProjectMap> {
  final _hovered = ValueNotifier<String?>(null);
  final _scroll = ScrollController();

  @override
  void dispose() {
    _hovered.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Wayfinder get _wayfinder => ref.read(wayfinderProvider);

  void _openFile(String path) => unawaited(_wayfinder.visit((path: path, lines: null)));

  void _openStation(Story story, int index) {
    ref.read(walkProvider.notifier).begin(Walk(story, index: index));
    unawaited(_wayfinder.visit(story.stops[index].place));
  }

  void _openFolder(String folder) =>
      _wayfinder.openFolder(folder, name: _nameOf(Copy.of(context), folder));

  static String _nameOf(Copy copy, String name) => name == rootArea ? copy.fileRootFolder : name;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    ref.listen(roomProvider.select((state) => state.folder), (_, _) {
      _hovered.value = null;
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
    final pointed = ref.watch(roomProvider.select((state) => state.pointedPaths));
    final folder = ref.watch(roomProvider.select((state) => state.folder));
    final standings = ref.watch(standingsProvider);
    final shownStanding = ref.watch(shownStandingProvider);
    final allFiles = [
      for (final part in partsOf(ref.watch(filesToReadProvider), folder: folder)) ...part.files,
    ];
    final files = shownStanding == null
        ? allFiles
        : allFiles.where((file) => standings[file.path] == shownStanding).toList();
    final isNamed = shownStanding != null && canBeNamed(files);
    final groups = isNamed ? boardOfFiles(files) : boardOf(files, folder: folder);
    ref.watch(mapCaptionsProvider);
    final captions = ref.watch(captionsProvider);
    final stories = ref.watch(storiesProvider);
    final lanesShown = folder == null && shownStanding == null ? stories : const <Story>[];
    final query = ref.watch(askTextProvider).trim().toLowerCase();
    final marksOf = <String, List<StoryMark>>{};
    for (final (index, story) in stories.indexed) {
      for (final path in {for (final stop in story.stops) stop.path}) {
        marksOf.putIfAbsent(path, () => []).add((
          title: story.title,
          color: look.storyColor(index),
        ));
      }
    }

    final chosen = ref.watch(settingsProvider.select((settings) => settings.mapView));
    final kind = switch (chosen) {
      MapViewKind.automatic when !isNamed && isShownAsWave(files, folder) => MapViewKind.wave,
      MapViewKind.automatic => MapViewKind.names,
      _ => chosen,
    };
    final isMarked = kind != MapViewKind.names;

    String describe(String? path) {
      final file = files.where((file) => file.path == path).firstOrNull;
      if (isMarked && file != null) {
        return [
          file.path,
          copy.fileLineCount(file.lineCount),
          if (standings[path] case final standing?) nameOfStanding(copy, standing),
        ].join('   ');
      }
      if (!isMarked || path == null) return copy.mapCount(files.length);
      final inside = files.where((file) => isInFolder(file.path, path));
      return '${_nameOf(copy, path)}   ${copy.mapCount(inside.length)}';
    }

    final lit = query.isEmpty
        ? pointed
        : {
            for (final file in files)
              if (file.path.toLowerCase().contains(query)) file.path,
          };

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(StageLayout.margin - _rowMargin, 4, 40, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MapHeader(
            caption: switch (kind) {
              MapViewKind.wave => copy.mapLegend,
              MapViewKind.squares => copy.mapLegendSquares,
              _ => captions[folder],
            },
            view: Select(
              label: copy.mapView,
              width: _viewWidth,
              alignsEnd: true,
              groups: [
                for (final kinds in [
                  [MapViewKind.automatic],
                  [MapViewKind.wave, MapViewKind.squares, MapViewKind.names],
                ])
                  [for (final kind in kinds) (value: kind, name: kind.nameIn(copy))],
              ],
              chosen: chosen,
              onChosen: (kind) => ref
                  .read(settingsProvider.notifier)
                  .change((settings) => settings.copyWith(mapView: kind)),
            ),
            hovered: _hovered,
            describe: describe,
            standings: StandingBar(paths: {for (final file in allFiles) file.path}),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final Size(:width, :height) = constraints.biggest;
                final lanes = layoutStories(lanesShown, width);
                final laneRoom = min(lanes.height, height * (1 - _boardShare));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (lanesShown.isNotEmpty)
                      SizedBox(
                        height: laneRoom,
                        child: SingleChildScrollView(
                          reverse: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: LaneView(
                              stories: lanesShown,
                              lanes: lanes,
                              width: width,
                              current: ref.watch(walkProvider),
                              hovered: _hovered,
                              onStation: _openStation,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: _FadingEnd(
                        child: SingleChildScrollView(
                          controller: _scroll,
                          child: _Arrival(
                            folder: isMarked ? null : folder,
                            child: isMarked
                                ? Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: _Marks(
                                      kind: kind,
                                      files: files,
                                      folder: folder,
                                      room: Size(width, height - laneRoom),
                                      colorOf: {
                                        for (final MapEntry(key: path, value: standing)
                                            in standings.entries)
                                          path: colorOfStanding(look, standing),
                                      },
                                      pointed: lit,
                                      here: ref.watch(openPathProvider),
                                      hovered: _hovered,
                                      onFile: _openFile,
                                      onFolder: _openFolder,
                                    ),
                                  )
                                : BoardView(
                                    groups: groups,
                                    height: height - laneRoom,
                                    captions: captions,
                                    standings: standings,
                                    pointed: lit,
                                    marksOf: marksOf,
                                    here: ref.watch(openPathProvider),
                                    hovered: _hovered,
                                    onFile: _openFile,
                                    onFolder: _openFolder,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class _Marks extends StatelessWidget {
  const _Marks({
    required this.kind,
    required this.files,
    required this.folder,
    required this.room,
    required this.colorOf,
    required this.pointed,
    required this.here,
    required this.hovered,
    required this.onFile,
    required this.onFolder,
  });

  final MapViewKind kind;
  final List<FileEntry> files;
  final String? folder;
  final Size room;
  final Map<String, Color> colorOf;
  final Set<String> pointed;
  final String? here;
  final ValueNotifier<String?> hovered;
  final ValueChanged<String> onFile;
  final ValueChanged<String> onFolder;

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final look = Look.of(context);
    String nameOf(ProjectPart part) => _ProjectMapState._nameOf(copy, part.name);
    FilePicture? pictureOf(ProjectPart part) =>
        filePictureOf(context, part.path, isFolder: !part.isFile);
    const margins = 2 * MarkView.margin;
    final size = Size(room.width - margins - _rowMargin, room.height - margins);
    final layOut = kind == MapViewKind.squares ? layoutSquares : layoutWave;
    final layout = layOut(
      partsOf(files, folder: folder),
      size,
      headingWidth: (part) =>
          widthOf(headingSpan(nameOf(part), look)) +
          (pictureOf(part) == null ? 0 : fileIconSize + MarkView.iconGap) +
          _headingGap,
    );
    return Padding(
      padding: const EdgeInsets.only(left: _rowMargin - MarkView.margin),
      child: MarkView(
        layout: layout,
        kind: kind,
        top: 0,
        folder: folder,
        size: Size(size.width, max(size.height, layout.bottom)),
        nameOf: nameOf,
        pictureOf: pictureOf,
        colorOf: colorOf,
        pointed: pointed,
        here: here,
        hovered: hovered,
        onFile: onFile,
        onFolder: onFolder,
      ),
    );
  }
}

final class _FadingEnd extends StatefulWidget {
  const _FadingEnd({required this.child});

  final Widget child;

  @override
  State<_FadingEnd> createState() => _FadingEndState();
}

final class _FadingEndState extends State<_FadingEnd> {
  bool _goesOn = false;

  bool _follow(ScrollMetrics metrics) {
    final goesOn = metrics.extentAfter > 1;
    if (goesOn != _goesOn) setState(() => _goesOn = goesOn);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final room = Look.of(context).room;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) => _follow(notification.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) => _follow(notification.metrics),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _fadeHeight,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _goesOn ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [room.withValues(alpha: 0), room],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _Arrival extends StatefulWidget {
  const _Arrival({required this.folder, required this.child});

  final String? folder;
  final Widget child;

  @override
  State<_Arrival> createState() => _ArrivalState();
}

final class _ArrivalState extends State<_Arrival> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: _arrivalTime, value: 1);

  @override
  void didUpdateWidget(_Arrival oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.folder != widget.folder) _clock.forward(from: 0);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    builder: (context, child) {
      final isCalm = MediaQuery.disableAnimationsOf(context);
      final shown = isCalm ? 1.0 : Curves.easeOut.transform(_clock.value);
      return IgnorePointer(
        ignoring: _clock.isAnimating,
        child: Opacity(
          opacity: shown,
          child: Transform.translate(offset: Offset(0, 10 * (1 - shown)), child: child),
        ),
      );
    },
    child: widget.child,
  );
}
