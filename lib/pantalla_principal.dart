import 'package:flutter/material.dart';

import 'componentes.dart';
import 'datos.dart';
import 'ondas.dart';
import 'pantalla_casos.dart';
import 'pantalla_datos.dart';
import 'pantalla_resultados.dart';
import 'pantalla_teoria.dart';
import 'tema.dart';

// PANTALLA PRINCIPAL
//
// Es el "marco" de la app: el encabezado, las cuatro pestanas (Datos,
// Resultados, Casos y Teoria) y la navegacion.
//   - Celular (angosto): barra de abajo con el boton Calcular en el centro.
//   - Tablet o web (ancho): barra lateral.
//
// Las pestanas viven todas a la vez (IndexedStack), asi que lo que escribes
// en Datos no se pierde al cambiar de pestana.

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  // La llave permite llamar a los metodos de la pantalla de Datos desde aqui.
  final GlobalKey<PantallaDatosState> _claveDatos = GlobalKey<PantallaDatosState>();

  int _pestana = 0; // 0 Datos, 1 Resultados, 2 Casos, 3 Teoria
  DatosSimulacion? _resultado; // null mientras no se haya calculado nada

  static const _titulos = ['Simulador de cargas', 'Resultados', 'Casos de prueba', 'Teoría'];
  static const _subtitulos = [
    'Ley de Coulomb y superposición',
    'Fuerzas, campo e interpretación',
    'Ejemplos listos para probar',
    'Fundamento físico del simulador',
  ];

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// La pantalla de Datos nos entrega los datos validados: se guardan y se
  /// abre la pestana de Resultados.
  void _alCalcular(DatosSimulacion datos) {
    setState(() {
      _resultado = datos;
      _pestana = 1;
    });
  }

  /// Boton Calcular: si hay un error, regresa a Datos y lo avisa.
  void _calcular() {
    final estado = _claveDatos.currentState;
    if (estado == null) return;

    final error = estado.errorActual();
    if (error != null) {
      setState(() => _pestana = 0);
      _aviso(error);
      return;
    }
    estado.calcular();
  }

  /// Toque en un caso: carga sus datos y los calcula.
  void _abrirCaso(int caso) {
    final estado = _claveDatos.currentState;
    if (estado == null) return;
    estado.cargarEjemplo(caso);
    estado.calcular();
  }

  /// Nueva simulacion: pregunta antes de borrar.
  Future<void> _nuevaSimulacion() async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Nueva simulación'),
        content: const Text(
          'Se borrarán los datos y los resultados actuales y se empezará de '
          'nuevo. ¿Continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Empezar de nuevo'),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;

    _claveDatos.currentState?.nuevaSimulacion();
    setState(() {
      _resultado = null;
      _pestana = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final contenido = Column(
      children: [
        EncabezadoApp(titulo: _titulos[_pestana], subtitulo: _subtitulos[_pestana]),
        Expanded(
          child: Container(
            color: Paleta.hoja,
            child: Stack(
              children: [
                // Ondas de colores abajo, detras del contenido.
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 150,
                  child: IgnorePointer(child: ClipRect(child: FondoOndas())),
                ),
                Positioned.fill(
                  child: IndexedStack(
                    index: _pestana,
                    sizing: StackFit.expand,
                    children: [
                      PantallaDatos(
                        key: _claveDatos,
                        alCalcular: _alCalcular,
                        alNueva: _nuevaSimulacion,
                      ),
                      _resultado == null
                          ? _SinResultados(alIrADatos: () => setState(() => _pestana = 0))
                          : PantallaResultados(datos: _resultado!),
                      PantallaCasos(alElegir: _abrirCaso),
                      const PantallaTeoria(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        // LayoutBuilder da el ancho disponible: DISENO ADAPTATIVO.
        child: LayoutBuilder(
          builder: (context, caja) {
            if (caja.maxWidth >= 900) {
              // Pantalla ancha: barra lateral.
              return Row(
                children: [
                  NavigationRail(
                    selectedIndex: _pestana,
                    onDestinationSelected: (i) => setState(() => _pestana = i),
                    labelType: NavigationRailLabelType.all,
                    backgroundColor: Colors.white,
                    indicatorColor: Paleta.canarioBrillante,
                    selectedIconTheme: const IconThemeData(color: Paleta.texto),
                    unselectedIconTheme: const IconThemeData(color: Color(0xFF7E8F8A)),
                    selectedLabelTextStyle: const TextStyle(
                      color: Paleta.texto,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    unselectedLabelTextStyle: const TextStyle(
                      color: Color(0xFF7E8F8A),
                      fontSize: 12,
                    ),
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: BotonCalcular(onTap: _calcular),
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home_outlined),
                        label: Text('Datos'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.bar_chart),
                        label: Text('Resultados'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.format_list_bulleted),
                        label: Text('Casos'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        label: Text('Teoría'),
                      ),
                    ],
                  ),
                  Expanded(child: contenido),
                ],
              );
            }

            // Pantalla angosta (celular): barra de abajo.
            return Column(
              children: [
                Expanded(child: contenido),
                BarraNavegacion(
                  pestana: _pestana,
                  alElegir: (i) => setState(() => _pestana = i),
                  alCalcular: _calcular,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Lo que se ve en Resultados mientras todavia no se calcula nada.
class _SinResultados extends StatelessWidget {
  final VoidCallback alIrADatos;

  const _SinResultados({required this.alIrADatos});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(20),
          decoration: decoracionTarjeta(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bar_chart, size: 40, color: Paleta.textoSuave),
              const SizedBox(height: 10),
              Text('Todavía no hay resultados', style: estiloTitulo(tamano: 16)),
              const SizedBox(height: 6),
              const Text(
                'Llena los datos y presiona Calcular para ver la gráfica, '
                'las fuerzas y el campo eléctrico.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: alIrADatos,
                style: estiloBotonPrincipal(),
                child: const Text('IR A DATOS'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}