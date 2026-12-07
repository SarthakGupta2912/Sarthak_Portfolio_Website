import 'dart:typed_data';

/// Non-web builds have no browser download target; the resume is a web action.
void downloadPdf(Uint8List bytes, String filename) {}
