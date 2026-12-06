import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openExternal(String url) async {
  final uri = Uri.parse(url);
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // A blocked popup or an unsupported scheme should never break the page.
    return false;
  }
}

/// Opens the visitor's mail app with [address] already in the "To" field.
///
/// The address is also put on the clipboard first, so it can be pasted when a
/// browser has no mail handler or hands off to a webmail composer that does
/// not read the mailto target.
Future<void> openEmail(String address) async {
  final mailto = Uri(scheme: 'mailto', path: address).toString();
  // Start the clipboard write while the page still has focus; awaiting it
  // first could outlive the click's user activation and block the mail app.
  final copied = Clipboard.setData(
    ClipboardData(text: address),
  ).catchError((Object _) {});
  final opened = await openExternal(mailto);
  await copied;
  if (!opened) {
    await openExternal(
      'https://mail.google.com/mail/?view=cm&fs=1&to=${Uri.encodeQueryComponent(address)}',
    );
  }
}
