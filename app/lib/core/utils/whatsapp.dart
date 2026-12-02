import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Copia o número de WhatsApp para a área de transferência e avisa o usuário.
Future<void> copyWhatsAppNumber(BuildContext context, String number) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: number));
  messenger.showSnackBar(SnackBar(content: Text('WhatsApp copiado: $number')));
}
