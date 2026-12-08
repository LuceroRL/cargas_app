import 'dart:math';

import 'package:flutter/material.dart';

import 'carga.dart';
import 'componentes.dart';
import 'datos.dart';
import 'tema.dart';
import 'unidades.dart';
import 'validaciones.dart';
import 'vector.dart';

// PANTALLA DE DATOS
//
// Aqui el usuario elige 1D o 2D, cuantas cargas hay, en que unidades
// escribe y si da POSICIONES o DISTANCIAS. Tambien elige sobre cual carga
// se calcula la fuerza y en que puntos se calcula el campo.
//
// Idea importante: los campos de texto guardan lo que el usuario escribio.
// Cuando se pulsa "Ver resultados", todo se lee, se valida (validaciones.dart)
// y se convierte a unidades SI. Asi la fisica siempre recibe datos limpios.

/// Los tres campos de texto de una carga: q y dos mas, cuyo significado
/// depende del modo:
///   Posicion:        a = x,           b = y
///   Distancia 1D:    a = d (desde la carga anterior)
///   Distancia 2D:    a = r (desde q1), b = angulo en grados
class _FilaCarga {
  final TextEditingController q;
  final TextEditingController a;
  final TextEditingController b;

  _FilaCarga(String tq, String ta, String tb)
      : q = TextEditingController(text: tq),
        a = TextEditingController(text: ta),
        b = TextEditingController(text: tb);

  void dispose() {
    q.dispose();
    a.dispose();
    b.dispose();
  }
}

/// Un punto donde se calcula el campo (coordenadas x, y).
class _FilaPunto {
  final TextEditingController x;
  final TextEditingController y;

  _FilaPunto(String tx, String ty)
      : x = TextEditingController(text: tx),
        y = TextEditingController(text: ty);

  void dispose() {
    x.dispose();
    y.dispose();
  }
}

/// Descripcion de un campo de texto: su etiqueta, su controlador y el
/// nombre que sale en el mensaje de error.
class _Campo {
  final String etiqueta;
  final TextEditingController controlador;
  final String nombre;
  final bool noCero;

  _Campo(this.etiqueta, this.controlador, this.nombre, {this.noCero = false});
}

class PantallaDatos extends StatefulWidget {
  /// Se llama cuando los datos son validos y se pidio calcular.
  final void Function(DatosSimulacion datos) alCalcular;

  /// Se llama al presionar "Nueva simulacion" (la pantalla principal
  /// pregunta si de verdad se quiere borrar todo).
  final VoidCallback alNueva;

  const PantallaDatos({super.key, required this.alCalcular, required this.alNueva});

  @override
  State<PantallaDatos> createState() => PantallaDatosState();
}

// El estado es publico para que la pantalla principal pueda llamar a
// errorActual(), calcular(), cargarEjemplo() y nuevaSimulacion().
class PantallaDatosState extends State<PantallaDatos> {
  bool _es2D = true;
  bool _modoDistancia = false;
  UnidadCarga _uCarga = UnidadCarga.uc;
  UnidadLongitud _uLong = UnidadLongitud.m;
  int _objetivo = 2;

  final List<_FilaCarga> _cargas = [];
  final List<_FilaPunto> _puntos = [];

  @override
  void initState() {
    super.initState();
    _aplicarEjemplo(2); // empieza con el Caso 2 ya cargado
  }

  @override
  void dispose() {
    for (final f in _cargas) {
      f.dispose();
    }
    for (final p in _puntos) {
      p.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Ejemplos precargados (los tres casos de prueba)
  // ---------------------------------------------------------------------

  /// Cambia los datos al ejemplo [caso] (1, 2 o 3). No llama a setState.
  void _aplicarEjemplo(int caso) {
    _es2D = caso != 1;
    _modoDistancia = false;
    _uCarga = UnidadCarga.uc;
    _uLong = UnidadLongitud.m;

    for (final f in _cargas) {
      f.dispose();
    }
    for (final p in _puntos) {
      p.dispose();
    }
    _cargas.clear();
    _puntos.clear();

    if (caso == 1) {
      // Caso 1 (1D): q1 = +2 uC en 0 m, q2 = -3 uC en 0.6 m
      _cargas.add(_FilaCarga('2', '0', '0'));
      _cargas.add(_FilaCarga('-3', '0.6', '0'));
      _puntos.addAll([_FilaPunto('0.3', '0'), _FilaPunto('1', '0'), _FilaPunto('-0.5', '0')]);
      _objetivo = 0;
    } else {
      // Casos 2 y 3 (2D): q1 = +4 uC en (0,0), q2 = -3 uC en (3,0), q3 = +2 uC en (0,4)
      _cargas.add(_FilaCarga('4', '0', '0'));
      _cargas.add(_FilaCarga('-3', '3', '0'));
      _cargas.add(_FilaCarga('2', '0', '4'));
      _puntos.addAll([_FilaPunto('1.5', '0'), _FilaPunto('0', '3'), _FilaPunto('-2', '0')]);
      _objetivo = caso == 2 ? 2 : 0;
    }
  }

  void cargarEjemplo(int caso) {
    setState(() => _aplicarEjemplo(caso));
  }

  // ---------------------------------------------------------------------
  // Lectura de los campos (texto -> numeros en unidades SI)
  // ---------------------------------------------------------------------

  /// Lee todas las cargas y las convierte a SI.
  /// Devuelve null si algun campo no es un numero valido.
  List<Carga>? _leerCargas() {
    final lista = <Carga>[];
    for (int i = 0; i < _cargas.length; i++) {
      final f = _cargas[i];
      final n = i + 1;

      final q = leerNumero(f.q.text, 'q$n', noCero: true).valor;
      if (q == null) return null;

      double x = 0;
      double y = 0;

      if (!_modoDistancia) {
        // Modo posicion: a = x, b = y
        final vx = leerNumero(f.a.text, 'x de q$n').valor;
        final vy = _es2D ? leerNumero(f.b.text, 'y de q$n').valor : 0.0;
        if (vx == null || vy == null) return null;
        x = _uLong.aMetros(vx);
        y = _uLong.aMetros(vy);
      } else if (i > 0) {
        // Modo distancia (q1 es el origen)
        final va = leerNumero(f.a.text, 'distancia de q$n').valor;
        if (va == null) return null;
        if (_es2D) {
          // r y angulo desde q1: x = r*cos(angulo), y = r*sin(angulo)
          final vb = leerNumero(f.b.text, 'ángulo de q$n').valor;
          if (vb == null) return null;
          final r = _uLong.aMetros(va);
          final angulo = vb * pi / 180;
          x = r * cos(angulo);
          y = r * sin(angulo);
        } else {
          // 1D: distancia desde la carga anterior
          x = lista[i - 1].x + _uLong.aMetros(va);
        }
      }

      lista.add(Carga(
        nombre: 'q$n',
        q: _uCarga.aCoulombs(q),
        x: x,
        y: y,
      ));
    }
    return lista;
  }

  /// Lee los puntos del campo (en metros). Null si algun campo es invalido.
  List<Vec2>? _leerPuntos() {
    final lista = <Vec2>[];
    for (int j = 0; j < _puntos.length; j++) {
      final x = leerNumero(_puntos[j].x.text, 'x de P${j + 1}').valor;
      final y = _es2D ? leerNumero(_puntos[j].y.text, 'y de P${j + 1}').valor : 0.0;
      if (x == null || y == null) return null;
      lista.add(Vec2(_uLong.aMetros(x), _uLong.aMetros(y)));
    }
    return lista;
  }

  /// Revisa todo y devuelve el primer error (o null si todo esta bien).
  String? _error() {
    final cargas = _leerCargas();
    if (cargas == null) return 'Revisa los campos en rojo: deben ser números.';

    final errorCargas = validarCantidadCargas(cargas.length, _es2D) ??
        validarPosicionesDistintas(cargas) ??
        validarObjetivo(_objetivo, cargas.length);
    if (errorCargas != null) return errorCargas;

    final puntos = _leerPuntos();
    if (puntos == null) return 'Revisa los campos en rojo: deben ser números.';
    return validarPuntosCampo(cargas, puntos);
  }

  // ---------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Escribe un numero como texto: 8 cifras significativas, sin ceros de mas.
  String _texto(double v) {
    if (v == 0) return '0';
    var s = v.toStringAsPrecision(8);
    if (s.contains('e')) return s; // notacion cientifica: leerNumero la acepta
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }

  /// Multiplica el numero de un campo para cambiarlo de unidad.
  void _reescalar(TextEditingController c, double de, double a) {
    final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
    if (v == null || !v.isFinite) return;
    c.text = _texto(v * de / a);
  }

  void _cambiarDimension(bool dosD) {
    if (dosD == _es2D) return;
    cargarEjemplo(dosD ? 2 : 1);
    _aviso('Se cargó un ejemplo en ${dosD ? "2D" : "1D"}.');
  }

  void _cambiarUnidadCarga(UnidadCarga nueva) {
    setState(() {
      for (final f in _cargas) {
        _reescalar(f.q, _uCarga.factor, nueva.factor);
      }
      _uCarga = nueva;
    });
  }

  void _cambiarUnidadLongitud(UnidadLongitud nueva) {
    setState(() {
      final de = _uLong.factor;
      final a = nueva.factor;
      for (final f in _cargas) {
        _reescalar(f.a, de, a);
        // En modo distancia 2D, el campo b es un angulo: no se convierte.
        if (!_modoDistancia && _es2D) _reescalar(f.b, de, a);
      }
      for (final p in _puntos) {
        _reescalar(p.x, de, a);
        if (_es2D) _reescalar(p.y, de, a);
      }
      _uLong = nueva;
    });
  }

  /// Cambia entre dar POSICIONES o DISTANCIAS, convirtiendo lo ya escrito.
  void _cambiarModo(bool distancia) {
    if (distancia == _modoDistancia) return;

    final cargas = _leerCargas();
    final puntos = _leerPuntos();
    if (cargas == null || puntos == null) {
      _aviso('Corrige los campos en rojo antes de cambiar el modo.');
      return;
    }

    setState(() {
      final u = _uLong;
      if (distancia) {
        // q1 pasa a ser el origen: se mueve todo para que q1 quede en (0, 0).
        final ox = cargas[0].x;
        final oy = cargas[0].y;
        for (int i = 0; i < cargas.length; i++) {
          final dx = cargas[i].x - ox;
          final dy = cargas[i].y - oy;
          final f = _cargas[i];
          if (_es2D) {
            f.a.text = _texto(u.desdeMetros(sqrt(dx * dx + dy * dy)));
            f.b.text = _texto(atan2(dy, dx) * 180 / pi);
          } else {
            f.a.text = i == 0 ? '0' : _texto(u.desdeMetros(cargas[i].x - cargas[i - 1].x));
            f.b.text = '0';
          }
        }
        for (int j = 0; j < puntos.length; j++) {
          _puntos[j].x.text = _texto(u.desdeMetros(puntos[j].x - ox));
          _puntos[j].y.text = _texto(u.desdeMetros(puntos[j].y - oy));
        }
      } else {
        for (int i = 0; i < cargas.length; i++) {
          _cargas[i].a.text = _texto(u.desdeMetros(cargas[i].x));
          _cargas[i].b.text = _texto(u.desdeMetros(cargas[i].y));
        }
      }
      _modoDistancia = distancia;
    });
  }

  void _masCargas() {
    if (_cargas.length >= maximoCargas) return;
    setState(() {
      final n = _cargas.length;
      if (_modoDistancia) {
        _cargas.add(_FilaCarga('1', '1', _es2D ? '${45 * n}' : '0'));
      } else {
        _cargas.add(_FilaCarga('1', '${n * 2}', _es2D ? '1' : '0'));
      }
    });
  }

  void _menosCargas() {
    if (_cargas.length <= minimoCargas(_es2D)) return;
    setState(() {
      _cargas.removeLast().dispose();
      if (_objetivo >= _cargas.length) _objetivo = _cargas.length - 1;
    });
  }

  void _masPuntos() {
    if (_puntos.length >= 6) return;
    setState(() => _puntos.add(_FilaPunto('${_puntos.length}', '1')));
  }

  void _menosPuntos() {
    if (_puntos.length <= minimoPuntosCampo) return;
    setState(() => _puntos.removeLast().dispose());
  }

  /// Lee todo y, si es valido, se lo entrega a la pantalla principal (que
  /// muestra los resultados). Devuelve false si hay algun error.
  bool calcular() {
    if (_error() != null) return false;
    final cargas = _leerCargas();
    final puntos = _leerPuntos();
    if (cargas == null || puntos == null) return false;

    widget.alCalcular(
      DatosSimulacion(
        es2D: _es2D,
        cargas: cargas,
        indiceObjetivo: _objetivo,
        puntos: puntos,
      ),
    );
    return true;
  }

  /// Primer error de los datos (o null si todo esta bien).
  String? errorActual() => _error();

  /// Vuelve al estado inicial de la app: el Caso 2 en 2D.
  void nuevaSimulacion() {
    setState(() => _aplicarEjemplo(2));
  }

  void _verResultados() {
    calcular();
  }

  // ---------------------------------------------------------------------
  // Pantalla
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final error = _error();

    // LayoutBuilder da el ancho disponible: DISENO ADAPTATIVO.
    // Pantalla angosta (celular): todo en una columna.
    // Pantalla ancha (tablet, web): cargas a la izquierda y puntos del
    // campo a la derecha.
    return LayoutBuilder(
      builder: (context, caja) {
        final ancha = caja.maxWidth >= 900;
        final cargas = _seccionCargas();
        final campo = _seccionCampo();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: ancha ? 1100 : 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _seccionGeneral(),
                  if (ancha)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cargas),
                        const SizedBox(width: 16),
                        Expanded(child: campo),
                      ],
                    )
                  else ...[
                    cargas,
                    campo,
                  ],
                  const SizedBox(height: 4),
                  _estado(error),
                  const SizedBox(height: 12),
                  Center(
                    child: ElevatedButton(
                      // null = boton desactivado
                      onPressed: error == null ? _verResultados : null,
                      style: estiloBotonPrincipal(),
                      child: const Text('VER RESULTADOS'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Una fila con una etiqueta y debajo sus opciones (pastillas).
  Widget _fila(String etiqueta, List<Widget> opciones) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: const TextStyle(fontSize: 12, color: Paleta.textoSuave)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: opciones,
          ),
        ],
      ),
    );
  }

  Widget _seccionGeneral() {
    return TarjetaBloque(
      titulo: 'Configuración',
      hijos: [
        _fila('Empezar de cero', [
          Pastilla(
            texto: 'Nueva simulación',
            icono: Icons.refresh,
            activa: false,
            onTap: widget.alNueva,
          ),
        ]),
        _fila('Dimensión', [
          Pastilla(texto: '1D', activa: !_es2D, onTap: () => _cambiarDimension(false)),
          Pastilla(texto: '2D', activa: _es2D, onTap: () => _cambiarDimension(true)),
        ]),
        _fila('Cantidad de cargas', [
          IconButton(
            onPressed: _cargas.length > minimoCargas(_es2D) ? _menosCargas : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${_cargas.length}', style: estiloTitulo(tamano: 16)),
          IconButton(
            onPressed: _cargas.length < maximoCargas ? _masCargas : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ]),
        _fila('Dar los datos como', [
          Pastilla(texto: 'Posición', activa: !_modoDistancia, onTap: () => _cambiarModo(false)),
          Pastilla(texto: 'Distancia', activa: _modoDistancia, onTap: () => _cambiarModo(true)),
        ]),
        _fila('Unidad de carga', [
          for (final u in UnidadCarga.values)
            Pastilla(texto: u.simbolo, activa: u == _uCarga, onTap: () => _cambiarUnidadCarga(u)),
        ]),
        _fila('Unidad de longitud', [
          for (final u in UnidadLongitud.values)
            Pastilla(texto: u.simbolo, activa: u == _uLong, onTap: () => _cambiarUnidadLongitud(u)),
        ]),
        _fila('Cargar un ejemplo', [
          Pastilla(texto: 'Caso 1 (1D)', activa: false, onTap: () => cargarEjemplo(1)),
          Pastilla(texto: 'Caso 2 (2D)', activa: false, onTap: () => cargarEjemplo(2)),
          Pastilla(texto: 'Caso 3 (campo)', activa: false, onTap: () => cargarEjemplo(3)),
        ]),
      ],
    );
  }

  Widget _seccionCargas() {
    return TarjetaBloque(
      titulo: 'Cargas',
      hijos: [
        for (int i = 0; i < _cargas.length; i++) _tarjetaCarga(i),
        const SizedBox(height: 4),
        _fila('Calcular la fuerza sobre', [
          for (int i = 0; i < _cargas.length; i++)
            Pastilla(texto: 'q${i + 1}', activa: i == _objetivo, onTap: () => setState(() => _objetivo = i)),
        ]),
      ],
    );
  }

  /// Los campos que se muestran para la carga [i], segun el modo.
  List<_Campo> _camposDe(int i) {
    final f = _cargas[i];
    final u = _uLong.simbolo;
    final n = i + 1;
    final lista = <_Campo>[
      _Campo('Carga (${_uCarga.simbolo})', f.q, 'q$n', noCero: true),
    ];

    if (!_modoDistancia) {
      lista.add(_Campo('x ($u)', f.a, 'x de q$n'));
      if (_es2D) lista.add(_Campo('y ($u)', f.b, 'y de q$n'));
    } else if (i > 0) {
      if (_es2D) {
        lista.add(_Campo('r desde q1 ($u)', f.a, 'r de q$n'));
        lista.add(_Campo('ángulo (°)', f.b, 'ángulo de q$n'));
      } else {
        lista.add(_Campo('d desde q$i ($u)', f.a, 'd de q$n'));
      }
    }
    return lista;
  }

  Widget _campoTexto(_Campo c) {
    return TextField(
      controller: c.controlador,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      onChanged: (_) => setState(() {}), // al escribir, se vuelve a validar
      decoration: decoracionCampo(
        c.etiqueta,
        errorTexto: leerNumero(c.controlador.text, c.nombre, noCero: c.noCero).error,
      ),
    );
  }

  /// Pone varios campos en una fila, con espacio entre ellos.
  Widget _filaDeCampos(List<_Campo> campos) {
    final hijos = <Widget>[];
    for (int k = 0; k < campos.length; k++) {
      if (k > 0) hijos.add(const SizedBox(width: 8));
      hijos.add(Expanded(child: _campoTexto(campos[k])));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: hijos);
  }

  Widget _tarjetaCarga(int i) {
    final q = double.tryParse(_cargas[i].q.text.trim().replaceAll(',', '.')) ?? 0;
    final color = q > 0 ? Paleta.canarioProfundo : (q < 0 ? Paleta.verdeMar : Colors.grey.shade300);
    final signo = q > 0 ? '+' : (q < 0 ? '-' : '0');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Paleta.hoja,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Paleta.texto, width: 1.5),
                ),
                child: Text(signo, style: estiloTitulo(tamano: 14)),
              ),
              const SizedBox(width: 8),
              Text('q${i + 1}', style: estiloTitulo(tamano: 14)),
              if (_modoDistancia && i == 0)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Text(
                    'referencia: origen (0, 0)',
                    style: TextStyle(fontSize: 12, color: Paleta.textoSuave),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _filaDeCampos(_camposDe(i)),
        ],
      ),
    );
  }

  Widget _seccionCampo() {
    final u = _uLong.simbolo;
    return TarjetaBloque(
      titulo: 'Puntos para el campo eléctrico',
      hijos: [
        const Text(
          'Elige al menos 3 puntos. No pueden estar sobre una carga.',
          style: TextStyle(fontSize: 12, color: Paleta.textoSuave),
        ),
        const SizedBox(height: 10),
        for (int j = 0; j < _puntos.length; j++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _filaDeCampos([
              _Campo('P${j + 1}: x ($u)', _puntos[j].x, 'x de P${j + 1}'),
              if (_es2D) _Campo('P${j + 1}: y ($u)', _puntos[j].y, 'y de P${j + 1}'),
            ]),
          ),
        Wrap(
          spacing: 8,
          children: [
            Pastilla(
              texto: 'Agregar punto',
              activa: false,
              onTap: _puntos.length < 6 ? _masPuntos : null,
            ),
            Pastilla(
              texto: 'Quitar punto',
              activa: false,
              onTap: _puntos.length > minimoPuntosCampo ? _menosPuntos : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _estado(String? error) {
    final bien = error == null;
    final mensaje = error ??
        'Datos válidos: ${_cargas.length} cargas en ${_es2D ? "2D" : "1D"} '
            'y ${_puntos.length} puntos de campo.';
    return Row(
      children: [
        Icon(
          bien ? Icons.check_circle_outline : Icons.error_outline,
          color: bien ? Paleta.exito : Paleta.error,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            mensaje,
            style: TextStyle(color: bien ? Paleta.exito : Paleta.error),
          ),
        ),
      ],
    );
  }
}