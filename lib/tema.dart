import 'package:flutter/material.dart';

// TEMA DE LA APP
//
// Aqui se define UNA SOLA VEZ como se ve la app: colores, tipografias y
// estilos de botones, campos y tarjetas. Las pantallas no escriben colores
// a mano: usan Paleta.algo y las funciones de este archivo.
// Si quieres cambiar un tono, lo cambias aqui y cambia en toda la app.

class Paleta {
  // Colores de la imagen de referencia (hilos DMC)
  static const canarioProfundo = Color(0xFFF5A800); // encabezado, carga positiva
  static const canarioBrillante = Color(0xFFF7CE00);
  static const amarilloClaro = Color(0xFFF7DF8A);
  static const nilo = Color(0xFFA8D8B9);
  static const niloVerde = Color(0xFF8DC59A);
  static const verdeMar = Color(0xFF5FB3AC); // carga negativa

  // Colores de apoyo: la paleta es toda clara, asi que hace falta un color
  // oscuro para que el texto y los botones se puedan leer.
  static const texto = Color(0xFF1F3B38); // texto, botones y acentos
  static const textoSuave = Color(0xFF3A5D58); // texto secundario
  static const fondo = Color(0xFFFDF6D8); // fondo detras de todo
  static const hoja = Color(0xFFFFF8E1); // fondo del contenido
  static const tarjeta = Colors.white; // fondo de las tarjetas
  static const sombra = Color(0x221F3B38); // sombra suave de las tarjetas
  static const error = Color(0xFFA32D2D); // mensajes de error
  static const exito = Color(0xFF0F6E56); // mensajes de "todo bien"
  static const fuerzaIndividual = Color(0xFFB87400); // flechas de fuerzas
}

// Nombres de las familias de letra (deben coincidir con pubspec.yaml).
const String fuenteTitulos = 'MontserratAlternates';
const String fuenteCuerpo = 'OpenSans';

/// Estilo para titulos: Montserrat Alternates en negritas.
TextStyle estiloTitulo({double tamano = 18, Color color = Paleta.texto}) {
  return TextStyle(
    fontFamily: fuenteTitulos,
    fontWeight: FontWeight.w700,
    fontSize: tamano,
    color: color,
  );
}

/// El tema general de la aplicacion.
ThemeData construirTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Paleta.canarioBrillante,
    brightness: Brightness.light,
  ).copyWith(
    primary: Paleta.canarioBrillante,
    onPrimary: Paleta.texto,
    secondary: Paleta.verdeMar,
    onSecondary: Paleta.texto,
    surface: Paleta.fondo,
    onSurface: Paleta.texto,
    error: Paleta.error,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    fontFamily: fuenteCuerpo,
    scaffoldBackgroundColor: Paleta.fondo,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Paleta.texto,
      displayColor: Paleta.texto,
    ),
  );
}

/// Boton principal: verde oscuro con letra canario, forma de pastilla.
ButtonStyle estiloBotonPrincipal() {
  return ElevatedButton.styleFrom(
    backgroundColor: Paleta.texto,
    foregroundColor: Paleta.canarioBrillante,
    disabledBackgroundColor: const Color(0xFFCBD6D0),
    disabledForegroundColor: const Color(0xFF7C8C87),
    elevation: 0,
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
    shape: const StadiumBorder(),
    textStyle: const TextStyle(
      fontFamily: fuenteTitulos,
      fontWeight: FontWeight.w700,
      fontSize: 13,
      letterSpacing: 1.2,
    ),
  );
}

/// Aspecto de los campos de texto. Si [errorTexto] trae algo, el campo se
/// pone rojo y muestra ese mensaje (lo que devuelven las validaciones).
InputDecoration decoracionCampo(String etiqueta, {String? errorTexto}) {
  OutlineInputBorder borde(Color color, double ancho) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: ancho),
    );
  }

  const suave = Color(0xFFB9D4C4);

  return InputDecoration(
    labelText: etiqueta,
    errorText: errorTexto,
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    labelStyle: const TextStyle(color: Paleta.textoSuave),
    border: borde(suave, 1.2),
    enabledBorder: borde(suave, 1.2),
    focusedBorder: borde(Paleta.texto, 2),
    errorBorder: borde(Paleta.error, 1.4),
    focusedErrorBorder: borde(Paleta.error, 2),
  );
}

/// Aspecto de las tarjetas: blancas, esquinas redondas y sombra suave.
BoxDecoration decoracionTarjeta() {
  return BoxDecoration(
    color: Paleta.tarjeta,
    borderRadius: BorderRadius.circular(18),
    boxShadow: const [
      BoxShadow(color: Paleta.sombra, blurRadius: 10, offset: Offset(0, 3)),
    ],
  );
}