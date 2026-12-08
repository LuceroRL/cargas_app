import 'package:flutter/material.dart';

import 'pantalla_principal.dart';
import 'tema.dart';

// PUNTO DE ENTRADA DE LA APP
//
// main() arranca la aplicacion. AppCargas le pone el tema (tema.dart) y
// dice cual es la primera pantalla: la principal, con sus pestanas.

void main() => runApp(const AppCargas());

class AppCargas extends StatelessWidget {
  const AppCargas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simulador de cargas',
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: const PantallaPrincipal(),
    );
  }
}