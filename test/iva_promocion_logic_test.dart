import 'package:flutter_test/flutter_test.dart';
import 'package:kolzumo_app/infrastructure/helpers/iva_calcular.dart';
import 'package:kolzumo_app/infrastructure/helpers/promocion_helper.dart';

void main() {
  group('IvaCalculator (IVA incluido en precio)', () {
    test('extrae IVA del 19% sobre precio con IVA incluido (\$1.200)', () {
      final iva = IvaCalculator.calcular(
        subtotal: 1200,
        porcentajeIva: 19,
        discriminaIva: true,
      );
      final base = IvaCalculator.calcularBase(
        subtotal: 1200,
        porcentajeIva: 19,
      );
      expect(base, closeTo(1008.4034, 0.01));
      expect(iva, closeTo(191.5966, 0.01));
      expect(base + iva, closeTo(1200, 0.0001));
    });

    test('retorna 0 cuando el cliente no discrimina IVA', () {
      final iva = IvaCalculator.calcular(
        subtotal: 1200,
        porcentajeIva: 19,
        discriminaIva: false,
      );
      expect(iva, 0.0);
    });
  });

  group('PromocionHelper (Cantidad, Encime y Descuento)', () {
    test('Cantidad: 2 docenas (24) regala 2, consume 26 de inventario', () {
      final bonificacion = PromocionHelper.calcularBonificacionDesdeCampos(
        promocionde: 'Cantidad',
        cantidadventa: 12,
        cantidadsobreventa: 1,
        porcentajesobreventa: null,
        cantidadVendida: 24,
      );
      expect(bonificacion, 2);
      expect(24 + bonificacion, 26);
    });

    test('Encime: sobre 20 con 10% regala 2, consume 22 de inventario', () {
      final bonificacion = PromocionHelper.calcularBonificacionDesdeCampos(
        promocionde: 'Encime',
        cantidadventa: 20,
        cantidadsobreventa: null,
        porcentajesobreventa: 10,
        cantidadVendida: 20,
      );
      expect(bonificacion, 2);
      expect(20 + bonificacion, 22);
    });

    test('Descuento no genera bonificación en unidades', () {
      final bonificacion = PromocionHelper.calcularBonificacionDesdeCampos(
        promocionde: 'Descuento',
        cantidadventa: 1,
        cantidadsobreventa: null,
        porcentajesobreventa: 10,
        cantidadVendida: 24,
      );
      expect(bonificacion, 0);
    });
  });
}

