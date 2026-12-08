import 'dart:math';

import 'package:flutter/material.dart';

import 'tema.dart';

// ONDAS DE COLORES (el "arcoiris" de la paleta)
//
// Son solo decoracion: franjas onduladas con los colores de la paleta.
// Se dibujan apilando formas: cada color se pinta DEBAJO de una curva y el
// siguiente, un poco mas abajo, tapa casi todo menos una franja.

/// Franjas del borde inferior del encabezado. La ultima franja es del color
/// del contenido (hoja), asi el encabezado "se funde" con la pantalla.
class PintorOndasEncabezado extends CustomPainter {
  /// Alto reservado para las franjas, en pixeles.
  static const double alturaBandas = 54;

  @override
  void paint(Canvas canvas, Size size) {
    const colores = [
      Paleta.canarioBrillante,
      Paleta.amarilloClaro,
      Paleta.nilo,
      Paleta.niloVerde,
      Paleta.verdeMar,
      Paleta.hoja,
    ];

    for (int i = 0; i < colores.length; i++) {
      // Todas las franjas usan la MISMA curva, cada una 9 px mas abajo.
      final base = size.height - alturaBandas + i * 9.0;
      final camino = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 4; x += 4) {
        camino.lineTo(x, base + 7 * sin(2 * pi * x / 240 + 0.8));
      }
      camino.lineTo(size.width, size.height);
      camino.close();
      canvas.drawPath(camino, Paint()..color = colores[i]);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter viejo) => false;
}

/// Ondas que suben de izquierda a derecha, abajo de la pantalla
/// (como en la imagen de referencia).
class PintorOndasFondo extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const colores = [
      Paleta.verdeMar,
      Paleta.niloVerde,
      Paleta.nilo,
      Paleta.amarilloClaro,
      Paleta.canarioBrillante,
      Paleta.canarioProfundo,
    ];
    final w = size.width;
    final h = size.height;

    for (int i = 0; i < colores.length; i++) {
      final camino = Path()..moveTo(0, h);
      for (double x = 0; x <= w; x += 4) {
        final t = x / w;
        final y = h * 0.30 + i * 14 + 22 * sin(2 * pi * t * 0.9 + 0.5) - 30 * t;
        camino.lineTo(x, y);
      }
      camino.lineTo(w, h);
      camino.close();
      canvas.drawPath(camino, Paint()..color = colores[i]);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter viejo) => false;
}

/// El fondo con ondas. Se coloca abajo del contenido.
class FondoOndas extends StatelessWidget {
  const FondoOndas({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: PintorOndasFondo(), size: Size.infinite);
  }
}