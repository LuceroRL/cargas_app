import 'package:flutter_test/flutter_test.dart';
import 'package:cargas_app/carga.dart';
import 'package:cargas_app/fisica.dart';
import 'package:cargas_app/interpretacion.dart';
import 'package:cargas_app/unidades.dart';
import 'package:cargas_app/vector.dart';

// PRUEBAS DE INTERPRETACION
// Para correrlas:  flutter test test/interpretacion_test.dart

void main() {
  double uc(double valor) => UnidadCarga.uc.aCoulombs(valor);

  // Cargas del Caso 2 (2D): la carga elegida es q3 (indice 2).
  final caso2 = [
    Carga(nombre: 'q1', q: uc(4), x: 0, y: 0),
    Carga(nombre: 'q2', q: uc(-3), x: 3, y: 0),
    Carga(nombre: 'q3', q: uc(2), x: 0, y: 4),
  ];

  // Cargas del Caso 1 (1D): la carga elegida es q1 (indice 0).
  final caso1 = [
    Carga(nombre: 'q1', q: uc(2), x: 0),
    Carga(nombre: 'q2', q: uc(-3), x: 0.6),
  ];

  test('fmt quita ceros sobrantes y respeta el cero', () {
    expect(fmt(0), '0');
    expect(fmt(0.6), '0.6');
    expect(fmt(4), '4');
    expect(fmt(0.14983333), '0.1498');
  });

  test('tipoInteraccion distingue repulsiva de atractiva', () {
    expect(tipoInteraccion(caso2[0], caso2[2]), contains('repulsiva'));
    expect(tipoInteraccion(caso2[1], caso2[2]), contains('atractiva'));
  });

  test('explicarFuerzaIndividual dice quien atrae o repele', () {
    final aportes = fuerzasSobre(caso2, 2);
    final deQ1 = explicarFuerzaIndividual(aportes[0], caso2[2]);
    final deQ2 = explicarFuerzaIndividual(aportes[1], caso2[2]);
    expect(deQ1, contains('q1 repele a q3'));
    expect(deQ2, contains('q2 atrae a q3'));
  });

  test('fuerza neta en 1D indica magnitud y sentido', () {
    final texto = explicarFuerzaNeta(caso1[0], fuerzasSobre(caso1, 0), false);
    expect(texto, contains('0.1498'));
    expect(texto, contains('derecha'));
  });

  test('fuerza neta en 2D indica magnitud y angulo', () {
    final texto = explicarFuerzaNeta(caso2[2], fuerzasSobre(caso2, 2), true);
    expect(texto, contains('0.00305'));
    expect(texto, contains('64.94'));
  });

  test('fuerzas que se cancelan dan fuerza neta nula', () {
    // q3 esta justo en medio de dos cargas iguales: se cancelan.
    final cargas = [
      Carga(nombre: 'q1', q: uc(1), x: -1),
      Carga(nombre: 'q2', q: uc(1), x: 1),
      Carga(nombre: 'q3', q: uc(1), x: 0),
    ];
    final texto = explicarFuerzaNeta(cargas[2], fuerzasSobre(cargas, 2), false);
    expect(texto, contains('nula'));
  });

  test('contribucionDominante explica por que q1 aporta mas', () {
    final texto = contribucionDominante(caso2[2], fuerzasSobre(caso2, 2));
    expect(texto, contains('q1'));
    expect(texto, contains('cerca'));
    expect(texto, contains('mayor carga'));
  });

  test('contribucionDominante con una sola carga no dice nada', () {
    expect(contribucionDominante(caso1[0], fuerzasSobre(caso1, 0)), '');
  });

  test('explicarCampo en 1D indica magnitud y sentido', () {
    final cargas = [
      Carga(nombre: 'q1', q: uc(4), x: 0),
      Carga(nombre: 'q2', q: uc(-3), x: 3),
    ];
    final aportes = camposEn(cargas, 1.5, 0);
    final texto = explicarCampo(const Vec2(1.5, 0), aportes, false);
    expect(texto, contains('N/C'));
    expect(texto, contains('derecha'));
  });

  test('verificarFqE confirma que F = qE', () {
    expect(verificarFqE(caso2, 2), contains('coincide'));
    expect(verificarFqE(caso2, 2), isNot(contains('NO coincide')));
  });

  test('hay textos fijos y limitaciones del modelo', () {
    expect(limitacionesModelo.length, greaterThanOrEqualTo(4));
    expect(textoSigno, isNotEmpty);
    expect(textoDistancia, isNotEmpty);
  });
}