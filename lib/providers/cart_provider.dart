import 'package:flutter/material.dart';
import 'package:kolzumo_app/infrastructure/helpers/iva_calcular.dart';
import 'package:kolzumo_app/infrastructure/models/promocion_model.dart';

import '../infrastructure/models/cliente_model.dart';
import 'inventario_provider.dart';
import 'precio_provider.dart';

class CartProvider extends ChangeNotifier {
  // * Variables
  final Map<int, int> _items = {};
  final Map<int, int> _temquantity = {};
  Map<int, int> get items => _items;

  // * Controllers
  final Map<int, TextEditingController> _controllers = {};

  TextEditingController controllerOf(int idProducto) {
    return _controllers.putIfAbsent(
      idProducto,
      () => TextEditingController(text: quantityOf(idProducto).toString()),
    );
  }

  int quantityOf(int idProducto) {
    return _temquantity[idProducto] ?? 0;
  }

  // * Carrito methods
  void addItem(int idProducto) {
    if (_items.containsKey(idProducto)) return;

    final qty = _temquantity[idProducto] ?? 0;

    // no agregar si no hay cantidad
    if (qty <= 0) return;

    // si ya existe, sumar
    if (_items.containsKey(idProducto)) {
      _items[idProducto] = _items[idProducto]! + qty;
    } else {
      _items[idProducto] = qty;
    }
    
    notifyListeners();
  }

  bool inCart(int idProducto) {
    return _items.containsKey(idProducto);
  }

  // * Contador methods

  void increment(int idProducto) {
    _temquantity[idProducto] = (_temquantity[idProducto] ?? 0) + 1;
    notifyListeners();
  }

  void decrement(int idProducto) {
    if (!_temquantity.containsKey(idProducto)) return;

    final current = _temquantity[idProducto]!;
    _temquantity[idProducto] = current - 1;
    
    notifyListeners();
  }

  void remove(int idProducto) {
    _temquantity.remove(idProducto);
    if (_items.containsKey(idProducto)) {
      _items.remove(idProducto);
    }
    notifyListeners();
  }

  // * Modifica cantidad por text controller 
  void setQuantity(int idProducto, int nuevaCantidad) {
    if (nuevaCantidad <= 0) {
      _temquantity.remove(idProducto);
    } else {
      _temquantity[idProducto] = nuevaCantidad;
    }

    notifyListeners();
  }

  // * Limpia lista en carrito y contador
  void clear() {
    _items.clear();
    _temquantity.clear();
    notifyListeners();
  }

  // * Calculos venta 

  double calcularTotal(
    List<MapEntry<int, int>> items,
    InventarioProvider inventario,
    PreciosProvider precio,
    Cliente cliente,) {

    double total = 0;

    for (final entry in items) {
      final product = inventario.getById(entry.key);
      final precioItem = precio.getByIds(entry.key, cliente.idcategoriaCliente);

      if (product != null && precioItem != null) {
        
        total += precioItem.valor * entry.value;
      }
    }

    return total;
  }

  double calcularDescuento(
    List<Promocion> promocion,
    InventarioProvider inventario,
    PreciosProvider precio,
    Cliente cliente,
    List<MapEntry<int, int>> itemsCart,
  ) {
    double descuento = 0;

    for (final entry in promocion) {
      if (entry.promocionde != 'Descuento') continue;
      final precioItem = precio.getByIds(entry.idproducto, cliente.idcategoriaCliente);
      final match = itemsCart.where((item) => item.key == entry.idproducto);
      if (precioItem == null || match.isEmpty) continue;

      final cantidadItem = match.first.value;
      final porcentaje = entry.porcentajesobreventa ?? 0;
      descuento += (precioItem.valor * cantidadItem) * (porcentaje / 100);
    }

    return descuento;
  }

  /// Extrae el IVA incluido sobre el valor neto (post-descuento) de cada línea
  /// cuando el cliente discrimina IVA (`ivadiscrimina == 1`).
  double calcularIVA(
    List<MapEntry<int, int>> itemsCarrito,
    InventarioProvider inventario,
    PreciosProvider precio,
    Cliente cliente, {
    List<Promocion> promocionesDescuento = const [],
  }) {
    if (cliente.ivadiscrimina != 1) return 0.0;

    final descuentosPorProducto = <int, int>{
      for (final p in promocionesDescuento)
        if (p.promocionde == 'Descuento') p.idproducto: p.porcentajesobreventa ?? 0,
    };

    double totalIVA = 0;

    for (final entry in itemsCarrito) {
      final product = inventario.getById(entry.key);
      final precioItem = precio.getByIds(entry.key, cliente.idcategoriaCliente);

      if (product != null && precioItem != null) {
        final subtotalLinea = precioItem.valor * entry.value;
        final pctDesc = descuentosPorProducto[entry.key] ?? 0;
        final valorNetoLinea = subtotalLinea * (1 - (pctDesc / 100));

        totalIVA += IvaCalculator.calcular(
          subtotal: valorNetoLinea,
          porcentajeIva: product.porcentajeiva,
          discriminaIva: true,
        );
      }
    }

    return totalIVA;
  }

}