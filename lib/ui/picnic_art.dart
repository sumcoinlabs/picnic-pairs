import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../rules/pair_rules.dart';

class BlanketBackdrop extends StatelessWidget {
  const BlanketBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BlanketPainter(), child: child);
  }
}

class _BlanketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cell = 28.0;
    final a = Paint()..color = const Color(0xFFE85D4C);
    final b = Paint()..color = const Color(0xFFFFF6E8);
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        final odd = ((x / cell).floor() + (y / cell).floor()).isOdd;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), odd ? a : b);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PicnicCardView extends StatelessWidget {
  const PicnicCardView({
    super.key,
    required this.card,
    required this.orchardTheme,
    required this.onTap,
  });

  final PicnicCard card;
  final bool orchardTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showing = card.faceUp || card.matched;
    return Semantics(
      button: true,
      label: showing ? 'Picnic card ${card.face.name}' : 'Face-down picnic card',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: showing ? const Color(0xFFFFFBF4) : const Color(0xFF3E6B8A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: card.matched
                  ? const Color(0xFF2F6F4E)
                  : const Color(0xFF5C4033),
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: showing
              ? CustomPaint(painter: PicnicFacePainter(card.face, orchardTheme))
              : const Center(
                  child: Icon(Icons.park, color: Color(0xFFFFF6E8), size: 36),
                ),
        ),
      ),
    );
  }
}

class PicnicFacePainter extends CustomPainter {
  PicnicFacePainter(this.face, this.orchardTheme);

  final PicnicFace face;
  final bool orchardTheme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final s = min(size.width, size.height);
    switch (face) {
      case PicnicFace.berry:
        _berry(canvas, c, s);
      case PicnicFace.bunny:
        _bunny(canvas, c, s);
      case PicnicFace.sandwich:
        _sandwich(canvas, c, s);
      case PicnicFace.apple:
        _apple(canvas, c, s);
      case PicnicFace.fox:
        _fox(canvas, c, s);
      case PicnicFace.bread:
        _bread(canvas, c, s);
    }
  }

  void _berry(Canvas canvas, Offset c, double s) {
    final paint = Paint()
      ..color = orchardTheme ? const Color(0xFF7B3FA0) : const Color(0xFFD7263D);
    canvas.drawCircle(c.translate(0, s * 0.06), s * 0.22, paint);
    canvas.drawCircle(c.translate(-s * 0.12, -s * 0.02), s * 0.16, paint);
    canvas.drawCircle(c.translate(s * 0.12, -s * 0.02), s * 0.16, paint);
    final leaf = Paint()..color = const Color(0xFF3E8E4F);
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, -s * 0.2), width: s * 0.22, height: s * 0.1),
      leaf,
    );
  }

  void _bunny(Canvas canvas, Offset c, double s) {
    final fur = Paint()
      ..color = orchardTheme ? const Color(0xFFD9C2A3) : const Color(0xFFF2E6D8);
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(-s * 0.1, -s * 0.2), width: s * 0.12, height: s * 0.28),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(s * 0.1, -s * 0.2), width: s * 0.12, height: s * 0.28),
      fur,
    );
    canvas.drawCircle(c.translate(0, s * 0.04), s * 0.22, fur);
    final eye = Paint()..color = const Color(0xFF3B2F2F);
    canvas.drawCircle(c.translate(-s * 0.07, 0), s * 0.025, eye);
    canvas.drawCircle(c.translate(s * 0.07, 0), s * 0.025, eye);
    canvas.drawCircle(
      c.translate(0, s * 0.08),
      s * 0.03,
      Paint()..color = const Color(0xFFE59AA8),
    );
  }

  void _sandwich(Canvas canvas, Offset c, double s) {
    final bread = Paint()..color = const Color(0xFFE0B15A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: s * 0.5, height: s * 0.36),
        const Radius.circular(10),
      ),
      bread,
    );
    canvas.drawRect(
      Rect.fromCenter(center: c, width: s * 0.46, height: s * 0.08),
      Paint()..color = const Color(0xFF7CB342),
    );
  }

  void _apple(Canvas canvas, Offset c, double s) {
    canvas.drawCircle(
      c.translate(0, s * 0.04),
      s * 0.22,
      Paint()..color = const Color(0xFFE23D3D),
    );
    canvas.drawLine(
      c.translate(0, -s * 0.16),
      c.translate(s * 0.04, -s * 0.28),
      Paint()
        ..color = const Color(0xFF6B4226)
        ..strokeWidth = 3,
    );
  }

  void _fox(Canvas canvas, Offset c, double s) {
    final fur = Paint()..color = const Color(0xFFE07A3D);
    final path = Path()
      ..moveTo(c.dx - s * 0.22, c.dy + s * 0.12)
      ..lineTo(c.dx - s * 0.16, c.dy - s * 0.2)
      ..lineTo(c.dx, c.dy - s * 0.02)
      ..lineTo(c.dx + s * 0.16, c.dy - s * 0.2)
      ..lineTo(c.dx + s * 0.22, c.dy + s * 0.12)
      ..close();
    canvas.drawPath(path, fur);
    canvas.drawCircle(c.translate(0, s * 0.08), s * 0.16, fur);
  }

  void _bread(Canvas canvas, Offset c, double s) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: s * 0.5, height: s * 0.28),
        const Radius.circular(16),
      ),
      Paint()..color = const Color(0xFFD7A15A),
    );
  }

  @override
  bool shouldRepaint(covariant PicnicFacePainter oldDelegate) {
    return oldDelegate.face != face || oldDelegate.orchardTheme != orchardTheme;
  }
}
