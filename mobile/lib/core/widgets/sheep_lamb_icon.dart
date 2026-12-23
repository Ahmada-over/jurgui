import 'package:flutter/material.dart';

/// Icône vectorielle personnalisée représentant un agneau (jeune mouton Ladoum)
/// de profil, utilisée pour les gestations et les mises bas à la place d'un bébé humain.
class SheepLambIcon extends StatelessWidget {
  final double? size;
  final Color? color;

  const SheepLambIcon({
    super.key,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 24.0;
    final effectiveColor = color ?? iconTheme.color ?? Colors.black;

    return SizedBox(
      width: effectiveSize,
      height: effectiveSize,
      child: CustomPaint(
        painter: _SheepLambPainter(color: effectiveColor),
      ),
    );
  }
}

class _SheepLambPainter extends CustomPainter {
  final Color color;

  const _SheepLambPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.088
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // 1. Corps de l'agneau (dos légèrement arrondi, poitrail et ventre) + cou + tête busquée Ladoum
    final bodyAndHead = Path()
      // Départ bas du cou / poitrail avant
      ..moveTo(w * 0.62, h * 0.56)
      // Remonte le long du cou vers la gorge
      ..cubicTo(
        w * 0.66, h * 0.46,
        w * 0.69, h * 0.36,
        w * 0.72, h * 0.32,
      )
      // Museau busqué typique Ladoum (vers la droite)
      ..cubicTo(
        w * 0.80, h * 0.33,
        w * 0.89, h * 0.31,
        w * 0.91, h * 0.25,
      )
      ..cubicTo(
        w * 0.92, h * 0.19,
        w * 0.84, h * 0.14,
        w * 0.75, h * 0.14,
      )
      // Sommet du crâne et descente de l'encolure vers le garrot
      ..cubicTo(
        w * 0.67, h * 0.14,
        w * 0.61, h * 0.22,
        w * 0.57, h * 0.35,
      )
      // Ligne du dos (légèrement lainée / galbée) vers la croupe
      ..cubicTo(
        w * 0.44, h * 0.34,
        w * 0.28, h * 0.35,
        w * 0.20, h * 0.42,
      )
      // Croupe et cuisse arrière
      ..cubicTo(
        w * 0.15, h * 0.47,
        w * 0.16, h * 0.56,
        w * 0.23, h * 0.60,
      )
      // Ligne du ventre jusqu'au poitrail
      ..cubicTo(
        w * 0.35, h * 0.62,
        w * 0.50, h * 0.61,
        w * 0.62, h * 0.56,
      )
      ..close();

    canvas.drawPath(bodyAndHead, strokePaint);

    // 2. Oreille pendante caractéristique de l'agneau Ladoum
    final earPath = Path()
      ..moveTo(w * 0.69, h * 0.20)
      ..cubicTo(
        w * 0.61, h * 0.24,
        w * 0.58, h * 0.35,
        w * 0.63, h * 0.40,
      )
      ..cubicTo(
        w * 0.67, h * 0.38,
        w * 0.70, h * 0.28,
        w * 0.71, h * 0.22,
      );
    canvas.drawPath(earPath, strokePaint);

    // 3. Petite queue d'agneau à l'arrière
    final tailPath = Path()
      ..moveTo(w * 0.18, h * 0.44)
      ..quadraticBezierTo(w * 0.09, h * 0.48, w * 0.11, h * 0.57);
    canvas.drawPath(tailPath, strokePaint);

    // 4. Quatre pattes fines d'agneau
    // Patte arrière gauche
    canvas.drawLine(
      Offset(w * 0.23, h * 0.59),
      Offset(w * 0.21, h * 0.86),
      strokePaint,
    );
    // Patte arrière droite (légèrement décalée)
    canvas.drawLine(
      Offset(w * 0.32, h * 0.60),
      Offset(w * 0.34, h * 0.84),
      strokePaint,
    );
    // Patte avant gauche
    canvas.drawLine(
      Offset(w * 0.53, h * 0.59),
      Offset(w * 0.51, h * 0.84),
      strokePaint,
    );
    // Patte avant droite
    canvas.drawLine(
      Offset(w * 0.61, h * 0.57),
      Offset(w * 0.63, h * 0.86),
      strokePaint,
    );

    // 5. Oeil de l'agneau
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.21),
      w * 0.035,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SheepLambPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
