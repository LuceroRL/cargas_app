import 'package:flutter/material.dart';

import 'componentes.dart';
import 'interpretacion.dart';
import 'tema.dart';

// PANTALLA DE TEORIA
//
// Resume el fundamento fisico, las unidades y como usar la app.
// Los textos de signo, distancia, fuerza neta, campo y limitaciones son los
// mismos que usa interpretacion.dart en los resultados.

class PantallaTeoria extends StatelessWidget {
  const PantallaTeoria({super.key});

  /// Una formula, con letra destacada.
  Widget _formula(String texto) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F3E8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(texto, style: estiloTitulo(tamano: 15)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TarjetaBloque(
                titulo: 'Ley de Coulomb',
                hijos: [
                  _formula('F = k · |q1 · q2| / r²'),
                  const Text(
                    'k = 8.99 × 10^9 N·m²/C². La fuerza entre dos cargas puntuales '
                    'es proporcional al producto de sus cargas e inversamente '
                    'proporcional al cuadrado de la distancia r que las separa.',
                  ),
                  const SizedBox(height: 6),
                  const Text(textoSigno),
                  const SizedBox(height: 6),
                  const Text(textoDistancia),
                ],
              ),
              const TarjetaBloque(
                titulo: 'Principio de superposición',
                hijos: [Text(textoFuerzaNeta)],
              ),
              TarjetaBloque(
                titulo: 'Campo eléctrico',
                hijos: [
                  _formula('E = k · |q| / r²'),
                  _formula('F = q · E'),
                  const Text(textoCampo),
                ],
              ),
              const TarjetaBloque(
                titulo: 'Unidades que usa la app',
                hijos: [
                  Text(
                    'Puedes escribir las cargas en C, mC, µC o nC, y las distancias '
                    'en m, cm o mm. La app lo convierte todo a coulombs y metros '
                    'antes de calcular. Los resultados salen en newtons (N) para la '
                    'fuerza y en N/C para el campo.',
                  ),
                ],
              ),
              const TarjetaBloque(
                titulo: 'Cómo usar la app',
                hijos: [
                  Text(
                    '1. En Datos, elige 1D o 2D y la cantidad de cargas.\n'
                    '2. Escribe cada carga con su signo y su posición (o su '
                    'distancia, si prefieres ese modo).\n'
                    '3. Elige la carga sobre la que se calcula la fuerza y al menos '
                    '3 puntos para el campo.\n'
                    '4. Presiona Calcular: verás la gráfica, las fuerzas, el campo '
                    'y su interpretación.\n'
                    '5. En Casos puedes cargar los tres ejemplos de prueba con un '
                    'toque, y con Nueva simulación empiezas de cero.',
                  ),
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
            ],
          ),
        ),
      ),
    );
  }
}