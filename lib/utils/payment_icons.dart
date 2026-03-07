import 'package:flutter/material.dart';

IconData paymentIcon(String method) {
  switch (method) {
    case 'Cash':
      return Icons.payments_outlined;
    case 'Credit Card':
      return Icons.credit_card;
    case 'Debit Card':
      return Icons.credit_card_outlined;
    case 'GCash':
      return Icons.phone_android;
    case 'PayMaya':
      return Icons.account_balance_wallet_outlined;
    default:
      return Icons.attach_money;
  }
}