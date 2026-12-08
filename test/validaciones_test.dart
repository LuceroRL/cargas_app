import 'package:flutter_test/flutter_test.dart';
import 'package:cargas_app/carga.dart';
import 'package:cargas_app/validaciones.dart';
import 'package:cargas_app/vector.dart';

// PRUEBAS DE VALIDACIONES
// Para correrlas:  flutter test test/validaciones_test.dart

void main() {
  group('leerNumero', () {
    test('acepta enteros, decimales y notacion cientifica', () {
      expect(leerNumero('5', 'x').valor, 5);
      expect(leerNumero('-2.5', 'x').valor, -2.5);
      expect(leerNumero(' 3e-6 ', 'q').valor, closeTo(3e-6, 1e-15));
    });

    test('acepta coma decimal', () {
      expect(leerNumero('1,5', 'x').valor, 1.5);
    });

    test('rechaza texto vacio', () {
      final r = leerNumero('   ', 'q1');
      expect(r.esValido, false);
      expect(r.error, contains('q1'));
    });

    test('rechaza letras y numeros mal escritos', () {
      expect(leerNumero('abc', 'x').esValido, false);
      expect(leerNumero('1,2,3', 'x').esValido, false);
      expect(leerNumero('3 m', 'x').esValido, false);
    });

    test('rechaza NaN e Infinity', () {
      expect(leerNumero('NaN', 'x').esValido, false);
      expect(leerNumero('Infinity', 'x').esValido, false);
    });

    test('con noCero rechaza el 0 pero acepta otros valores', () {
      expect(leerNumero('0', 'q1', noCero: true).esValido, false);
      expect(leerNumero('0', 'x').esValido, true);
      expect(leerNumero('-4', 'q1', noCero: true).esValido, true);
    });
  });

  group('cantidad de cargas', () {
    test('1D necesita al menos 2', () {
      expect(validarCantidadCargas(1, false), isNotNull);
      expect(validarCantidadCargas(2, false), isNull);
    });

    test('2D necesita al menos 3', () {
      expect(validarCantidadCargas(2, true), isNotNull);
      expect(validarCantidadCargas(3, true), isNull);
    });

    test('no pasa del maximo', () {
      expect(validarCantidadCargas(maximoCargas, true), isNull);
      expect(validarCantidadCargas(maximoCargas + 1, true), isNotNull);
    });
  });

  group('posiciones de las cargas', () {
    test('detecta dos cargas en la misma posicion', () {
      final cargas = [
        const Carga(nombre: 'q1', q: 1e-6, x: 2, y: 1),
        const Carga(nombre: 'q2', q: -1e-6, x: 5, y: 1),
        const Carga(nombre: 'q3', q: 2e-6, x: 2, y: 1), // igual que q1
      ];
      final error = validarPosicionesDistintas(cargas);
      expect(error, contains('q1'));
      expect(error, contains('q3'));
    });

    test('acepta cargas en posiciones distintas', () {
      final cargas = [
        const Carga(nombre: 'q1', q: 1e-6, x: 0),
        const Carga(nombre: 'q2', q: -1e-6, x: 1),
      ];
      expect(validarPosicionesDistintas(cargas), isNull);
    });
  });

  group('puntos del campo', () {
    final cargas = [
      const Carga(nombre: 'q1', q: 4e-6, x: 0, y: 0),
      const Carga(nombre: 'q2', q: -3e-6, x: 3, y: 0),
    ];

    test('rechaza un punto sobre una carga', () {
      final error = validarPuntoCampo(cargas, const Vec2(3, 0));
      expect(error, contains('q2'));
    });

    test('exige al menos 3 puntos', () {
      final dos = [const Vec2(1, 1), const Vec2(2, 2)];
      expect(validarPuntosCampo(cargas, dos), isNotNull);
    });

    test('acepta 3 puntos validos', () {
      final tres = [const Vec2(1.5, 0), const Vec2(0, 3), const Vec2(-2, 0)];
      expect(validarPuntosCampo(cargas, tres), isNull);
    });
  });

  group('carga elegida', () {
    test('exige elegir una carga que exista', () {
      expect(validarObjetivo(null, 3), isNotNull);
      expect(validarObjetivo(3, 3), isNotNull);
      expect(validarObjetivo(2, 3), isNull);
    });
  });
}