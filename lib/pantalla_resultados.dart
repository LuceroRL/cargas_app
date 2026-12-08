import 'package:flutter/material.dart';

import 'carga.dart';
import 'componentes.dart';
import 'datos.dart';
import 'fisica.dart';
import 'grafica.dart';
import 'interpretacion.dart';
import 'tema.dart';
import 'vector.dart';

// PANTALLA DE RESULTADOS
//
// Recibe los datos ya validados (DatosSimulacion), llama a fisica.dart para
// calcular, a interpretacion.dart para explicar y a grafica.dart para dibujar.
//
// Diseno adaptativo: en pantalla ancha la grafica va a la izquierda y los
// resultados a la derecha; en el celular van uno debajo del otro.
// (El encabezado y la navegacion los pone pantalla_principal.dart.)

class PantallaResultados extends StatefulWidget {
  final DatosSimulacion datos;

  const PantallaResultados({super.key, required this.datos});

  @override
  State<PantallaResultados> createState() => _PantallaResultadosState();
}

class _PantallaResultadosState extends State<PantallaResultados> {
  ModoCampo _modo = ModoCampo.vectores;

  DatosSimulacion get datos => widget.datos;

  String _posicion(Carga c) {
    return datos.es2D
        ? 'posición (${fmt(c.x)}, ${fmt(c.y)}) m'
        : 'posición x = ${fmt(c.x)} m';
  }

  /// Componentes de un vector. En 2D: x, y y magnitud. En 1D: magnitud y sentido.
  String _componentes(Vec2 v, String letra, String unidad) {
    if (datos.es2D) {
      return '${letra}x = ${fmt(v.x)} $unidad,  ${letra}y = ${fmt(v.y)} $unidad,  '
          '|$letra| = ${fmt(v.magnitud)} $unidad';
    }
    return '|$letra| = ${fmt(v.magnitud)} $unidad, sentido: ${sentido1D(v)}';
  }

  // ---------------------------------------------------------------------
  // Tarjeta de la grafica
  // ---------------------------------------------------------------------

  Widget _tarjetaGrafica() {
    return TarjetaBloque(
      titulo: 'Gráfica: cargas, fuerzas y campo eléctrico',
      hijos: [
        const Text('Representar el campo con:',
            style: TextStyle(fontSize: 12, color: Paleta.textoSuave)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Pastilla(
              texto: 'Vectores',
              activa: _modo == ModoCampo.vectores,
              onTap: () => setState(() => _modo = ModoCampo.vectores),
            ),
            // El mapa de intensidad solo tiene sentido en el plano (2D).
            if (datos.es2D)
              Pastilla(
                texto: 'Mapa de intensidad',
                activa: _modo == ModoCampo.mapa,
                onTap: () => setState(() => _modo = ModoCampo.mapa),
              ),
            Pastilla(
              texto: 'Sin campo',
              activa: _modo == ModoCampo.ninguno,
              onTap: () => setState(() => _modo = ModoCampo.ninguno),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GraficaEscena(datos: datos, modoCampo: _modo),
        if (_modo == ModoCampo.mapa) ...[
          const SizedBox(height: 8),
          _barraColor(),
        ],
        const SizedBox(height: 10),
        LeyendaGrafica(modoCampo: _modo),
      ],
    );
  }

  /// Barra de colores del mapa: de campo menor a campo mayor.
  Widget _barraColor() {
    return Column(
      children: [
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Paleta.texto),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFA8D8B9),
                Color(0xFFF7DF8A),
                Color(0xFFF5A800),
                Color(0xFFB87400),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('menor |E|', style: TextStyle(fontSize: 12)),
            Text('mayor |E| (escala logarítmica)', style: TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Tarjetas de texto
  // ---------------------------------------------------------------------

  List<Widget> _tarjetasTexto() {
    final objetivo = datos.cargas[datos.indiceObjetivo];
    final aportes = fuerzasSobre(datos.cargas, datos.indiceObjetivo);
    final neta = sumar(aportes);
    final dominante = contribucionDominante(objetivo, aportes);

    const negrita = TextStyle(fontWeight: FontWeight.w600);

    return [
      TarjetaBloque(
        titulo: 'Datos de entrada (unidades SI)',
        hijos: [
          for (final c in datos.cargas)
            Text('${c.nombre}: q = ${fmt(c.q)} C, ${_posicion(c)}'),
        ],
      ),
      TarjetaBloque(
        titulo: 'Fuerzas sobre ${objetivo.nombre}',
        hijos: [
          for (final a in aportes) ...[
            Text(explicarFuerzaIndividual(a, objetivo)),
            Text(_componentes(a.vector, 'F', 'N'), style: negrita),
            const SizedBox(height: 8),
          ],
          const Divider(),
          Text('Fuerza neta', style: estiloTitulo(tamano: 14)),
          Text(_componentes(neta, 'F', 'N'), style: negrita),
          if (datos.es2D)
            Text('Dirección: ${fmt(neta.anguloGrados)} grados desde el eje +x'),
          const SizedBox(height: 6),
          Text(explicarFuerzaNeta(objetivo, aportes, datos.es2D)),
          if (dominante.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(dominante),
          ],
          const SizedBox(height: 6),
          Text(verificarFqE(datos.cargas, datos.indiceObjetivo)),
        ],
      ),
      TarjetaBloque(
        titulo: 'Campo eléctrico en los puntos elegidos',
        hijos: [
          for (int j = 0; j < datos.puntos.length; j++) ...[
            Text('P${j + 1}', style: estiloTitulo(tamano: 14)),
            Text(
              _componentes(
                sumar(camposEn(datos.cargas, datos.puntos[j].x, datos.puntos[j].y)),
                'E',
                'N/C',
              ),
              style: negrita,
            ),
            Text(explicarCampo(
              datos.puntos[j],
              camposEn(datos.cargas, datos.puntos[j].x, datos.puntos[j].y),
              datos.es2D,
            )),
            const SizedBox(height: 10),
          ],
        ],
      ),
      const TarjetaBloque(
        titulo: 'Interpretación física',
        hijos: [
          Text(textoSigno),
          SizedBox(height: 6),
          Text(textoDistancia),
          SizedBox(height: 6),
          Text(textoFuerzaNeta),
          SizedBox(height: 6),
          Text(textoCampo),
        ],
      ),
      TarjetaBloque(
        titulo: 'Limitaciones del modelo de cargas puntuales',
        hijos: [
          for (final l in limitacionesModelo)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $l'),
            ),
        ],
      ),
    ];
  }

  // ---------------------------------------------------------------------
  // Pantalla
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder da el ancho disponible: DISENO ADAPTATIVO.
    return LayoutBuilder(
      builder: (context, caja) {
        final ancha = caja.maxWidth >= 900;
        final grafica = _tarjetaGrafica();
        final textos = _tarjetasTexto();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: ancha ? 1200 : 650),
              child: ancha
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: grafica),
                        const SizedBox(width: 16),
                        Expanded(flex: 5, child: Column(children: textos)),
                      ],
                    )
                  : Column(children: [grafica, ...textos]),
            ),
          ),
        );
      },
    );
  }
}