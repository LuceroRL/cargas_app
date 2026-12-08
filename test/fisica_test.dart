import 'package:flutter_test/flutter_test.dart';
import 'package:cargas_app/carga.dart';
import 'package:cargas_app/fisica.dart';
import 'package:cargas_app/unidades.dart';

/// PRUEBAS: comparan lo que calcula el programa contra el calculo
/// hecho a mano (los mismos numeros que van en el reporte).
/// Para correrlas:  flutter test

void main() {
  // Convertimos de uC a C con la misma funcion que usa la app.
  double uc(double valor) => UnidadCarga.uc.aCoulombs(valor);

  group('Unidades', () {
    test('2 uC son 0.000002 C', () {
      expect(uc(2), closeTo(2e-6, 1e-15));
    });
    test('30 cm son 0.3 m', () {
      expect(UnidadLongitud.cm.aMetros(30), closeTo(0.3, 1e-12));
    });
  });

  group('Caso 1 - Una dimension', () {
    // q1 = +2 uC en x = 0 m ; q2 = -3 uC en x = 0.6 m
    final cargas = [
      Carga(nombre: 'q1', q: uc(2), x: 0),
      Carga(nombre: 'q2', q: uc(-3), x: 0.6),
    ];

    test('fuerza sobre q1: 0.1498 N, atractiva, hacia +x', () {
      final aportes = fuerzasSobre(cargas, 0);
      expect(aportes.length, 1); // solo q2 (q1 no actua sobre si misma)
      expect(aportes[0].r, closeTo(0.6, 1e-12));

      final f = sumar(aportes);
      expect(f.x, closeTo(0.14983, 1e-5));
      expect(f.y, closeTo(0, 1e-12));
      expect(sonRepulsivas(cargas[0], cargas[1]), false);
      expect(sentido1D(f), 'hacia la derecha (+x)');
    });
  });

  group('Caso 2 - Dos dimensiones', () {
    // q1 = +4 uC en (0,0) ; q2 = -3 uC en (3,0) ; q3 = +2 uC en (0,4)
    final cargas = [
      Carga(nombre: 'q1', q: uc(4), x: 0, y: 0),
      Carga(nombre: 'q2', q: uc(-3), x: 3, y: 0),
      Carga(nombre: 'q3', q: uc(2), x: 0, y: 4),
    ];

    test('fuerzas individuales sobre q3', () {
      final a = fuerzasSobre(cargas, 2);
      expect(a.length, 2);
      // De q1 (repulsiva): 0.004495 N hacia +y
      expect(a[0].r, closeTo(4, 1e-12));
      expect(a[0].vector.x, closeTo(0, 1e-12));
      expect(a[0].vector.y, closeTo(0.004495, 1e-8));
      // De q2 (atractiva): 0.0021576 N, componentes (+0.00129456, -0.00172608)
      expect(a[1].r, closeTo(5, 1e-12));
      expect(a[1].vector.x, closeTo(0.00129456, 1e-8));
      expect(a[1].vector.y, closeTo(-0.00172608, 1e-8));
    });

    test('fuerza neta sobre q3', () {
      final f = sumar(fuerzasSobre(cargas, 2));
      expect(f.x, closeTo(0.00129456, 1e-8));
      expect(f.y, closeTo(0.00276892, 1e-8));
      expect(f.magnitud, closeTo(0.0030566, 1e-7));
      expect(f.anguloGrados, closeTo(64.94, 0.01));
    });

    test('se cumple F = q * E sobre q3', () {
      // Campo que producen las OTRAS cargas en la posicion de q3.
      final e = sumar(camposEn(cargas, 0, 4, excluir: 2));
      expect(e.x, closeTo(647.28, 0.01));
      expect(e.y, closeTo(1384.46, 0.01));

      final f = fuerzaDesdeCampo(cargas[2], e);
      final fNeta = sumar(fuerzasSobre(cargas, 2));
      expect(f.x, closeTo(fNeta.x, 1e-9));
      expect(f.y, closeTo(fNeta.y, 1e-9));
    });
  });

  group('Caso 3 - Campo electrico', () {
    // Las mismas 3 cargas del Caso 2 y tres puntos de prueba.
    // (En 2D se necesitan al menos 3 cargas.)
    final cargas = [
      Carga(nombre: 'q1', q: uc(4), x: 0, y: 0),
      Carga(nombre: 'q2', q: uc(-3), x: 3, y: 0),
      Carga(nombre: 'q3', q: uc(2), x: 0, y: 4),
    ];

    test('punto P1 = (1.5, 0): (28314.82, -922.48) N/C', () {
      final e = sumar(camposEn(cargas, 1.5, 0));
      expect(e.x, closeTo(28314.82, 0.01));
      expect(e.y, closeTo(-922.48, 0.01));
      expect(e.magnitud, closeTo(28329.84, 0.01));
    });

    test('punto P2 = (0, 3): (1059.48, -15043.93) N/C', () {
      final e = sumar(camposEn(cargas, 0, 3));
      expect(e.x, closeTo(1059.48, 0.01));
      expect(e.y, closeTo(-15043.93, 0.01));
      expect(e.magnitud, closeTo(15081.19, 0.01));
    });

    test('punto P3 = (-2, 0): (-8313.25, -804.09) N/C', () {
      final e = sumar(camposEn(cargas, -2, 0));
      expect(e.x, closeTo(-8313.25, 0.01));
      expect(e.y, closeTo(-804.09, 0.01));
      expect(e.magnitud, closeTo(8352.04, 0.01));
    });
  });

  group('Entradas invalidas', () {
    final cargas = [
      Carga(nombre: 'q1', q: uc(1), x: 0),
      Carga(nombre: 'q2', q: uc(1), x: 0), // misma posicion que q1
    ];

    test('dos cargas en la misma posicion lanzan error', () {
      expect(() => fuerzasSobre(cargas, 0), throwsArgumentError);
    });

    test('campo justo en la posicion de una carga lanza error', () {
      expect(() => camposEn(cargas, 0, 0), throwsArgumentError);
    });
  });
}