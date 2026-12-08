import 'carga.dart';
import 'vector.dart';

// VALIDACIONES
//
// Aqui se revisan los datos ANTES de calcular. Cada funcion devuelve:
//   - null  -> todo bien
//   - un texto -> el mensaje de error que se le muestra al usuario
// (excepto leerNumero, que devuelve un ResultadoNumero con valor o error).
//
// Reglas del proyecto que se cubren aqui:
//   1. Los datos deben ser numericos.
//   2. No puede haber dos cargas en la misma posicion.
//   3. No se calcula el campo en la posicion de una carga.
//   4. Minimo 2 cargas en 1D y 3 en 2D; minimo 3 puntos para el campo.
// (La regla "una carga no actua sobre si misma" esta en fisica.dart.)

/// Maximo de cargas que permite la app (para que la grafica no se sature).
const int maximoCargas = 5;

/// Cantidad minima de puntos donde se calcula el campo.
const int minimoPuntosCampo = 3;

/// Dos posiciones a menos de esta distancia (en metros) cuentan como iguales.
const double _tolerancia = 1e-9;

/// Cantidad minima de cargas segun la dimension.
int minimoCargas(bool es2D) => es2D ? 3 : 2;

/// Resultado de leer un numero escrito por el usuario:
/// trae el valor si salio bien, o un mensaje de error si salio mal.
class ResultadoNumero {
  final double? valor;
  final String? error;

  const ResultadoNumero._(this.valor, this.error);

  factory ResultadoNumero.ok(double valor) => ResultadoNumero._(valor, null);
  factory ResultadoNumero.fallo(String error) =>
      ResultadoNumero._(null, error);

  bool get esValido => error == null;
}

/// Convierte el texto de un campo a numero.
///  - [campo] es el nombre que aparece en el mensaje ("q1", "x de q2", ...).
///  - Acepta coma decimal ("1,5") y notacion cientifica ("3e-6").
///  - Si [noCero] es true, rechaza el 0 (una carga de 0 no tiene signo).
ResultadoNumero leerNumero(String texto, String campo, {bool noCero = false}) {
  final limpio = texto.trim().replaceAll(',', '.');

  if (limpio.isEmpty) {
    return ResultadoNumero.fallo('Escribe un valor en $campo.');
  }

  final valor = double.tryParse(limpio);
  // tryParse regresa null si no es numero. Tambien acepta "NaN" e
  // "Infinity", que no sirven, por eso se revisa isFinite.
  if (valor == null || !valor.isFinite) {
    return ResultadoNumero.fallo('$campo debe ser un número.');
  }

  if (noCero && valor == 0) {
    return ResultadoNumero.fallo('$campo no puede ser 0.');
  }

  return ResultadoNumero.ok(valor);
}

/// Revisa que la cantidad de cargas este entre el minimo y el maximo.
String? validarCantidadCargas(int cantidad, bool es2D) {
  final minimo = minimoCargas(es2D);
  if (cantidad < minimo) {
    return 'En ${es2D ? "2D" : "1D"} se necesitan al menos $minimo cargas.';
  }
  if (cantidad > maximoCargas) {
    return 'El máximo es $maximoCargas cargas.';
  }
  return null;
}

/// Revisa que no haya dos cargas en la misma posicion.
/// Compara cada carga con todas las que le siguen.
String? validarPosicionesDistintas(List<Carga> cargas) {
  for (int i = 0; i < cargas.length; i++) {
    for (int j = i + 1; j < cargas.length; j++) {
      final dx = cargas[i].x - cargas[j].x;
      final dy = cargas[i].y - cargas[j].y;
      if (dx.abs() < _tolerancia && dy.abs() < _tolerancia) {
        return '${cargas[i].nombre} y ${cargas[j].nombre} '
            'están en la misma posición.';
      }
    }
  }
  return null;
}

/// Revisa que el [punto] NO coincida con la posicion de ninguna carga.
/// (Justo ahi el campo no esta definido: r seria 0.)
String? validarPuntoCampo(List<Carga> cargas, Vec2 punto) {
  for (final c in cargas) {
    final dx = punto.x - c.x;
    final dy = punto.y - c.y;
    if (dx.abs() < _tolerancia && dy.abs() < _tolerancia) {
      return 'El punto (${punto.x.toStringAsFixed(2)}, '
          '${punto.y.toStringAsFixed(2)}) está sobre ${c.nombre}. '
          'El campo ahí no está definido.';
    }
  }
  return null;
}

/// Revisa la lista completa de puntos: al menos 3 y ninguno sobre una carga.
String? validarPuntosCampo(List<Carga> cargas, List<Vec2> puntos) {
  if (puntos.length < minimoPuntosCampo) {
    return 'Define al menos $minimoPuntosCampo puntos para calcular el campo.';
  }
  for (final p in puntos) {
    final error = validarPuntoCampo(cargas, p);
    if (error != null) return error;
  }
  return null;
}

/// Revisa que se haya elegido una carga valida para calcular la fuerza.
String? validarObjetivo(int? indice, int cantidadCargas) {
  if (indice == null) {
    return 'Elige la carga sobre la que se calcula la fuerza.';
  }
  if (indice < 0 || indice >= cantidadCargas) {
    return 'La carga elegida no existe.';
  }
  return null;
}