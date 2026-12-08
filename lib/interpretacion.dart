import 'carga.dart';
import 'fisica.dart';
import 'vector.dart';

// INTERPRETACION FISICA
//
// Este archivo convierte los numeros en explicaciones en espanol.
// Solo produce TEXTO: no dibuja nada y no calcula fisica nueva (usa
// fisica.dart). La pantalla muestra estos textos junto a los resultados.
//
// Cubre lo que pide el enunciado en el analisis:
//   - interacciones atractivas o repulsivas
//   - como influyen el signo y la distancia
//   - que representan la fuerza neta y el campo electrico
//   - limitaciones del modelo de cargas puntuales

/// Da formato a un numero: 4 cifras significativas, sin ceros sobrantes.
///   0.6000 -> "0.6"     4.000 -> "4"     0.0030566 -> "0.003057"
/// Los numeros muy grandes o muy chicos salen en notacion cientifica.
String fmt(double v) {
  if (v == 0) return '0';
  var s = v.toStringAsPrecision(4);
  if (s.contains('e')) return s; // notacion cientifica, se deja igual
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), ''); // quita ceros del final
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s;
}

/// Dice si la interaccion entre dos cargas es repulsiva o atractiva.
String tipoInteraccion(Carga a, Carga b) => sonRepulsivas(a, b)
    ? 'repulsiva (signos iguales)'
    : 'atractiva (signos opuestos)';

/// Explica la fuerza que UNA carga ejerce sobre la carga elegida.
String explicarFuerzaIndividual(Aporte a, Carga objetivo) {
  final repulsiva = sonRepulsivas(a.fuente, objetivo);
  final verbo = repulsiva ? 'repele' : 'atrae';
  final motivo = repulsiva ? 'tienen el mismo signo' : 'tienen signos opuestos';
  return '${a.fuente.nombre} $verbo a ${objetivo.nombre} ($motivo). '
      'Distancia: ${fmt(a.r)} m. Fuerza: ${fmt(a.vector.magnitud)} N.';
}

/// Explica la fuerza neta sobre la carga elegida.
/// [aportes] son las fuerzas individuales (de fuerzasSobre).
String explicarFuerzaNeta(Carga objetivo, List<Aporte> aportes, bool es2D) {
  final neta = sumar(aportes);

  // Suma de las magnitudes individuales: sirve para saber si la neta es
  // "practicamente cero" comparada con lo que se estaba sumando.
  double suma = 0;
  for (final a in aportes) {
    suma += a.vector.magnitud;
  }
  if (neta.magnitud <= 1e-9 * suma) {
    return 'La fuerza neta sobre ${objetivo.nombre} es nula: las fuerzas '
        'individuales se cancelan y la carga queda en equilibrio.';
  }

  final direccion = es2D
      ? 'con dirección de ${fmt(neta.anguloGrados)} grados medidos desde '
          'el eje +x'
      : sentido1D(neta);

  return 'La fuerza neta sobre ${objetivo.nombre} vale ${fmt(neta.magnitud)} N, '
      '$direccion. Es la suma vectorial (principio de superposición) de las '
      'fuerzas individuales: representa la fuerza total que realmente siente '
      'la carga y la que determina hacia donde se aceleraría.';
}

/// Explica cual carga contribuye mas a la fuerza y por que.
/// Compara la contribucion mayor con la menor, segun distancia y carga.
String contribucionDominante(Carga objetivo, List<Aporte> aportes) {
  if (aportes.length < 2) return ''; // con una sola carga no hay comparacion

  final orden = [...aportes]
    ..sort((a, b) => b.vector.magnitud.compareTo(a.vector.magnitud));
  final mayor = orden.first;
  final menor = orden.last;

  final razones = <String>[];
  if (mayor.r < menor.r) {
    razones.add('está más cerca (${fmt(mayor.r)} m contra ${fmt(menor.r)} m)');
  }
  if (mayor.fuente.q.abs() > menor.fuente.q.abs()) {
    razones.add('tiene mayor carga');
  }
  if (razones.isEmpty) return '';

  return 'La mayor contribución viene de ${mayor.fuente.nombre} '
      '(${fmt(mayor.vector.magnitud)} N) porque ${razones.join(' y ')}.';
}

/// Explica el campo electrico total en un punto.
/// [aportes] son los campos individuales (de camposEn).
String explicarCampo(Vec2 punto, List<Aporte> aportes, bool es2D) {
  final total = sumar(aportes);
  final lugar = es2D
      ? '(${fmt(punto.x)}, ${fmt(punto.y)}) m'
      : 'x = ${fmt(punto.x)} m';

  double suma = 0;
  for (final a in aportes) {
    suma += a.vector.magnitud;
  }
  if (total.magnitud <= 1e-9 * suma) {
    return 'En $lugar el campo total es nulo: los campos de las cargas '
        'se cancelan en ese punto.';
  }

  final direccion = es2D
      ? 'componentes (Ex, Ey) = (${fmt(total.x)}, ${fmt(total.y)}) N/C, '
          'con dirección de ${fmt(total.anguloGrados)} grados'
      : sentido1D(total);

  return 'En $lugar el campo total vale ${fmt(total.magnitud)} N/C, $direccion. '
      'Representa la fuerza por cada coulomb que sentiría una carga de '
      'prueba positiva colocada ahí.';
}

/// Comprueba la relacion F = q * E para la carga elegida:
/// el campo que producen las DEMAS cargas, multiplicado por q, debe dar
/// la fuerza neta.
String verificarFqE(List<Carga> cargas, int indice) {
  final objetivo = cargas[indice];
  final fNeta = sumar(fuerzasSobre(cargas, indice));
  final e = sumar(camposEn(cargas, objetivo.x, objetivo.y, excluir: indice));
  final fDesdeE = fuerzaDesdeCampo(objetivo, e);

  final dx = fNeta.x - fDesdeE.x;
  final dy = fNeta.y - fDesdeE.y;
  final diferencia = Vec2(dx, dy).magnitud;
  final escala = fNeta.magnitud > fDesdeE.magnitud
      ? fNeta.magnitud
      : fDesdeE.magnitud;
  final coincide = diferencia <= 1e-9 * escala;

  return 'Comprobación F = qE: el campo de las demás cargas en la posición '
      'de ${objetivo.nombre} es (${fmt(e.x)}, ${fmt(e.y)}) N/C; multiplicado '
      'por q da (${fmt(fDesdeE.x)}, ${fmt(fDesdeE.y)}) N, que '
      '${coincide ? "coincide" : "NO coincide"} con la fuerza neta '
      '(${fmt(fNeta.x)}, ${fmt(fNeta.y)}) N.';
}

// ---------------------------------------------------------------------------
// Textos fijos (siempre iguales)
// ---------------------------------------------------------------------------

const String textoSigno =
    'El signo decide el sentido: cargas del mismo signo se repelen y cargas '
    'de signos opuestos se atraen. El valor absoluto de las cargas decide '
    'cuánta fuerza hay: si una de las cargas se duplica, la fuerza también '
    'se duplica.';

const String textoDistancia =
    'La fuerza y el campo disminuyen con el cuadrado de la distancia: si la '
    'distancia se duplica, la fuerza se reduce a la cuarta parte; si se '
    'reduce a la mitad, la fuerza se multiplica por cuatro.';

const String textoFuerzaNeta =
    'La fuerza neta es la suma vectorial de las fuerzas que ejercen todas '
    'las demás cargas sobre la carga elegida (principio de superposición). '
    'Es la fuerza total que realmente siente esa carga.';

const String textoCampo =
    'El campo eléctrico en un punto es la fuerza por unidad de carga que '
    'sentiría una carga de prueba positiva puesta ahí. Existe aunque no haya '
    'ninguna carga en ese punto, y se relaciona con la fuerza por F = qE.';

const List<String> limitacionesModelo = [
  'Las cargas puntuales no tienen tamaño: cuando la distancia tiende a cero, '
      'la fórmula da una fuerza infinita, lo cual no ocurre en objetos reales.',
  'Los objetos reales tienen la carga repartida en su volumen o superficie; '
      'solo se parecen a una carga puntual cuando están muy lejos unos de otros.',
  'El modelo supone cargas fijas en reposo (electrostática): no considera '
      'movimiento, campos magnéticos ni radiación.',
  'Supone vacío. En un medio material (agua, aire humedo, etc.) las fuerzas '
      'cambian porque cambia la constante k.',
  'Los conductores reales redistribuyen su carga al acercarse otras cargas, '
      'y este modelo no lo toma en cuenta.',
  'El modelo 1D y 2D es una simplificación: el mundo real es tridimensional.',
];