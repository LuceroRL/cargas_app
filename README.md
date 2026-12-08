# Simulador de cargas eléctricas, fuerzas y campo eléctrico

- **Materia:** Mecánica y Electromagnetismo · Proyecto final del tercer parcial
- **Profesor:** David Correa Coyac
- **Grupo:** 2CM3
- **Carrera:** Ingeniería en Sistemas Computacionales
- **Escuela:** Escuela Superior de Cómputo (ESCOM), Instituto Politécnico Nacional (IPN)

## Integrantes

- Ávila Santamaría Héctor Ahmed
- Romero León Lucero Guadalupe
## Capturas

| Datos | Resultados |
|---|---|
| <img src="capturas/caso2_datos.jpeg" width="260"> | <img src="capturas/caso2_resultados.jpeg" width="260"> |

## Video de evidencia

https://youtube.com/shorts/V-YUkCpoobA?feature=share

## Descripción

Aplicación que representa cargas eléctricas puntuales en **1D o 2D** y calcula:

- las **fuerzas individuales** que actúan sobre una carga elegida (ley de Coulomb),
- la **fuerza neta** como suma vectorial (principio de superposición),
- el **campo eléctrico total** en varios puntos definidos por el usuario.

Muestra los resultados con distancias, componentes, magnitud, dirección o sentido, una gráfica
(cargas con su signo, flechas de fuerza, campo en vectores o mapa de intensidad) y una
interpretación física escrita. Además comprueba la relación **F = qE**.

Funciona en celular (APK de Android), tablet y navegador, con diseño adaptativo.

## Lenguaje, librerías y herramientas

- **Lenguaje:** Dart 3 con **Flutter 3.50.1** (canal stable).
- **Librerías:** solo el SDK de Flutter (`material`, `dart:math`) y `flutter_test` para las pruebas.
  No se usan paquetes externos.
- **Tipografías:** Montserrat Alternates y Open Sans (Google Fonts), incluidas en `assets/fonts/`.
- **Herramientas de inteligencia artificial:** Claude (Anthropic), usado para apoyar el diseño de la
  app, escribir y explicar el código, generar las pruebas automáticas y revisar los cálculos.

## Requisitos

1. [Flutter SDK](https://docs.flutter.dev/get-started/install) (se probó con la versión 3.50.1).
2. Git.
3. Para generar el APK: Android Studio con el Android SDK y el NDK instalados.

Comprueba tu instalación con:

```
flutter doctor
```

## Instalación y ejecución

```
git clone https://github.com/LuceroRL/cargas_app.git
cd cargas_app
flutter pub get
```

Ejecutar en el navegador:

```
flutter run -d chrome
```

Ejecutar en un celular Android conectado (con la depuración USB activada):

```
flutter run
```

Generar el APK:

```
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

Correr las pruebas automáticas (37 pruebas):

```
flutter test
```

## Cómo usar la app

1. En **Datos**, elige **1D** o **2D** y la cantidad de cargas (mínimo 2 en 1D y 3 en 2D; máximo 5).
2. Elige las unidades: carga en C, mC, µC o nC; longitud en m, cm o mm.
3. Escribe cada carga **con su signo** y su **posición**. Si prefieres, cambia a **Distancia**:
   en 1D se da la distancia desde la carga anterior; en 2D, la distancia `r` y el ángulo desde q1.
4. Elige la carga **sobre la que se calcula la fuerza**.
5. Define **al menos 3 puntos** para el campo eléctrico.
6. Presiona **Calcular**. Si hay un error, el campo se marca en rojo y la app avisa cuál es.
7. En **Resultados** verás la gráfica (puedes cambiar entre vectores, mapa de intensidad o sin campo),
   las fuerzas, el campo y la interpretación.
8. En **Casos** puedes cargar con un toque los tres casos de prueba. **Nueva simulación** empieza de cero.

### Ejemplo de uso (Caso 2, 2D)

| Carga | Valor | Posición |
|---|---|---|
| q1 | +4 µC | (0, 0) m |
| q2 | −3 µC | (3, 0) m |
| q3 | +2 µC | (0, 4) m |

Fuerza sobre **q3**:

- De q1: 0.004495 N hacia +y (repulsiva).
- De q2: 0.002158 N, componentes (0.001295, −0.001726) N (atractiva).
- **Fuerza neta:** (0.001295, 0.002769) N, magnitud 0.003057 N, dirección 64.94° desde el eje +x.

## Modelo físico

- Ley de Coulomb: `F = k·|q1·q2| / r²`, con `k = 8.99 × 10⁹ N·m²/C²`.
- Campo eléctrico: `E = k·|q| / r²`.
- Relación: `F = q·E`.
- Superposición: la fuerza neta y el campo total son la suma **vectorial** de sus contribuciones.
- La dirección de cada vector depende del signo de las cargas. Una carga no ejerce fuerza sobre sí misma.

Internamente todo se convierte a **unidades del SI** (coulombs y metros) antes de calcular.

## Casos de prueba

Los resultados están comprobados con cálculos hechos a mano y con pruebas automáticas
(`test/fisica_test.dart`).

| Caso | Datos | Resultado |
|---|---|---|
| 1 (1D) | q1 = +2 µC en 0 m, q2 = −3 µC en 0.6 m | Fuerza sobre q1: 0.1498 N, atractiva, hacia +x |
| 2 (2D) | q1, q2 y q3 de la tabla de arriba | Fuerza neta sobre q3: 0.003057 N a 64.94° |
| 3 (campo) | Las mismas 3 cargas | P1 (1.5, 0): (28 314.82, −922.48) N/C · P2 (0, 3): (1 059.48, −15 043.93) N/C · P3 (−2, 0): (−8 313.25, −804.09) N/C |

## Validaciones

- Los datos deben ser numéricos (se acepta coma decimal y notación científica).
- No puede haber dos cargas en la misma posición.
- El campo no se calcula sobre la posición de una carga.
- Una carga no puede valer 0.
- Mínimo de cargas y de puntos de campo según la dimensión.

## Estructura del proyecto

```
lib/
  main.dart                 arranque de la app
  carga.dart                clase Carga (en unidades SI)
  vector.dart               clase Vec2 (suma, magnitud, ángulo)
  unidades.dart             conversión de unidades
  fisica.dart               ley de Coulomb, campo y superposición
  validaciones.dart         revisión de los datos
  interpretacion.dart       textos de interpretación física
  datos.dart                paquete de datos que viaja entre pantallas
  tema.dart                 colores, fuentes y estilos
  ondas.dart                ondas de colores decorativas
  componentes.dart          encabezado, pastillas, tarjetas, navegación
  grafica.dart              dibujo de cargas, fuerzas y campo
  pantalla_principal.dart   marco y navegación (adaptativa)
  pantalla_datos.dart       captura de datos
  pantalla_resultados.dart  gráfica y resultados
  pantalla_casos.dart       casos de prueba
  pantalla_teoria.dart      fundamento físico
test/
  fisica_test.dart
  validaciones_test.dart
  interpretacion_test.dart
assets/fonts/               tipografías
```

La **física** (`fisica.dart`) no depende de ninguna pantalla: recibe cargas y devuelve vectores.

## Limitaciones del modelo de cargas puntuales

- Las cargas puntuales no tienen tamaño: si la distancia tiende a cero, la fuerza tiende a infinito.
- Los objetos reales tienen la carga repartida; solo se parecen a una carga puntual a distancias grandes.
- Es electrostática: no considera movimiento, campos magnéticos ni radiación.
- Supone vacío: en un medio material cambia la constante k.
- No toma en cuenta que los conductores redistribuyen su carga.
- Los modelos 1D y 2D son simplificaciones del espacio tridimensional.
