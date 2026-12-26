import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// How a seat is shown. Its fabric never changes colour: a ring, the ribbon tag and someone sitting
/// in it say whether it is free, taken, picked, occupied without paying or paid.
enum SeatLook { free, taken, mine, unpaid, paid }

/// A car seat seen from the front (headrest on posts, a backrest with bolsters, a cushion), all in
/// one fabric colour — the same seat the passenger app draws.
class CarSeat extends StatelessWidget {
  const CarSeat({super.key, this.state = SeatLook.free, this.fabric = AppTheme.seatFabric, this.width = 58});

  final SeatLook state;
  final Color fabric;
  final double width;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: state == SeatLook.taken ? 0.75 : 1,
    child: CustomPaint(size: Size(width, width * 64 / 58), painter: _SeatPainter(state, fabric)),
  );
}

class _SeatPainter extends CustomPainter {
  _SeatPainter(this.state, this.fabric);

  final SeatLook state;
  final Color fabric;

  static Color? ringOf(SeatLook s) => switch (s) {
    SeatLook.mine => AppTheme.accent,
    SeatLook.unpaid => AppTheme.warning,
    SeatLook.paid => AppTheme.success,
    _ => null,
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 58, size.height / 64);
    final shell = Color.lerp(fabric, Colors.black, 0.28)!;
    final light = Color.lerp(fabric, Colors.white, 0.16)!;
    final seam = Color.lerp(fabric, Colors.black, 0.4)!;
    final hi = Color.lerp(fabric, Colors.white, 0.45)!;
    final ring = ringOf(state);
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    void ringed(Path p, Color c) {
      canvas.drawPath(p, fill(c));
      if (ring != null) canvas.drawPath(p, line(ring, 3));
    }

    ringed(Path()..addRRect(RRect.fromLTRBR(19, 1, 39, 12, const Radius.circular(5))), fabric);
    canvas
      ..drawLine(const Offset(24, 12), const Offset(24, 15), line(seam, 2))
      ..drawLine(const Offset(34, 12), const Offset(34, 15), line(seam, 2));
    ringed(
      Path()
        ..moveTo(8, 17)
        ..quadraticBezierTo(8, 14, 12, 14)
        ..lineTo(46, 14)
        ..quadraticBezierTo(50, 14, 50, 17)
        ..lineTo(52, 40)
        ..lineTo(6, 40)
        ..close(),
      shell,
    );
    canvas.drawPath(
      Path()
        ..moveTo(16, 17)
        ..lineTo(42, 17)
        ..lineTo(43, 38)
        ..lineTo(15, 38)
        ..close(),
      fill(fabric),
    );
    canvas
      ..drawLine(const Offset(16, 24), const Offset(42, 24), line(seam, 1.2))
      ..drawLine(const Offset(16, 31), const Offset(43, 31), line(seam, 1.2))
      ..drawLine(const Offset(10, 19), const Offset(8.5, 38), line(hi.withValues(alpha: 0.6), 2));
    ringed(
      Path()
        ..moveTo(4, 40)
        ..lineTo(54, 40)
        ..quadraticBezierTo(56, 40, 55, 44)
        ..lineTo(53, 47)
        ..quadraticBezierTo(52, 49, 49, 49)
        ..lineTo(9, 49)
        ..quadraticBezierTo(6, 49, 5, 47)
        ..lineTo(3, 44)
        ..quadraticBezierTo(2, 40, 4, 40)
        ..close(),
      light,
    );
    if (state == SeatLook.taken || state == SeatLook.unpaid || state == SeatLook.paid) {
      canvas
        ..drawCircle(const Offset(29, 8), 7, fill(const Color(0xFF334155)))
        ..drawPath(
          Path()
            ..moveTo(15, 40)
            ..quadraticBezierTo(15, 19, 29, 18)
            ..quadraticBezierTo(43, 19, 43, 40)
            ..close(),
          fill(const Color(0xFF475569)),
        );
    }
  }

  @override
  bool shouldRepaint(_SeatPainter old) => old.state != state || old.fabric != fabric;
}

/// The seat code on a ribbon (notched ends) under the seat.
class SeatTag extends StatelessWidget {
  const SeatTag(this.text, {super.key, this.state = SeatLook.free, this.background, this.foreground, this.fontSize = 12});

  final String text;
  final SeatLook state;
  final Color? background;
  final Color? foreground;
  final double fontSize;

  static (Color, Color) colorsOf(SeatLook s) => switch (s) {
    SeatLook.free => (Colors.white, AppTheme.ink),
    SeatLook.taken => (const Color(0xFFE5E7EB), const Color(0xFF4B5563)),
    SeatLook.mine => (AppTheme.accent, AppTheme.ink),
    SeatLook.unpaid => (AppTheme.warning, const Color(0xFF1C1917)),
    SeatLook.paid => (const Color(0xFF15803D), Colors.white),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsOf(state);
    return ClipPath(
      clipper: const _RibbonClipper(),
      child: Container(
        height: 17,
        alignment: Alignment.center,
        color: background ?? bg,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(color: foreground ?? fg, fontSize: fontSize, fontWeight: FontWeight.w800, height: 1),
          ),
        ),
      ),
    );
  }
}

class _RibbonClipper extends CustomClipper<Path> {
  const _RibbonClipper();

  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width * 0.93, s.height / 2)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..lineTo(s.width * 0.07, s.height / 2)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// A seat with its ribbon tag, sized by its parent's width.
class SeatWithTag extends StatelessWidget {
  const SeatWithTag({super.key, required this.code, required this.state, this.fabric = AppTheme.seatFabric, this.tagBackground, this.tagForeground, this.tagSize = 12});

  final String code;
  final SeatLook state;
  final Color fabric;
  final Color? tagBackground;
  final Color? tagForeground;
  final double tagSize;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 58 / 64,
    child: LayoutBuilder(builder: (context, c) => Stack(children: [
      CarSeat(state: state, fabric: fabric, width: c.maxWidth),
      Positioned(
        left: 4,
        right: 4,
        bottom: 0,
        child: SeatTag(code, state: state, background: tagBackground, foreground: tagForeground, fontSize: tagSize),
      ),
    ])),
  );
}

/// The taxi seen from above, like the blue-and-white Addis minibus: windscreen at the front, the
/// driver front left, the sliding door on the right, rows A, B, C… front to back. [sideSeats] stand
/// in a column by the door from row B down. Tapping a seat calls [onTap] when it is given.
class TaxiSeatMap extends StatelessWidget {
  const TaxiSeatMap({
    super.key,
    required this.rows,
    this.sideSeats = const [],
    this.stateOf,
    this.onTap,
    this.fabric = AppTheme.seatFabric,
    this.semanticsOf,
  });

  final List<List<String>> rows;
  final List<String> sideSeats;
  final SeatLook Function(String code)? stateOf;
  final void Function(String code)? onTap;
  final Color fabric;

  /// What a screen reader says about a seat, after its code.
  final String Function(String code)? semanticsOf;

  static const _body = Color(0xFF1F5FAF);
  static const _floor = Color(0xFFD5DBE3);
  static const _glass = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final first = rows.isEmpty ? 0 : rows.first.length;
    var cols = first + 1;
    for (final r in rows.skip(1)) {
      if (r.length > cols) cols = r.length;
    }
    final total = cols + (sideSeats.isEmpty ? 0 : 1);
    final lineCount = rows.length > sideSeats.length + 1 ? rows.length : sideSeats.length + 1;

    Widget seat(String code) {
      final s = stateOf?.call(code) ?? SeatLook.free;
      final child = SeatWithTag(code: code, state: s, fabric: fabric);
      return Semantics(
        label: '${l10n.seatOf(code)}${semanticsOf == null ? '' : ', ${semanticsOf!(code)}'}',
        button: onTap != null,
        selected: s == SeatLook.mine,
        excludeSemantics: true,
        child: onTap == null
            ? child
            : GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => onTap!(code), child: child),
      );
    }

    Widget line(int i) {
      final row = i < rows.length ? rows[i] : const <String>[];
      final cells = List<Widget?>.filled(total, null);
      if (i == 0) {
        cells[0] = Semantics(
          label: l10n.seatDriver,
          excludeSemantics: true,
          child: SeatWithTag(
            code: l10n.seatDriver,
            state: SeatLook.free,
            fabric: const Color(0xFF1F2937),
            tagForeground: const Color(0xFF1F2937),
            tagSize: 10,
          ),
        );
        for (var j = 0; j < row.length; j++) {
          cells[cols - row.length + j] = seat(row[j]);
        }
      } else {
        for (var j = 0; j < row.length; j++) {
          cells[j] = seat(row[j]);
        }
        if (i - 1 < sideSeats.length) cells[total - 1] = seat(sideSeats[i - 1]);
      }
      return Padding(
        padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
        child: Row(children: [
          for (var c = 0; c < total; c++) ...[
            if (c > 0) const SizedBox(width: 6),
            Expanded(child: cells[c] ?? const SizedBox()),
          ],
        ]),
      );
    }

    Widget wheel() => Container(
      width: 14,
      height: 48,
      decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(6)),
    );

    final van = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _body,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(68), bottom: Radius.circular(30)),
        boxShadow: [BoxShadow(color: AppTheme.ink.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(60), bottom: Radius.circular(22)),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
          decoration: const BoxDecoration(
            color: _floor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(56), bottom: Radius.circular(18)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: _glass,
                borderRadius: BorderRadius.vertical(top: Radius.circular(48), bottom: Radius.circular(8)),
              ),
              child: Text(
                l10n.seatFront,
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2),
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < lineCount; i++) line(i),
            const SizedBox(height: 12),
            Container(
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 32),
              decoration: const BoxDecoration(
                color: _glass,
                borderRadius: BorderRadius.vertical(top: Radius.circular(4), bottom: Radius.circular(12)),
              ),
            ),
          ]),
        ),
      ),
    );

    // Below this the seats get too small to tap, so the taxi scrolls sideways instead of shrinking.
    final narrowest = total * 44.0 + 56;
    final map = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(top: 90, left: -8, child: wheel()),
            Positioned(top: 90, right: -8, child: wheel()),
            Positioned(bottom: 50, left: -8, child: wheel()),
            Positioned(bottom: 50, right: -8, child: wheel()),
            van,
            // The sliding door, on the right.
            Positioned(
              top: 104,
              right: -2,
              child: Container(
                width: 6,
                height: 72,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            Positioned(
              top: 130,
              right: -30,
              child: RotatedBox(
                quarterTurns: 1,
                child: Text(
                  l10n.seatDoor,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ]),
        );
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth.isFinite && c.maxWidth < narrowest) {
        return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: narrowest, child: map));
      }
      return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: total * 62.0 + 56), child: map));
    });
  }
}

/// The seat states under a seat map, each with its small seat.
class SeatLegend extends StatelessWidget {
  const SeatLegend(this.items, {super.key});

  final List<(SeatLook, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 16,
    runSpacing: 6,
    children: [
      for (final (s, label) in items)
        Row(mainAxisSize: MainAxisSize.min, children: [
          CarSeat(state: s, width: 16),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ]),
    ],
  );
}
