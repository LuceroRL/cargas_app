import 'dart:math';

import 'package:flutter/material.dart';

import 'datos.dart';
import 'fisica.dart';
import 'interpretacion.dart';
import 'tema.dart';
import 'unidades.dart';

// GRAFICA
//
// Dibuja la escena con un CustomPaint: ejes con unidades, cargas con su
// signo, fuerzas individuales, fuerza neta y el campo electrico.
//
// Este archivo NO calcula fisica propia: llama a fisica.dart
// (fuerzasSobre, camposEn, sumar) y solo se ocupa de DIBUJAR.
//
// Pasos de paint():
//   1. Calcular los limites del dibujo (que se vean todas las cargas y puntos).
//   2. Convertir metros -> pixeles (_Vista), con la MISMA escala en x e y.
//   3. Dibujar fondo, mapa, cuadricula, flechas, ejes, cargas y puntos.

/// Como se representa el campo electrico.
enum ModoCampo { vectores, mapa, ninguno }

const Color _colorFondo = Color(0xFFEAF5EE);

/// Convierte entre coordenadas del mundo (metros) y de pantalla (pixeles).
class _Vista {
  final double ox; // pixel x donde empieza el dibujo
  final double oy; // pixel y donde empieza el dibujo
  final double s; // pixeles por metro
  final double xmin, xmax, ymin, ymax; // limites en metros

  const _Vista({
    required this.ox,
    required this.oy,
    required this.s,
    required this.xmin,
    required this.xmax,
    required this.ymin,
    required this.ymax,
  });

  /// Metros -> pixeles. En pantalla la y crece hacia ABAJO, por eso se resta.
  Offset aPx(double x, double y) =>
      Offset(ox + (x - xmin) * s, oy + (ymax - y) * s);

  /// Pixeles -> metros.
  double mundoX(double px) => xmin + (px - ox) / s;
  double mundoY(double py) => ymax - (py - oy) / s;
}

class PintorEscena extends CustomPainter {
  final DatosSimulacion datos;
  final ModoCampo modoCampo;

  PintorEscena({required this.datos, required this.modoCampo});

  bool get _es2D => datos.es2D;

  @override
  void paint(Canvas canvas, Size size) {
    // Margenes para las etiquetas de los ejes.
    const izq = 46.0, der = 14.0, arriba = 12.0, abajo = 40.0;
    final w = size.width - izq - der;
    final h = size.height - arriba - abajo;
    if (w <= 40 || h <= 40) return;

    // --- 1) Limites: que quepan todas las cargas y los puntos del campo ---
    var xmin = double.infinity, xmax = -double.infinity;
    var ymin = double.infinity, ymax = -double.infinity;
    void incluir(double x, double y) {
      xmin = min(xmin, x);
      xmax = max(xmax, x);
      ymin = min(ymin, y);
      ymax = max(ymax, y);
    }

    for (final c in datos.cargas) {
      incluir(c.x, c.y);
    }
    for (final p in datos.puntos) {
      incluir(p.x, p.y);
    }
    if (!_es2D) {
      ymin = 0;
      ymax = 0;
    }

    // Si el rango es muy chico se ensancha; luego se agrega un margen.
    if (xmax - xmin < 1) {
      final c = (xmin + xmax) / 2;
      xmin = c - 0.5;
      xmax = c + 0.5;
    }
    final mx = (xmax - xmin) * 0.18;
    xmin -= mx;
    xmax += mx;
    final xspan = xmax - xmin;

    // --- 2) Escala: pixeles por metro, igual en x e y (para no deformar) ---
    final double s;
    if (_es2D) {
      if (ymax - ymin < 1) {
        final c = (ymin + ymax) / 2;
        ymin = c - 0.5;
        ymax = c + 0.5;
      }
      final my = (ymax - ymin) * 0.18;
      ymin -= my;
      ymax += my;
      s = min(w / xspan, h / (ymax - ymin));
    } else {
      s = w / xspan;
      final mitad = h / s / 2; // en 1D el eje x va en el centro
      ymin = -mitad;
      ymax = mitad;
    }

    final ancho = xspan * s;
    final alto = (ymax - ymin) * s;
    final ox = izq + (w - ancho) / 2;
    final oy = arriba + (h - alto) / 2;
    final v = _Vista(ox: ox, oy: oy, s: s, xmin: xmin, xmax: xmax, ymin: ymin, ymax: ymax);
    final plot = Rect.fromLTWH(ox, oy, ancho, alto);

    // --- 3) Dibujo ---
    canvas.drawRect(plot, Paint()..color = _colorFondo);

    canvas.save();
    canvas.clipRect(plot); // lo que se salga del cuadro no se dibuja
    if (modoCampo == ModoCampo.mapa && _es2D) _dibujarMapa(canvas, plot, v);
    _dibujarCuadricula(canvas, plot, v);
    if (modoCampo == ModoCampo.vectores) _dibujarCampo(canvas, plot, v);
    _dibujarFuerzas(canvas, plot, v);
    canvas.restore();

    canvas.drawRect(
      plot,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Paleta.texto,
    );
    _dibujarEtiquetasEjes(canvas, plot, v);
    _dibujarPuntosCampo(canvas, v);
    _dibujarCargas(canvas, v);
  }

  // ---------------------------------------------------------------------
  // Mapa de intensidad del campo
  // ---------------------------------------------------------------------

  /// Pinta el plano en celdas de 10 px. El color depende de |E| en escala
  /// logaritmica (porque cerca de una carga el campo es enorme).
  void _dibujarMapa(Canvas canvas, Rect plot, _Vista v) {
    const celda = 10.0;
    final cols = (plot.width / celda).ceil();
    final filas = (plot.height / celda).ceil();
    final logs = List<double?>.filled(cols * filas, null);
    final validos = <double>[];

    for (int j = 0; j < filas; j++) {
      for (int i = 0; i < cols; i++) {
        final cx = plot.left + (i + 0.5) * celda;
        final cy = plot.top + (j + 0.5) * celda;
        try {
          final e = sumar(camposEn(datos.cargas, v.mundoX(cx), v.mundoY(cy))).magnitud;
          if (e > 0) {
            final l = log(e) / ln10;
            logs[j * cols + i] = l;
            validos.add(l);
          }
        } on ArgumentError {
          // La celda cae justo sobre una carga: se omite.
        }
      }
    }
    if (validos.length < 2) return;

    // Se recortan los extremos (5% y 97%) para que unos pocos valores
    // enormes no apaguen los colores del resto.
    validos.sort();
    final lo = validos[(validos.length * 0.05).floor()];
    final hi = validos[min(validos.length - 1, (validos.length * 0.97).floor())];
    final rango = hi - lo <= 0 ? 1.0 : hi - lo;

    final pincel = Paint();
    for (int j = 0; j < filas; j++) {
      for (int i = 0; i < cols; i++) {
        final l = logs[j * cols + i];
        if (l == null) continue;
        final t = ((l - lo) / rango).clamp(0.0, 1.0).toDouble();
        pincel.color = _colorMapa(t);
        canvas.drawRect(
          Rect.fromLTWH(plot.left + i * celda, plot.top + j * celda, celda + 0.5, celda + 0.5),
          pincel,
        );
      }
    }
  }

  /// Escala de color (t de 0 a 1): verde claro -> amarillo -> naranja -> ambar.
  Color _colorMapa(double t) {
    const colores = [
      Color(0xFFA8D8B9),
      Color(0xFFF7DF8A),
      Color(0xFFF5A800),
      Color(0xFFB87400),
    ];
    final x = t * (colores.length - 1);
    final i = min(x.floor(), colores.length - 2);
    return Color.lerp(colores[i], colores[i + 1], x - i)!;
  }

  // ---------------------------------------------------------------------
  // Cuadricula y ejes
  // ---------------------------------------------------------------------

  /// Elige un paso "bonito" (1, 2, 5 x 10^n) para unas 5 marcas.
  double _paso(double span) {
    final crudo = span / 5;
    final mag = pow(10, (log(crudo) / ln10).floor()).toDouble();
    final n = crudo / mag;
    final f = n < 1.5 ? 1 : (n < 3.5 ? 2 : (n < 7.5 ? 5 : 10));
    return f * mag;
  }

  String _etiqueta(double valor, double paso) {
    final dec = max(0, -(log(paso) / ln10).floor());
    var t = valor.toStringAsFixed(dec);
    if (t.startsWith('-') && double.parse(t) == 0) t = t.substring(1); // evita "-0"
    return t;
  }

  void _dibujarCuadricula(Canvas canvas, Rect plot, _Vista v) {
    final sobreMapa = modoCampo == ModoCampo.mapa;
    final linea = Paint()
      ..color = sobreMapa ? const Color(0x66FFFFFF) : const Color(0xFFC4E3CF)
      ..strokeWidth = 1;

    final pasoX = _paso(v.xmax - v.xmin);
    for (int i = (v.xmin / pasoX).ceil(); i <= (v.xmax / pasoX).floor(); i++) {
      final px = v.aPx(i * pasoX, 0).dx;
      canvas.drawLine(Offset(px, plot.top), Offset(px, plot.bottom), linea);
    }
    if (_es2D) {
      final pasoY = _paso(v.ymax - v.ymin);
      for (int j = (v.ymin / pasoY).ceil(); j <= (v.ymax / pasoY).floor(); j++) {
        final py = v.aPx(0, j * pasoY).dy;
        canvas.drawLine(Offset(plot.left, py), Offset(plot.right, py), linea);
      }
    }

    // Ejes x = 0 e y = 0 (mas marcados).
    final eje = Paint()
      ..color = Paleta.texto
      ..strokeWidth = 1.6;
    if (v.ymin <= 0 && v.ymax >= 0) {
      final py = v.aPx(0, 0).dy;
      canvas.drawLine(Offset(plot.left, py), Offset(plot.right, py), eje);
    }
    if (_es2D && v.xmin <= 0 && v.xmax >= 0) {
      final px = v.aPx(0, 0).dx;
      canvas.drawLine(Offset(px, plot.top), Offset(px, plot.bottom), eje);
    }
  }

  void _dibujarEtiquetasEjes(Canvas canvas, Rect plot, _Vista v) {
    final pasoX = _paso(v.xmax - v.xmin);
    for (int i = (v.xmin / pasoX).ceil(); i <= (v.xmax / pasoX).floor(); i++) {
      final px = v.aPx(i * pasoX, 0).dx;
      _texto(canvas, _etiqueta(i * pasoX, pasoX), Offset(px, plot.bottom + 4), ax: 0.5, ay: 0);
    }
    _texto(canvas, 'x (m)', Offset(plot.right, plot.bottom + 21), ax: 1, ay: 0, tam: 12, negrita: true);

    if (_es2D) {
      final pasoY = _paso(v.ymax - v.ymin);
      for (int j = (v.ymin / pasoY).ceil(); j <= (v.ymax / pasoY).floor(); j++) {
        final py = v.aPx(0, j * pasoY).dy;
        _texto(canvas, _etiqueta(j * pasoY, pasoY), Offset(plot.left - 6, py), ax: 1, ay: 0.5);
      }
      // Titulo del eje y, girado 90 grados.
      canvas.save();
      canvas.translate(11, plot.top + plot.height / 2);
      canvas.rotate(-pi / 2);
      _texto(canvas, 'y (m)', Offset.zero, ax: 0.5, ay: 0.5, tam: 12, negrita: true);
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------
  // Campo electrico en vectores
  // ---------------------------------------------------------------------

  /// Direccion (en pixeles, y hacia abajo) del campo total en (x, y) metros.
  /// Devuelve null si el punto cae sobre una carga o el campo es cero.
  Offset? _direccionCampo(double x, double y) {
    try {
      final e = sumar(camposEn(datos.cargas, x, y));
      final m = e.magnitud;
      if (m == 0) return null;
      return Offset(e.x / m, -e.y / m);
    } on ArgumentError {
      return null;
    }
  }

  /// Flechas pequenas en una cuadricula (solo 2D) y flechas grandes en los
  /// puntos que eligio el usuario. Todas muestran SOLO la direccion.
  void _dibujarCampo(Canvas canvas, Rect plot, _Vista v) {
    if (_es2D) {
      const nx = 10;
      final dx = plot.width / nx;
      final ny = max(2, (plot.height / dx).round());
      final dy = plot.height / ny;
      final largo = 0.6 * min(dx, dy);

      for (int i = 0; i < nx; i++) {
        for (int j = 0; j < ny; j++) {
          final centro = Offset(plot.left + (i + 0.5) * dx, plot.top + (j + 0.5) * dy);

          // No dibujar flechas encima de cargas ni de los puntos elegidos.
          var cerca = false;
          for (final c in datos.cargas) {
            if ((v.aPx(c.x, c.y) - centro).distance < 22) cerca = true;
          }
          for (final p in datos.puntos) {
            if ((v.aPx(p.x, p.y) - centro).distance < 16) cerca = true;
          }
          if (cerca) continue;

          final dir = _direccionCampo(v.mundoX(centro.dx), v.mundoY(centro.dy));
          if (dir == null) continue;
          _flecha(canvas, centro - dir * (largo / 2), centro + dir * (largo / 2),
              const Color(0xFF3E8F86), 1.3, 5);
        }
      }
    }

    for (final p in datos.puntos) {
      final c = v.aPx(p.x, p.y);
      final dir = _direccionCampo(p.x, p.y);
      if (dir == null) continue;
      _flecha(canvas, c, c + dir * 34, Paleta.exito, 2.6, 9);
    }
  }

  // ---------------------------------------------------------------------
  // Fuerzas sobre la carga elegida
  // ---------------------------------------------------------------------

  /// Fuerzas individuales (ambar) y fuerza neta (oscura). Aqui el LARGO de la
  /// flecha SI es proporcional a la magnitud: la mas grande mide 30% del cuadro.
  void _dibujarFuerzas(Canvas canvas, Rect plot, _Vista v) {
    final aportes = fuerzasSobre(datos.cargas, datos.indiceObjetivo);
    final neta = sumar(aportes);

    var maxMag = neta.magnitud;
    for (final a in aportes) {
      maxMag = max(maxMag, a.vector.magnitud);
    }
    if (maxMag == 0) return;

    final objetivo = datos.cargas[datos.indiceObjetivo];
    final base = v.aPx(objetivo.x, objetivo.y);
    final maxLen = 0.30 * (_es2D ? min(plot.width, plot.height) : plot.width);

    // En 1D todas las fuerzas caen sobre la misma recta, asi que se
    // dibujan una arriba de otra para que no se encimen.
    Offset inicio(int k, bool esNeta) {
      if (_es2D) return base;
      return base + Offset(0, esNeta ? -16 : -32.0 - 16.0 * k);
    }

    void dibujar(Offset tail, double fx, double fy, double mag, Color color,
        double ancho, double cabeza, String texto) {
      if (mag == 0) return;
      final dir = Offset(fx, -fy) / mag;
      final tip = tail + dir * (maxLen * mag / maxMag);
      _flecha(canvas, tail, tip, color, ancho, cabeza);
      _texto(canvas, texto, tip + Offset(dir.dx >= 0 ? 5 : -5, -4),
          ax: dir.dx >= 0 ? 0 : 1, ay: 1, tam: 11, negrita: true, color: color);
    }

    for (int k = 0; k < aportes.length; k++) {
      final a = aportes[k];
      dibujar(inicio(k, false), a.vector.x, a.vector.y, a.vector.magnitud,
          Paleta.fuerzaIndividual, 2.2, 9, 'F(${a.fuente.nombre})');
    }
    dibujar(inicio(0, true), neta.x, neta.y, neta.magnitud, Paleta.texto, 3.4, 12, 'F neta');
  }

  // ---------------------------------------------------------------------
  // Cargas y puntos
  // ---------------------------------------------------------------------

  String _textoCarga(double q) {
    final a = q.abs();
    final u = a >= 1
        ? UnidadCarga.c
        : (a >= 1e-3 ? UnidadCarga.mc : (a >= 1e-6 ? UnidadCarga.uc : UnidadCarga.nc));
    return '${q > 0 ? "+" : ""}${fmt(u.desdeCoulombs(q))} ${u.simbolo}';
  }

  void _dibujarCargas(Canvas canvas, _Vista v) {
    for (int i = 0; i < datos.cargas.length; i++) {
      final c = datos.cargas[i];
      final centro = v.aPx(c.x, c.y);
      final positiva = c.q > 0;
      final esObjetivo = i == datos.indiceObjetivo;

      canvas.drawCircle(
        centro,
        14,
        Paint()..color = (positiva ? Paleta.canarioProfundo : Paleta.verdeMar),
      );
      canvas.drawCircle(
        centro,
        14,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = esObjetivo ? 4.0 : 1.8
          ..color = Paleta.texto,
      );
      _texto(canvas, positiva ? '+' : '-', centro, ax: 0.5, ay: 0.5, tam: 18, negrita: true);

      // Etiqueta: arriba en 2D; abajo en 1D (arriba van las flechas).
      _texto(
        canvas,
        '${c.nombre}\n${_textoCarga(c.q)}', // dos lineas: ocupa menos ancho
        centro + Offset(0, _es2D ? -21 : 21),
        ax: 0.5,
        ay: _es2D ? 1 : 0,
        tam: 12,
        negrita: true,
      );
    }
  }

  void _dibujarPuntosCampo(Canvas canvas, _Vista v) {
    for (int j = 0; j < datos.puntos.length; j++) {
      final c = v.aPx(datos.puntos[j].x, datos.puntos[j].y);
      final cuadro = Rect.fromCenter(center: c, width: 9, height: 9);
      canvas.drawRect(cuadro, Paint()..color = Colors.white);
      canvas.drawRect(
        cuadro,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Paleta.exito,
      );
      _texto(canvas, 'P${j + 1}', c + const Offset(7, 7),
          ax: 0, ay: 0, tam: 11, negrita: true, color: Paleta.exito);
    }
  }

  // ---------------------------------------------------------------------
  // Utilidades de dibujo
  // ---------------------------------------------------------------------

  /// Flecha de [a] a [b]: una linea y un triangulo en la punta.
  void _flecha(Canvas canvas, Offset a, Offset b, Color color, double ancho, double cabeza) {
    final d = b - a;
    final largo = d.distance;
    if (largo < 1) return;
    final dir = d / largo;

    final pincel = Paint()
      ..color = color
      ..strokeWidth = ancho
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(a, largo > cabeza ? b - dir * (cabeza * 0.6) : a, pincel);

    final normal = Offset(-dir.dy, dir.dx);
    final base = b - dir * cabeza;
    final punta = Path()
      ..moveTo(b.dx, b.dy)
      ..lineTo(base.dx + normal.dx * cabeza * 0.45, base.dy + normal.dy * cabeza * 0.45)
      ..lineTo(base.dx - normal.dx * cabeza * 0.45, base.dy - normal.dy * cabeza * 0.45)
      ..close();
    canvas.drawPath(punta, Paint()..color = color);
  }

  /// Escribe texto. [ax] y [ay] dicen que parte del texto queda en [pos]:
  /// 0 = izquierda/arriba, 0.5 = centro, 1 = derecha/abajo.
  void _texto(
    Canvas canvas,
    String texto,
    Offset pos, {
    double ax = 0,
    double ay = 0,
    double tam = 11,
    bool negrita = false,
    Color color = Paleta.texto,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontFamily: fuenteCuerpo,
          fontSize: tam,
          color: color,
          fontWeight: negrita ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos - Offset(tp.width * ax, tp.height * ay));
  }

  @override
  bool shouldRepaint(covariant PintorEscena viejo) =>
      viejo.datos != datos || viejo.modoCampo != modoCampo;
}

/// El cuadro de la grafica, con su proporcion y su borde.
class GraficaEscena extends StatelessWidget {
  final DatosSimulacion datos;
  final ModoCampo modoCampo;

  const GraficaEscena({super.key, required this.datos, required this.modoCampo});

  /// Alto del cuadro. En 2D se ajusta a la forma de los datos (anchos o
  /// altos) para no dejar espacio vacio. Los numeros 60 y 52 son los margenes
  /// de las etiquetas de los ejes (izquierda + derecha, arriba + abajo).
  double _alto(double ancho) {
    if (!datos.es2D) return max(180.0, ancho / 2.4);

    var xmin = double.infinity, xmax = -double.infinity;
    var ymin = double.infinity, ymax = -double.infinity;
    void incluir(double x, double y) {
      xmin = min(xmin, x);
      xmax = max(xmax, x);
      ymin = min(ymin, y);
      ymax = max(ymax, y);
    }

    for (final c in datos.cargas) {
      incluir(c.x, c.y);
    }
    for (final p in datos.puntos) {
      incluir(p.x, p.y);
    }

    // 1.36 = el rango mas un margen de 18% por cada lado.
    final xspan = max(xmax - xmin, 1.0) * 1.36;
    final yspan = max(ymax - ymin, 1.0) * 1.36;
    final plotAncho = ancho - 60;
    final plotAlto = plotAncho * yspan / xspan;
    return (plotAlto + 52).clamp(ancho * 0.55, ancho * 1.1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        return Container(
          width: double.infinity, // ocupa todo el ancho disponible
          height: _alto(caja.maxWidth),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Paleta.texto, width: 1.5),
          ),
          child: CustomPaint(
            size: Size.infinite, // sin esto el dibujo mediria 0 de ancho
            painter: PintorEscena(datos: datos, modoCampo: modoCampo),
          ),
        );
      },
    );
  }
}

/// Leyenda: que significa cada color y cada flecha.
class LeyendaGrafica extends StatelessWidget {
  final ModoCampo modoCampo;

  const LeyendaGrafica({super.key, required this.modoCampo});

  Widget _item(Color color, String texto, {bool circulo = false, double grosor = 3}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        circulo
            ? Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Paleta.texto, width: 1.5),
                ),
              )
            : Container(width: 20, height: grosor, color: color),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _item(Paleta.canarioProfundo, 'Carga positiva', circulo: true),
            _item(Paleta.verdeMar, 'Carga negativa', circulo: true),
            _item(Paleta.fuerzaIndividual, 'Fuerza individual'),
            _item(Paleta.texto, 'Fuerza neta', grosor: 5),
            if (modoCampo == ModoCampo.vectores)
              _item(Paleta.exito, 'Campo eléctrico E (solo dirección)'),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'La carga con contorno grueso es sobre la que se calcula la fuerza. '
          'El largo de las flechas de fuerza es proporcional a su magnitud.',
          style: TextStyle(fontSize: 12, color: Paleta.textoSuave),
        ),
      ],
    );
  }
}