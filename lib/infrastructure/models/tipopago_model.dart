import 'package:flutter/material.dart';

enum TipoPago {
  completo,
  creditoparcial,
  credito,
}

extension TipoPagoExtension on TipoPago {
  String get titulo {
    switch (this) {
      case TipoPago.completo:
        return 'Pago completo';
      case TipoPago.credito:
        return 'A crédito';
      case TipoPago.creditoparcial:
        return 'Crédito parcial';
    }
  }

  String get descripcion {
    switch (this) {
      case TipoPago.completo:
        return 'Cancela el valor total de la compra.';
      case TipoPago.credito:
        return 'Genera una venta a crédito.';
      case TipoPago.creditoparcial:
        return 'Realiza un abono y deja un saldo pendiente.';
    }
  }

  IconData get icono {
    switch (this) {
      case TipoPago.completo:
        return Icons.payments;
      case TipoPago.credito:
        return Icons.credit_score;
      case TipoPago.creditoparcial:
        return Icons.account_balance_wallet;
    }
  }
}