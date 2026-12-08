import 'package:flutter/material.dart';

import 'ondas.dart';
import 'tema.dart';

// COMPONENTES COMPARTIDOS
//
// Widgets pequenos que se usan en varias pantallas, para no repetir codigo.

/// Encabezado canario con titulo y las franjas onduladas abajo.
class EncabezadoApp extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final bool conRegreso;

  const EncabezadoApp({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.conRegreso = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Paleta.canarioProfundo,
      child: CustomPaint(
        painter: PintorOndasEncabezado(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            conRegreso ? 4 : 18,
            14,
            18,
            PintorOndasEncabezado.alturaBandas + 6,
          ),
          child: Row(
            children: [
              if (conRegreso)
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  color: Paleta.texto,
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: estiloTitulo(tamano: 20)),
                    if (subtitulo != null)
                      Text(
                        subtitulo!,
                        style: const TextStyle(fontSize: 12, color: Paleta.texto),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Boton en forma de pastilla. Oscuro si esta activa, claro si no.
/// Sirve para elegir entre opciones (1D / 2D, unidades, etc.).
class Pastilla extends StatelessWidget {
  final String texto;
  final bool activa;
  final VoidCallback? onTap;
  final IconData? icono;

  const Pastilla({
    super.key,
    required this.texto,
    required this.activa,
    required this.onTap,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    final colorTexto = activa ? Colors.white : Paleta.texto;
    return Opacity(
      // Si no se puede tocar (onTap es null), se ve mas tenue.
      opacity: (onTap != null || activa) ? 1 : 0.45,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: activa ? Paleta.texto : const Color(0xFFE9F1EC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 16, color: colorTexto),
                const SizedBox(width: 6),
              ],
              Text(
                texto,
                style: TextStyle(
                  fontSize: 13,
                  color: colorTexto,
                  fontWeight: activa ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta con titulo y contenido. Se usa para agrupar secciones.
class TarjetaBloque extends StatelessWidget {
  final String titulo;
  final List<Widget> hijos;

  const TarjetaBloque({super.key, required this.titulo, required this.hijos});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: decoracionTarjeta(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: estiloTitulo(tamano: 15)),
          const SizedBox(height: 10),
          ...hijos,
        ],
      ),
    );
  }
}

/// Etiqueta pequena de color (por ejemplo "1D", "Campo").
class EtiquetaEstado extends StatelessWidget {
  final String texto;
  final Color color;

  const EtiquetaEstado({super.key, required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Paleta.texto),
      ),
    );
  }
}

/// El boton redondo "+" con la leyenda "Calcular" debajo.
class BotonCalcular extends StatelessWidget {
  final VoidCallback onTap;

  const BotonCalcular({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Paleta.texto,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: const [
                BoxShadow(color: Paleta.sombra, blurRadius: 8, offset: Offset(0, 3)),
              ],
            ),
            child: const Icon(Icons.add, color: Paleta.canarioBrillante, size: 28),
          ),
          const SizedBox(height: 2),
          const Text(
            'Calcular',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Paleta.texto),
          ),
        ],
      ),
    );
  }
}

/// Barra de navegacion de abajo (celular): Datos, Resultados, Calcular,
/// Casos y Teoria. [pestana] va de 0 a 3 (el boton Calcular no cuenta).
class BarraNavegacion extends StatelessWidget {
  final int pestana;
  final ValueChanged<int> alElegir;
  final VoidCallback alCalcular;

  const BarraNavegacion({
    super.key,
    required this.pestana,
    required this.alElegir,
    required this.alCalcular,
  });

  Widget _item(IconData icono, String texto, int indice) {
    final activo = pestana == indice;
    final color = activo ? Paleta.texto : const Color(0xFF7E8F8A);
    return Expanded(
      child: InkWell(
        onTap: () => alElegir(indice),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              texto,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: activo ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [BoxShadow(color: Paleta.sombra, blurRadius: 12, offset: Offset(0, -3))],
      ),
      child: SizedBox(
        height: 70,
        child: Row(
          children: [
            _item(Icons.home_outlined, 'Datos', 0),
            _item(Icons.bar_chart, 'Resultados', 1),
            // El boton central sube 12 px para sobresalir de la barra.
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -12),
                child: BotonCalcular(onTap: alCalcular),
              ),
            ),
            _item(Icons.format_list_bulleted, 'Casos', 2),
            _item(Icons.menu_book_outlined, 'Teoría', 3),
          ],
        ),
      ),
    );
  }
}