
/// UNIDADES
///
/// El programa trabaja SIEMPRE en unidades del SI (coulombs y metros).
/// Si el usuario escribe uC, nC, cm, etc., aqui se convierte ANTES de
/// calcular. Asi fisica.dart no tiene que preocuparse por unidades.
///
/// Idea: cada unidad guarda su "factor", que es cuantas unidades SI vale 1.
///   1 uC = 0.000001 C   ->  factor 1e-6
///   1 cm = 0.01 m       ->  factor 0.01
 
enum UnidadCarga {
  c('C', 1),
  mc('mC', 1e-3),
  uc('\u00b5C', 1e-6), // \u00b5 es la letra "micro"
  nc('nC', 1e-9);
 
  const UnidadCarga(this.simbolo, this.factor);
 
  final String simbolo; // lo que se muestra en pantalla
  final double factor; // cuantos coulombs vale 1 de esta unidad
 
  /// Convierte un valor escrito en esta unidad a coulombs.
  double aCoulombs(double valor) => valor * factor;
 
  /// Convierte coulombs a esta unidad (para mostrar resultados).
  double desdeCoulombs(double coulombs) => coulombs / factor;
}
 
enum UnidadLongitud {
  m('m', 1),
  cm('cm', 0.01),
  mm('mm', 0.001);
 
  const UnidadLongitud(this.simbolo, this.factor);
 
  final String simbolo;
  final double factor; // cuantos metros vale 1 de esta unidad
 
  /// Convierte un valor escrito en esta unidad a metros.
  double aMetros(double valor) => valor * factor;
 
  /// Convierte metros a esta unidad.
  double desdeMetros(double metros) => metros / factor;
}