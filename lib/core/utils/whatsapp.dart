import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies an ONG's WhatsApp [number] and tells the user.
// TODO: abrir o WhatsApp direto quando houver suporte a links externos
Future<void> copyWhatsAppNumber(BuildContext context, String number) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: number));
  messenger.showSnackBar(
    SnackBar(content: Text('WhatsApp da ONG copiado: $number')),
  );
}
