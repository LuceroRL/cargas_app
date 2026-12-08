import 'dart:math';

import 'carga.dart';
import 'vector.dart';

/// FISICA: LEY DE COULOMB, CAMPO ELECTRICO Y SUPERPOSICION
///
/// Este archivo NO sabe nada de pantallas ni de dibujos.
/// Recibe cargas (en unidades SI) y devuelve vectores.
///
/// Formulas:
///   Fuerza:  F = k * |q1 * q2| / r^2
///   Campo:   E = k * |q| / r^2
///   Relacion: F = q * E
///   Superposicion: fuerza neta (o campo total) = suma VECTORIAL de las partes.

/// Constante de Coulomb, en N*m^2/C^2.
const double k = 8.99e9;

/// Si dos puntos estan a menos de esto (en metros), los tratamos como el
/// mismo punto. Evita dividir entre cero.
const double _distanciaMinima = 1e-9;

/// Una contribucion individual: la fuerza (o el campo) que produce UNA
/// carga fuente. Guarda la distancia porque la pantalla la muestra.
class Aporte {
  final Carga fuente; // la carga que produce el efecto
  final double r; // distancia hasta el punto, en metros
  final Vec2 vector; // la fuerza (N) o el campo (N/C), con componentes

  const Aporte({required this.fuente, required this.r, required this.vector});
}

/// Dice si dos cargas se repelen (mismo signo) o se atraen (signos opuestos).
bool sonRepulsivas(Carga a, Carga b) => a.q * b.q > 0;

/// Fuerza que la carga [fuente] ejerce sobre la carga [objetivo].
///
/// Pasos:
///  1. dx, dy = vector que va DE la fuente HACIA el objetivo.
///  2. r = distancia = raiz(dx^2 + dy^2).
///  3. magnitud = k * |q1*q2| / r^2.
///  4. direccion: si se repelen, la fuerza sobre el objetivo apunta
///     alejandose de la fuente (mismo sentido que dx, dy).
///     Si se atraen, apunta hacia la fuente (sentido contrario).
///  5. componentes = signo * magnitud * (dx/r, dy/r).
Aporte fuerzaDe(Carga fuente, Carga objetivo) {
  final dx = objetivo.x - fuente.x;
  final dy = objetivo.y - fuente.y;
  final r = sqrt(dx * dx + dy * dy);

  if (r < _distanciaMinima) {
    throw ArgumentError(
      '${fuente.nombre} y ${objetivo.nombre} estan en la misma posicion.',
    );
  }

  final magnitud = k * (fuente.q * objetivo.q).abs() / (r * r);
  final signo = sonRepulsivas(fuente, objetivo) ? 1.0 : -1.0;

  return Aporte(
    fuente: fuente,
    r: r,
    vector: Vec2(signo * magnitud * dx / r, signo * magnitud * dy / r),
  );
}

/// Fuerzas individuales sobre la carga numero [indiceObjetivo].
/// La carga NO se calcula contra si misma: se salta su propio indice.
List<Aporte> fuerzasSobre(List<Carga> cargas, int indiceObjetivo) {
  final objetivo = cargas[indiceObjetivo];
  final aportes = <Aporte>[];

  for (int i = 0; i < cargas.length; i++) {
    if (i == indiceObjetivo) continue; // no hay fuerza de una carga sobre si misma
    aportes.add(fuerzaDe(cargas[i], objetivo));
  }
  return aportes;
}

/// Campo electrico que produce la carga [fuente] en el punto (px, py).
///
/// Es igual que la fuerza, pero por "carga de prueba positiva":
///  - fuente positiva: el campo apunta ALEJANDOSE de la fuente.
///  - fuente negativa: el campo apunta HACIA la fuente.
Aporte campoDe(Carga fuente, double px, double py) {
  final dx = px - fuente.x;
  final dy = py - fuente.y;
  final r = sqrt(dx * dx + dy * dy);

  if (r < _distanciaMinima) {
    throw ArgumentError(
      'No se puede calcular el campo en la posicion de ${fuente.nombre}.',
    );
  }

  final magnitud = k * fuente.q.abs() / (r * r);
  final signo = fuente.q > 0 ? 1.0 : -1.0;

  return Aporte(
    fuente: fuente,
    r: r,
    vector: Vec2(signo * magnitud * dx / r, signo * magnitud * dy / r),
  );
}

/// Aportes de TODAS las cargas al campo en el punto (px, py).
/// Si [excluir] trae un indice, esa carga no se cuenta (sirve para calcular
/// el campo en la posicion de una carga sin contar su propio campo).
List<Aporte> camposEn(
  List<Carga> cargas,
  double px,
  double py, {
  int? excluir,
}) {
  final aportes = <Aporte>[];
  for (int i = 0; i < cargas.length; i++) {
    if (i == excluir) continue;
    aportes.add(campoDe(cargas[i], px, py));
  }
  return aportes;
}

/// SUPERPOSICION: suma vectorial de todos los aportes.
/// Sirve igual para la fuerza neta y para el campo total.
Vec2 sumar(List<Aporte> aportes) {
  Vec2 total = Vec2.cero;
  for (final a in aportes) {
    total = total + a.vector;
  }
  return total;
}

/// Relacion F = q * E: fuerza que sentiria [objetivo] dentro de un campo.
Vec2 fuerzaDesdeCampo(Carga objetivo, Vec2 campo) => campo * objetivo.q;

/// Solo para 1D: describe el sentido de una fuerza o campo en el eje x.
String sentido1D(Vec2 v) {
  if (v.x.abs() < 1e-15) return 'nulo';
  return v.x > 0 ? 'hacia la derecha (+x)' : 'hacia la izquierda (-x)';
}