import 'package:flutter/material.dart';

import 'componentes.dart';
import 'tema.dart';

// PANTALLA DE CASOS DE PRUEBA
//
// Muestra los tres casos del proyecto como tarjetas. Al tocar uno, la app
// carga sus datos en la pantalla de Datos y los calcula (lo decide la
// pantalla principal con el aviso alElegir).

class _Caso {
  final int numero;
  final String etiqueta; // "1D", "2D" o "Campo" (sirve para el filtro)
  final Color colorEtiqueta;
  final String izqTitulo;
  final String izqDetalle;
  final String derTitulo;
  final String derDetalle;
  final String resumen;

  const _Caso({
    required this.numero,
    required this.etiqueta,
    required this.colorEtiqueta,
    required this.izqTitulo,
    required this.izqDetalle,
    required this.derTitulo,
    required this.derDetalle,
    required this.resumen,
  });
}

// Los resultados de cada resumen son los mismos que comprueban las
// pruebas automaticas (test/fisica_test.dart).
const List<_Caso> _casos = [
  _Caso(
    numero: 1,
    etiqueta: '1D',
    colorEtiqueta: Paleta.amarilloClaro,
    izqTitulo: 'q1',
    izqDetalle: '+2 µC en 0 m',
    derTitulo: 'q2',
    derDetalle: '-3 µC en 0.6 m',
    resumen: 'Fuerza sobre q1: 0.1498 N, atractiva, hacia +x',
  ),
  _Caso(
    numero: 2,
    etiqueta: '2D',
    colorEtiqueta: Paleta.amarilloClaro,
    izqTitulo: 'q1 y q2',
    izqDetalle: '+4 µC en (0, 0) y -3 µC en (3, 0)',
    derTitulo: 'q3',
    derDetalle: '+2 µC en (0, 4)',
    resumen: 'Fuerza neta sobre q3: 3.057 mN a 64.94 grados',
  ),
  _Caso(
    numero: 3,
    etiqueta: 'Campo',
    colorEtiqueta: Paleta.nilo,
    izqTitulo: '3 cargas',
    izqDetalle: 'q1, q2 y q3 del Caso 2',
    derTitulo: 'P1, P2, P3',
    derDetalle: '(1.5, 0), (0, 3), (-2, 0)',
    resumen: 'Campo total en cada punto: |E| en P1 = 28 330 N/C',
  ),
];

class PantallaCasos extends StatefulWidget {
  final void Function(int caso) alElegir;

  const PantallaCasos({super.key, required this.alElegir});

  @override
  State<PantallaCasos> createState() => _PantallaCasosState();
}

class _PantallaCasosState extends State<PantallaCasos> {
  String _filtro = 'Todos';

  Widget _tarjeta(_Caso c) {
    const suave = TextStyle(fontSize: 12, color: Paleta.textoSuave);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        elevation: 2,
        shadowColor: Paleta.sombra,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => widget.alElegir(c.numero),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Caso ${c.numero}', style: estiloTitulo(tamano: 14)),
                    EtiquetaEstado(texto: c.etiqueta, color: c.colorEtiqueta),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.izqTitulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(c.izqDetalle, style: suave),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward, size: 18, color: Paleta.textoSuave),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(c.derTitulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(c.derDetalle, style: suave, textAlign: TextAlign.end),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  children: [
                    Expanded(child: Text(c.resumen, style: suave)),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F3E8),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(Icons.chevron_right, size: 20, color: Paleta.texto),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibles = _casos.where((c) => _filtro == 'Todos' || c.etiqueta == _filtro);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final f in const ['Todos', '1D', '2D', 'Campo'])
                    Pastilla(
                      texto: f,
                      activa: _filtro == f,
                      onTap: () => setState(() => _filtro = f),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              for (final c in visibles) _tarjeta(c),
              const Text(
                'Toca un caso para cargar sus datos y ver los resultados.',
                style: TextStyle(fontSize: 12, color: Paleta.textoSuave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}