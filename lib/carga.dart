/// CARGA ELECTRICA PUNTUAL
///
/// Todo se guarda en unidades del SI:
///   q en coulombs (C), x e y en metros (m).
/// La conversion desde uC, nC, cm, etc. se hace ANTES de crear la Carga
/// (ver unidades.dart).
///
/// La carga es "inmutable": una vez creada no cambia. Si el usuario edita
/// un dato, se crea una copia nueva con copiarCon().
class Carga {
  final String nombre; // por ejemplo "q1"
  final double q; // carga CON SIGNO, en coulombs
  final double x; // posicion en x, en metros
  final double y; // posicion en y, en metros (en 1D siempre vale 0)

  const Carga({
    required this.nombre,
    required this.q,
    required this.x,
    this.y = 0,
  });

  bool get esPositiva => q > 0;
  bool get esNegativa => q < 0;

  /// Devuelve una copia cambiando solo lo que se indique.
  Carga copiarCon({String? nombre, double? q, double? x, double? y}) {
    return Carga(
      nombre: nombre ?? this.nombre,
      q: q ?? this.q,
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }
}