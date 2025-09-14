import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CompassView extends StatefulWidget {
  const CompassView({super.key}); // ✅ usando super.key

  @override
  State<CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<CompassView> {
  double _direction = 0;

  @override
  void initState() {
    super.initState();
    magnetometerEvents.listen((MagnetometerEvent event) {
      // Calcular dirección en grados
      double dir = atan2(event.y, event.x) * (180 / pi);
      setState(() {
        _direction = dir;
      });
    });
  }

  /// Devuelve la dirección cardinal según los grados
  String _getCardinalDirection(double direction) {
    if (direction >= -22.5 && direction < 22.5) return "Norte";
    if (direction >= 22.5 && direction < 67.5) return "Noreste";
    if (direction >= 67.5 && direction < 112.5) return "Este";
    if (direction >= 112.5 && direction < 157.5) return "Sureste";
    if (direction >= 157.5 || direction < -157.5) return "Sur";
    if (direction >= -157.5 && direction < -112.5) return "Suroeste";
    if (direction >= -112.5 && direction < -67.5) return "Oeste";
    return "Noroeste";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Brújula")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Carátula de la brújula
            Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Dibujar marcas y cardinales
                  CustomPaint(
                    size: const Size(250, 250),
                    painter: CompassPainter(),
                  ),
                  // Flecha que rota
                  Transform.rotate(
                    angle: ((_direction) * (pi / 180) * -1),
                    child: const Icon(
                      Icons.navigation,
                      size: 100,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Mostrar grados
            Text(
              "${_direction.toStringAsFixed(2)}°",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            // Mostrar dirección cardinal
            Text(
              _getCardinalDirection(_direction),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pintor personalizado para la carátula
class CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Dibujar marcas cada 15°
    for (int i = 0; i < 360; i += 15) {
      double angle = (i * pi / 180);
      double x1 = center.dx + radius * cos(angle);
      double y1 = center.dy + radius * sin(angle);
      double x2 = center.dx + (radius - (i % 90 == 0 ? 20 : 10)) * cos(angle);
      double y2 = center.dy + (radius - (i % 90 == 0 ? 20 : 10)) * sin(angle);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);

      // Letras cardinales cada 90°
      if (i % 90 == 0) {
        String text = "";
        switch (i) {
          case 0:
            text = "E"; // Este
            break;
          case 90:
            text = "S"; // Sur
            break;
          case 180:
            text = "W"; // Oeste
            break;
          case 270:
            text = "N"; // Norte
            break;
        }

        final textPainter = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: text == "N" ? Colors.red : Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();

        double tx =
            center.dx + (radius - 35) * cos(angle) - textPainter.width / 2;
        double ty =
            center.dy + (radius - 35) * sin(angle) - textPainter.height / 2;

        textPainter.paint(canvas, Offset(tx, ty));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
