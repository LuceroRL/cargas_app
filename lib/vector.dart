import 'dart:math';

/// VECTOR EN 2D
///
/// Sirve para fuerzas y campos. Tiene componente x y componente y.
/// En 1D simplemente y vale 0.
class Vec2 {
  final double x;
  final double y;

  const Vec2(this.x, this.y);

  /// El vector (0, 0). Se usa como punto de partida al sumar.
  static const cero = Vec2(0, 0);

  /// Suma de vectores: componente con componente.
  /// Esto es el PRINCIPIO DE SUPERPOSICION.
  Vec2 operator +(Vec2 otro) => Vec2(x + otro.x, y + otro.y);

  /// Multiplicar un vector por un numero (por ejemplo F = q * E).
  Vec2 operator *(double numero) => Vec2(x * numero, y * numero);

  /// Magnitud (largo del vector): raiz de x^2 + y^2.
  double get magnitud => sqrt(x * x + y * y);

  /// Direccion en grados, medida desde el eje +x, contra las manecillas.
  /// 0 grados = derecha, 90 = arriba, 180 = izquierda, -90 = abajo.
  double get anguloGrados => atan2(y, x) * 180 / pi;
}