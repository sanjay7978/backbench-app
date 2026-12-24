import 'package:material_ui/material_ui.dart';

/// The line icons of the design, as SVG path data on a 24 x 24 grid.
enum AppIcons {
  home('M3 11l9-8 9 8v10h-6v-6H9v6H3z'),
  folder('M3 6h6l2 2h10v11H3z'),
  calendar('M4 5h16v16H4zM4 10h16M8 3v4M16 3v4'),
  inbox('M3 13h5l2 3h4l2-3h5M5 5h14l2 8v6H3v-6z'),
  search('M4 11a7 7 0 1014 0a7 7 0 10-14 0M20 20l-4-4'),
  sliders(
    'M4 7h10M18 7h2M4 17h2M10 17h10'
    'M14 7a2 2 0 104 0a2 2 0 10-4 0M6 17a2 2 0 104 0a2 2 0 10-4 0',
  ),
  back('M15 5l-7 7 7 7'),
  forward('M9 5l7 7-7 7'),
  plus('M12 5v14M5 12h14'),
  close('M6 6l12 12M18 6L6 18'),
  check('M5 13l4 4L19 7'),
  more('M12 5h.01M12 12h.01M12 19h.01'),
  image('M3 5h18v14H3zM3 16l5-5 4 4 3-3 6 6'),
  warning('M12 3l10 18H2zM12 10v5M12 18h.01'),
  checklist('M10 7h10M10 12h10M10 17h10M4 7l1 1 2-2M4 12l1 1 2-2M4 17l1 1 2-2'),
  bell('M6 17V11a6 6 0 0112 0v6l2 2H4zM10 21h4'),
  refresh('M20 11a8 8 0 10-2 6M20 4v7h-7'),
  info('M3 12a9 9 0 1018 0a9 9 0 10-18 0M12 11v6M12 7h.01'),
  trash('M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13'),
  navigate('M3 11l18-8-8 18-2-8z'),
  pdf('M6 3h8l4 4v14H6zM14 3v4h4M9 13h6M9 17h6'),
  moon('M20 14a8 8 0 11-10-10a6 6 0 0010 10z'),
  lock('M6 11h12v10H6zM8 11V8a4 4 0 018 0v3'),
  phone('M7 3h10v18H7zM11 18h2'),
  copy('M8 8h11v13H8zM5 16V3h11'),
  note('M5 19l1-4L16 5l3 3L9 18zM4 22h16'),
  move('M3 6h6l2 2h10v11H3zM9 14h6M13 11l3 3-3 3');

  const AppIcons(this.data);
  final String data;

  /// Parsed once per icon, then reused.
  Path get path => _cache[this] ??= parseSvgPath(data);
  static final _cache = <AppIcons, Path>{};
}

/// Draws an [AppIcons] icon. Like Icon, it takes its colour and size from the
/// surrounding IconTheme (so it works inside buttons), 22 by default.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color});
  final AppIcons icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SizedBox.square(
      dimension: size ?? 22,
      child: CustomPaint(
        painter: _IconPainter(icon, color ?? theme.color ?? Colors.black),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);
  final AppIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      icon.path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}

/// Turns SVG path data into a Flutter [Path]. Supports only what the icons
/// use: M, L, H, V, A and Z, absolute (capital) or relative (small).
Path parseSvgPath(String data) {
  final path = Path();
  var i = 0;
  var pos = Offset.zero, start = Offset.zero;

  void skipSpace() {
    while (i < data.length && (data[i] == ' ' || data[i] == ',')) {
      i++;
    }
  }

  // Numbers may touch each other: "2-2" is 2 and -2, ".5.5" is .5 and .5.
  final number = RegExp(r'-?(\d+\.?\d*|\.\d+)');
  double next() {
    skipSpace();
    final m = number.matchAsPrefix(data, i);
    if (m == null) throw FormatException('Bad SVG path', data, i);
    i = m.end;
    return double.parse(m[0]!);
  }

  // Arc flags are single digits that may touch what follows: "0112" is
  // flag 0, flag 1, then 12.
  bool flag() {
    skipSpace();
    return data[i++] == '1';
  }

  bool moreNumbers() {
    skipSpace();
    return i < data.length && '-.0123456789'.contains(data[i]);
  }

  while (true) {
    skipSpace();
    if (i >= data.length) return path;
    final letter = data[i++];
    final command = letter.toUpperCase();
    final relative = letter != command;
    if (command == 'Z') {
      path.close();
      pos = start;
      continue;
    }
    var first = true;
    do {
      final from = relative ? pos : Offset.zero;
      switch (command) {
        case 'M' || 'L':
          pos = from + Offset(next(), next());
          // More pairs after an M are lines.
          if (command == 'M' && first) {
            path.moveTo(pos.dx, pos.dy);
            start = pos;
          } else {
            path.lineTo(pos.dx, pos.dy);
          }
        case 'H':
          pos = Offset(from.dx + next(), pos.dy);
          path.lineTo(pos.dx, pos.dy);
        case 'V':
          pos = Offset(pos.dx, from.dy + next());
          path.lineTo(pos.dx, pos.dy);
        case 'A':
          final radius = Radius.elliptical(next(), next());
          final rotation = next(); // degrees, like SVG
          final large = flag(), clockwise = flag();
          pos = from + Offset(next(), next());
          path.arcToPoint(
            pos,
            radius: radius,
            rotation: rotation,
            largeArc: large,
            clockwise: clockwise,
          );
        default:
          throw FormatException('Unsupported SVG command $letter', data, i);
      }
      first = false;
    } while (moreNumbers());
  }
}
