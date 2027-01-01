import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Scrollbar, Tooltip;
import 'package:obelus_core/obelus_core.dart';

import '../code/code-color.dart';
import '../code/code-line.dart';
import '../code/code-metrics.dart';
import '../code/code-paint.dart';
import '../code/code-sliver.dart';
import '../code/code-view.dart';
import '../companion/companion.dart';
import '../language/generated/copy.dart';
import '../reading/reading-provider.dart';
import '../reading/reading.dart';
import '../review/change-mark.dart';
import '../review/review-provider.dart';
import '../shared/format.dart';
import '../shared/pressable.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/walk.dart';
import 'stage-layout.dart';

const _longText = 12000;
const _lineStep = 42.0;
const _keptOnPage = 60.0;
const _litPlace = 0.3;
const _chipHeight = 30.0;
const _chipRoom = 190.0;
const _chipGap = 16.0;
const _valueGap = 28.0;

typedef _Colors = List<List<CodeToken>>;

Future<_Colors> _colorizeAside(String text, String? language) =>
    Isolate.run(() => colorize(text, language));

final class LitCode extends ConsumerStatefulWidget {
  const LitCode({required this.content, this.isPast = false, super.key});

  final FileContent content;
  final bool isPast;

  @override
  ConsumerState<LitCode> createState() => _LitCodeState();
}

final class _LitCodeState extends ConsumerState<LitCode> {
  final _scroll = ScrollController();
  late final CodeView _view = ref.read(codeViewProvider);
  late List<String> _lines = splitLines(widget.content.text);
  CodeLayout? _layout;
  _Colors? _colors;
  int? _pointedFrom;
  bool _isReadingAlone = false;
  int? _changeShown;
  StreamSubscription<ScrollStep>? _scrolling;

  @override
  void initState() {
    super.initState();
    _view.readLines = _linesInView;
    _scrolling = ref.read(readingProvider).scrolls.listen(_scrollBy);
    unawaited(_colorize());
    if (ref.read(companionLightProvider) case final light?) _bringIntoView(light);
    _returnToTopLine();
    ref.listenManual(
      visibleChangesProvider,
      (_, change) => _showFirst(change),
      fireImmediately: true,
    );
  }

  void _returnToTopLine() {
    final line = ref.read(placeProvider).topLine;
    if (line == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final layout = _layout;
      if (!mounted || layout == null || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      _scroll.jumpTo(layout.topOf(min(line, _lines.length)).clamp(0, end));
    });
  }

  void _goToChange(int direction) {
    final changes = ref.read(visibleChangesProvider);
    if (changes == null || changes.isEmpty) return;
    final starts = [for (final LineChange(:at) in changes) min(at, _lines.length)];
    final here = _changeShown ?? _lineInFocus();
    final line = direction > 0
        ? starts.where((start) => start > here).firstOrNull ?? starts.first
        : starts.where((start) => start < here).lastOrNull ?? starts.last;
    _changeShown = line;
    _bringIntoView(LineRange.single(line));
  }

  int _lineInFocus() {
    final position = _scroll.position;
    return _layout!.indexAt(position.pixels + position.viewportDimension * _litPlace) + 1;
  }

  void _showFirst(List<LineChange>? changes) {
    if (changes == null || ref.read(companionLightProvider) != null) return;
    if (ref.read(placeProvider).topLine != null) return;
    if (_scroll.hasClients && _scroll.offset > 0) return;
    if (changes.firstOrNull case final first?) {
      final line = _changeShown = min(first.at, _lines.length);
      _bringIntoView(LineRange.single(line));
    }
  }

  @override
  void didUpdateWidget(LitCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.content;
    if (old.path == widget.content.path && old.hash == widget.content.hash) return;
    if (old.path != widget.content.path && _scroll.hasClients) _scroll.jumpTo(0);
    _lines = splitLines(widget.content.text);
    _layout = null;
    _colors = null;
    _changeShown = null;
    if (old.path != widget.content.path) _returnToTopLine();
    unawaited(_colorize());
  }

  @override
  void dispose() {
    unawaited(_scrolling?.cancel());
    if (_view.readLines == _linesInView) _view.readLines = null;
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _colorize() async {
    final FileContent(:path, :text) = widget.content;
    final language = languageOf(path);
    if (text.length < _longText) {
      _colors = colorize(text, language);
      return;
    }
    final lines = _lines;
    final colors = await _colorizeAside(text, language);
    if (mounted && identical(lines, _lines)) setState(() => _colors = colors);
  }

  CodeLayout _layoutFor(double width, CodeFont font) {
    final known = _layout;
    if (known != null && known.metrics.width == width && known.metrics.font == font) {
      return known;
    }
    return _layout = CodeLayout(
      lines: _lines,
      metrics: CodeMetrics(font: font, width: width, lineCount: _lines.length),
    );
  }

  LineRange? _linesInView() {
    final layout = _layout;
    if (layout == null || !_scroll.hasClients || _lines.isEmpty) return null;
    final position = _scroll.position;
    return LineRange(
      layout.indexAt(position.pixels) + 1,
      layout.indexAt(position.pixels + position.viewportDimension) + 1,
    );
  }

  void _bringIntoView(LineRange lines) {
    WidgetsBinding.instance
      ..ensureVisualUpdate()
      ..addPostFrameCallback((_) {
        final layout = _layout;
        if (!mounted || layout == null || !_scroll.hasClients) return;
        final position = _scroll.position;
        final top = layout.topOf(lines.startLine);
        final height = layout.bottomOf(lines.endLine) - top;
        final room = position.viewportDimension;
        final place = height > room * (1 - _litPlace) ? 24.0 : room * _litPlace;
        _scrollTo(top - place);
      });
  }

  void _scrollTo(double offset) {
    final position = _scroll.position;
    final target = offset.clamp(0.0, position.maxScrollExtent);
    if ((target - position.pixels).abs() > position.viewportDimension * 3) {
      _scroll.jumpTo(target);
    } else {
      unawaited(
        _scroll.animateTo(target, duration: StageLayout.lightTime, curve: Curves.easeInOut),
      );
    }
  }

  void _readAlone() {
    if (!_isReadingAlone) setState(() => _isReadingAlone = true);
  }

  void _scrollBy(ScrollStep step) {
    if (!_scroll.hasClients) return;
    _readAlone();
    final position = _scroll.position;
    final page = position.viewportDimension - _keptOnPage;
    switch (step) {
      case ScrollStep.lineUp:
        position.jumpTo(max(position.pixels - _lineStep, 0));
      case ScrollStep.lineDown:
        position.jumpTo(min(position.pixels + _lineStep, position.maxScrollExtent));
      case ScrollStep.pageUp:
        _scrollTo(position.pixels - page);
      case ScrollStep.pageDown:
        _scrollTo(position.pixels + page);
      case ScrollStep.start:
        _scrollTo(0);
      case ScrollStep.end:
        _scrollTo(position.maxScrollExtent);
      case ScrollStep.previousChange:
        _goToChange(-1);
      case ScrollStep.nextChange:
        _goToChange(1);
    }
  }

  int _lineAt(Offset local) => _layout!.indexAt(local.dy + _scroll.offset) + 1;

  void _point(int line) {
    final from = _pointedFrom ?? line;
    ref.read(readingProvider).point(LineRange(min(from, line), max(from, line)));
  }

  void _onDown(PointerDownEvent event) {
    if (event.buttons != kPrimaryButton || widget.isPast) return;
    final line = _lineAt(event.localPosition);
    final pointed = ref.read(placeProvider).selection;
    if (HardwareKeyboard.instance.isShiftPressed && pointed != null) {
      _pointedFrom = pointed.startLine;
      return _point(line);
    }
    if (pointed == LineRange.single(line)) {
      _pointedFrom = null;
      return ref.read(readingProvider).point(null);
    }
    _pointedFrom = line;
    _point(line);
  }

  void _onMove(PointerMoveEvent event) {
    if (event.buttons == kPrimaryButton && _pointedFrom != null) {
      _point(_lineAt(event.localPosition));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(companionLightProvider, (_, light) {
      if (light == null) return;
      _bringIntoView(light);
      setState(() => _isReadingAlone = false);
    });
    final font = CodeFont.of(context);
    final light = ref.watch(companionLightProvider);
    final pointed = ref.watch(placeProvider.select((place) => place.selection));
    final notes = widget.isPast ? const <PlacedNote>[] : ref.watch(placedNotesProvider);
    final values = ref.watch(exampleValuesProvider);
    final changes = _changesByLine(ref.watch(visibleChangesProvider));
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = min(constraints.maxWidth, StageLayout.margin + StageLayout.readingWidth);
        final layout = _layoutFor(width, font);
        return Stack(
          children: [
            NotificationListener<UserScrollNotification>(
              onNotification: (notification) {
                if (notification.direction != ScrollDirection.idle) {
                  _changeShown = null;
                  _readAlone();
                }
                return false;
              },
              child: Scrollbar(
                controller: _scroll,
                child: Scrollable(
                  controller: _scroll,
                  viewportBuilder: (context, offset) => Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: width,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: _onDown,
                          onPointerMove: _onMove,
                          child: Viewport(
                            offset: offset,
                            slivers: [
                              SliverPadding(
                                padding: EdgeInsets.only(bottom: constraints.maxHeight * 0.6),
                                sliver: SliverCodeLines(
                                  layout: layout,
                                  delegate: SliverChildBuilderDelegate(
                                    childCount: _lines.length,
                                    (context, index) => _buildLine(
                                      layout,
                                      index,
                                      light: light,
                                      pointed: pointed,
                                      notes: notes,
                                      values: values,
                                      change: changes[index + 1],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (pointed != null)
              ListenableBuilder(
                listenable: _scroll,
                builder: (context, child) => Positioned(
                  top:
                      layout.topOf(pointed.startLine) -
                      _offset +
                      (layout.metrics.rowHeight - _chipHeight) / 2,
                  left: min(width + _chipGap, constraints.maxWidth - _chipRoom),
                  height: _chipHeight,
                  child: child!,
                ),
                child: _AskAboutThis(lines: pointed),
              ),
          ],
        );
      },
    );
  }

  double get _offset => _scroll.hasClients ? _scroll.offset : 0;

  Widget _buildLine(
    CodeLayout layout,
    int index, {
    required LineRange? light,
    required LineRange? pointed,
    required List<PlacedNote> notes,
    required Map<int, String> values,
    required LineChange? change,
  }) {
    final line = index + 1;
    return _LitLine(
      metrics: layout.metrics,
      line: line,
      text: _lines[index],
      tokens: _tokensAt(index),
      isLit: light?.contains(line) ?? false,
      isDim: light != null && !_isReadingAlone && !light.contains(line),
      isPointed: pointed?.contains(line) ?? false,
      notes: [
        for (final (:note, :placement) in notes)
          if (placement?.range.startLine == line) note.text,
      ],
      value: values[line],
      change: change,
    );
  }

  Map<int, LineChange> _changesByLine(List<LineChange>? changes) => {
    if (changes != null)
      for (final change in changes)
        for (var line = change.at; line < change.at + max(1, change.count); line++)
          min(line, _lines.length): change,
  };

  List<CodeToken> _tokensAt(int index) {
    final colors = _colors;
    return colors != null && index < colors.length ? colors[index] : const [];
  }
}

final class _LitLine extends StatelessWidget {
  const _LitLine({
    required this.metrics,
    required this.line,
    required this.text,
    required this.tokens,
    required this.isLit,
    required this.isDim,
    required this.isPointed,
    required this.notes,
    required this.value,
    required this.change,
  });

  final CodeMetrics metrics;
  final int line;
  final String text;
  final List<CodeToken> tokens;
  final bool isLit;
  final bool isDim;
  final bool isPointed;
  final List<String> notes;
  final String? value;
  final LineChange? change;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final look = Look.of(context);
    final isBright = isPointed || !isDim;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: CodeMetrics.markWidth,
          child: notes.isEmpty ? null : _NoteMark(notes: notes, height: metrics.rowHeight),
        ),
        SizedBox(
          width: metrics.numberWidth,
          child: Stack(
            children: [
              Positioned.fill(
                right: 14,
                child: Text(
                  '$line',
                  textAlign: TextAlign.right,
                  style: metrics.style.copyWith(
                    color: isLit
                        ? look.goldInk
                        : isPointed
                        ? look.pointEdge
                        : look.inkFaint.withValues(alpha: isDim ? 0.45 : 0.8),
                  ),
                ),
              ),
              if (change case final change?)
                Positioned(top: 0, right: 0, bottom: 0, width: 12, child: ChangeMark(change)),
            ],
          ),
        ),
        Expanded(
          child: AnimatedContainer(
            duration: StageLayout.lightTime,
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isPointed
                  ? look.pointBand
                  : isLit
                  ? look.band
                  : look.room,
              border: Border(
                left: BorderSide(
                  color: isPointed
                      ? look.pointEdge
                      : isLit
                      ? look.gold
                      : look.room,
                  width: 3,
                ),
              ),
            ),
            foregroundDecoration: BoxDecoration(
              color: isBright ? look.veil.withValues(alpha: 0) : look.veil,
            ),
            padding: const EdgeInsets.only(
              left: CodeMetrics.textLead,
              right: CodeMetrics.textTrail,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CodeLine(
                    metrics: metrics,
                    text: paintCode(text, tokens, style: metrics.style, look: look),
                  ),
                ),
                if (value != null)
                  Positioned(
                    left: metrics.endOf(text) + _valueGap,
                    bottom: 0,
                    height: metrics.rowHeight,
                    child: _ExampleValue(value, style: metrics.style),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _ExampleValue extends StatelessWidget {
  const _ExampleValue(this.value, {required this.style});

  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return TweenAnimationBuilder(
      key: ValueKey(value),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: StageLayout.lightTime,
      curve: Curves.easeOut,
      builder: (context, shown, child) => Opacity(
        opacity: shown,
        child: Transform.translate(offset: Offset(12 * (1 - shown), 0), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        margin: const EdgeInsets.symmetric(vertical: 1.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: look.gold, borderRadius: BorderRadius.circular(6)),
        child: Text(
          value,
          maxLines: 1,
          style: style.copyWith(color: look.onGold, height: 1, fontWeight: Type.medium),
        ),
      ),
    );
  }
}

final class _NoteMark extends ConsumerWidget {
  const _NoteMark({required this.notes, required this.height});

  final List<String> notes;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Tooltip(
    message: notes.join('\n'),
    constraints: const BoxConstraints(maxWidth: 360),
    child: GestureDetector(
      onTap: () => ref.read(roomProvider.notifier).enter(Room.notes),
      child: Text(
        '÷',
        textAlign: TextAlign.center,
        style: Type.body.copyWith(
          fontSize: 22,
          height: height / 22,
          fontWeight: Type.semibold,
          color: Look.of(context).gold,
        ),
      ),
    ),
  );
}

final class _AskAboutThis extends ConsumerWidget {
  const _AskAboutThis({required this.lines});

  final LineRange lines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final label = copy.stageTalkHere;
    final place = formatPlace(copy, lines);
    return Pressable(
      onPressed: () => ref
          .read(companionProvider.notifier)
          .lookAt('${ref.read(openPathProvider)!.split('/').last}, $place'),
      label: '$label, $place',
      builder: (context, {required isHovered}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isHovered ? look.person : look.pointEdge,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: Type.body.copyWith(color: look.room, fontWeight: Type.semibold),
          ),
        ),
      ),
    );
  }
}
