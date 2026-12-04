/// Calcula la extracción de IVA sobre precios que YA tienen IVA incluido
/// (según especificación del backend KolZumo).
class IvaCalculator {
  /// Extrae el valor del IVA incluido en [subtotal] (valor con promoción aplicada).
  /// Si [discriminaIva] es false o [porcentajeIva] <= 0, retorna 0.
  static double calcular({
    required double subtotal,
    required int porcentajeIva,
    bool discriminaIva = true,
  }) {
    if (!discriminaIva || porcentajeIva <= 0 || subtotal <= 0) return 0.0;
    final base = calcularBase(subtotal: subtotal, porcentajeIva: porcentajeIva);
    return subtotal - base;
  }

  /// Calcula la base gravable (valor antes de IVA) de un precio con IVA incluido.
  static double calcularBase({
    required double subtotal,
    required int porcentajeIva,
  }) {
    if (porcentajeIva <= 0 || subtotal <= 0) return subtotal;
    return subtotal / (1 + (porcentajeIva / 100));
  }
}