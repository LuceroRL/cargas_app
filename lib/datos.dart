import 'carga.dart';
import 'vector.dart';

// DATOS DE UNA SIMULACION
//
// Es el "paquete" que la pantalla de datos le entrega a la pantalla de
// resultados. Todo va ya validado y en unidades del SI (C y m).

class DatosSimulacion {
  final bool es2D; // false = 1D, true = 2D
  final List<Carga> cargas; // todas las cargas
  final int indiceObjetivo; // la carga sobre la que se calcula la fuerza
  final List<Vec2> puntos; // puntos donde se calcula el campo (en metros)

  const DatosSimulacion({
    required this.es2D,
    required this.cargas,
    required this.indiceObjetivo,
    required this.puntos,
  });
}