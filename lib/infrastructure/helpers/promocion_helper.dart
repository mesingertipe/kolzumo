import '../models/promocion_model.dart';

class PromocionHelper {
  /// Calcula las unidades bonificadas (obsequio) para promociones de tipo
  /// `Cantidad` (unidades fijas por bloque) o `Encime` (% en producto por bloque).
  static int calcularBonificacionDesdeCampos({
    required String promocionde,
    required int cantidadventa,
    int? cantidadsobreventa,
    int? porcentajesobreventa,
    required int cantidadVendida,
  }) {
    if (promocionde == 'Descuento' ||
        cantidadventa <= 0 ||
        cantidadVendida < cantidadventa) {
      return 0;
    }

    final veces = cantidadVendida ~/ cantidadventa;

    if (promocionde == 'Cantidad') {
      return veces * (cantidadsobreventa ?? 0);
    }

    if (promocionde == 'Encime') {
      // Según aclaración del backend, el porcentaje de Encime viene en
      // porcentajesobreventa (fallback a cantidadsobreventa por registros legacy).
      final pct = porcentajesobreventa ?? cantidadsobreventa ?? 0;
      if (pct <= 0) return 0;
      final bonificacionPorBloque = (cantidadventa * pct / 100).floor();
      return veces * bonificacionPorBloque;
    }

    return 0;
  }

  /// Retorna el consumo total real de inventario: cantidad vendida + bonificación.
  static int calcularConsumoStock(
    Promocion? promocion,
    int cantidadVenta,
  ) {
    if (promocion == null) return cantidadVenta;
    final bonificacion = calcularBonificacion(promocion, cantidadVenta);
    return cantidadVenta + bonificacion;
  }

  /// Retorna únicamente la cantidad de unidades obsequiadas (sin cobrar).
  static int calcularBonificacion(
    Promocion? promocion,
    int cantidadVenta,
  ) {
    if (promocion == null) return 0;
    return calcularBonificacionDesdeCampos(
      promocionde: promocion.promocionde,
      cantidadventa: promocion.cantidadventa,
      cantidadsobreventa: promocion.cantidadsobreventa,
      porcentajesobreventa: promocion.porcentajesobreventa,
      cantidadVendida: cantidadVenta,
    );
  }
}