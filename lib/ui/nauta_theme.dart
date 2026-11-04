import 'package:flutter/material.dart';

const List<String> iconOptions = [
  'Public',
  'Home',
  'Work',
  'Person',
  'Star',
  'Favorite',
  'Language',
  'Wifi',
];

const List<int> availableColors = [
  0xFF5A78FF,
  0xFF4CAF50,
  0xFFFF9800,
  0xFF9C27B0,
  0xFFE91E63,
  0xFF00BCD4,
  0xFF607D8B,
  0xFF795548,
];

IconData getIconByName(String name) {
  switch (name) {
    case 'Public':
      return Icons.public;
    case 'Home':
      return Icons.home;
    case 'Work':
      return Icons.work;
    case 'Person':
      return Icons.person;
    case 'Star':
      return Icons.star;
    case 'Favorite':
      return Icons.favorite;
    case 'Language':
      return Icons.language;
    case 'Wifi':
      return Icons.wifi;
    default:
      return Icons.public;
  }
}

class NautaTheme {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF0F4F8),
    scrollbarTheme: const ScrollbarThemeData(
      thumbVisibility: WidgetStatePropertyAll(true),
    ),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF5A78FF),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE4EBFF),
      onPrimaryContainer: Color(0xFF152A7B),
      surface: Color(0xFFF0F4F8),
      onSurface: Color(0xFF2C3E50),
      error: Color(0xFFFF5E5E),
      errorContainer: Color(0xFFFFE4E4),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF1A1C23),
    scrollbarTheme: const ScrollbarThemeData(
      thumbVisibility: WidgetStatePropertyAll(true),
    ),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF829FFF),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFF2A3C7B),
      onPrimaryContainer: Color(0xFFD4DEFF),
      surface: Color(0xFF1A1C23),
      onSurface: Color(0xFFE2E8F0),
      error: Color(0xFFFF6B6B),
      errorContainer: Color(0xFF4A1E1E),
    ),
  );
}

class CuteRouterGraphic extends StatelessWidget {
  final double height;

  const CuteRouterGraphic({
    super.key,
    this.height = 180.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Center(
        child: AspectRatio(
          aspectRatio: 200 / 160,
          child: CustomPaint(
            painter: _CuteRouterPainter(),
          ),
        ),
      ),
    );
  }
}

class _CuteRouterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 200.0;
    final sy = size.height / 160.0;

    canvas.save();
    canvas.scale(sx, sy);

    // Base Shadow: M 40,130 C 40,140 160,140 160,130 C 160,120 40,120 40,130 Z
    final baseShadowPath = Path()
      ..moveTo(40, 130)
      ..cubicTo(40, 140, 160, 140, 160, 130)
      ..cubicTo(160, 120, 40, 120, 40, 130)
      ..close();
    canvas.drawPath(
      baseShadowPath,
      Paint()..color = const Color(0x1A000000),
    );

    // Antenna Left: M 65,100 L 55,40 C 53,30 67,30 69,40 L 75,100 Z
    final antennaLeftPath = Path()
      ..moveTo(65, 100)
      ..lineTo(55, 40)
      ..cubicTo(53, 30, 67, 30, 69, 40)
      ..lineTo(75, 100)
      ..close();
    canvas.drawPath(
      antennaLeftPath,
      Paint()..color = const Color(0xFFE0E5EC),
    );

    // Antenna Left Highlight: M 65,100 L 55,40 C 53,30 62,30 65,40 L 69,100 Z
    final antennaLeftHighlightPath = Path()
      ..moveTo(65, 100)
      ..lineTo(55, 40)
      ..cubicTo(53, 30, 62, 30, 65, 40)
      ..lineTo(69, 100)
      ..close();
    canvas.drawPath(
      antennaLeftHighlightPath,
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Antenna Right: M 135,100 L 145,40 C 147,30 133,30 131,40 L 125,100 Z
    final antennaRightPath = Path()
      ..moveTo(135, 100)
      ..lineTo(145, 40)
      ..cubicTo(147, 30, 133, 30, 131, 40)
      ..lineTo(125, 100)
      ..close();
    canvas.drawPath(
      antennaRightPath,
      Paint()..color = const Color(0xFFE0E5EC),
    );

    // Antenna Right Highlight: M 135,100 L 145,40 C 147,30 138,30 135,40 L 131,100 Z
    final antennaRightHighlightPath = Path()
      ..moveTo(135, 100)
      ..lineTo(145, 40)
      ..cubicTo(147, 30, 138, 30, 135, 40)
      ..lineTo(131, 100)
      ..close();
    canvas.drawPath(
      antennaRightHighlightPath,
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Router Body Background: M 40,110 C 40,85 160,85 160,110 C 160,125 40,125 40,110 Z
    final routerBodyBgPath = Path()
      ..moveTo(40, 110)
      ..cubicTo(40, 85, 160, 85, 160, 110)
      ..cubicTo(160, 125, 40, 125, 40, 110)
      ..close();
    canvas.drawPath(
      routerBodyBgPath,
      Paint()..color = const Color(0xFFE0E5EC),
    );

    // Router Body Top: M 40,105 C 40,80 160,80 160,105 C 160,115 40,115 40,105 Z
    final routerBodyTopPath = Path()
      ..moveTo(40, 105)
      ..cubicTo(40, 80, 160, 80, 160, 105)
      ..cubicTo(160, 115, 40, 115, 40, 105)
      ..close();
    canvas.drawPath(
      routerBodyTopPath,
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Power Light (Green): center (93, 105), radius 3
    canvas.drawCircle(
      const Offset(93, 105),
      3.0,
      Paint()..color = const Color(0xFF4CAF50),
    );

    // Internet Light (Blue): center (107, 105), radius 3
    canvas.drawCircle(
      const Offset(107, 105),
      3.0,
      Paint()..color = const Color(0xFF2196F3),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
