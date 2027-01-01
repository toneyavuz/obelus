import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgPicture;

import '../theme/file-icon-theme.dart';
import '../theme/look.dart';

const fileIconSize = 16.0;

// The letters of Seti are drawn half as large again as the place they take, as in VS Code.
const _letterShare = 1.5;

FilePicture? filePictureOf(BuildContext context, String path, {bool isFolder = false}) {
  final theme = FileIconTheme.of(context);
  final name = theme?.nameOf(path, isDark: Look.of(context).isDark, isFolder: isFolder);
  return name == null ? null : theme![name];
}

final class FileIcon extends StatelessWidget {
  const FileIcon(this.picture, {super.key});

  final FilePicture picture;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: fileIconSize,
      child: switch (picture) {
        DrawnPicture(:final svg) => SvgPicture.string(svg),
        LetterPicture(:final code, :final color) => OverflowBox(
          maxWidth: fileIconSize * _letterShare,
          maxHeight: fileIconSize * _letterShare,
          child: Text(
            String.fromCharCode(code),
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: 'Seti',
              fontSize: fileIconSize * _letterShare,
              height: 1,
              color: color,
            ),
          ),
        ),
      },
    ),
  );
}
