import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sarthak_portfolio/resume/resume_pdf.dart';

/// The Lite edition is static HTML, so it downloads a snapshot of the
/// generated resume instead of building one in the browser.
///
/// Regenerate the snapshot after changing resume content:
/// `WRITE_RESUME_SNAPSHOT=1 flutter test test/resume_snapshot_test.dart`
/// (on PowerShell: `$env:WRITE_RESUME_SNAPSHOT='1'; flutter test ...`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('resume snapshot for the Lite edition is a two-page PDF', () async {
    final bytes = await buildResumePdf();
    expect(resumePageCount(bytes), 2);
    if (Platform.environment['WRITE_RESUME_SNAPSHOT'] == '1') {
      File('web/Sarthak_Gupta_Resume.pdf').writeAsBytesSync(bytes);
    }
  });
}
