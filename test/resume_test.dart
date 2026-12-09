import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sarthak_portfolio/resume/resume_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('experience years follow the calendar', () {
    final early = buildResumeData(now: DateTime(2026, 12, 7));
    final later = buildResumeData(now: DateTime(2030, 1, 1));
    expect(early.summaryLead, contains('3+ years'));
    expect(later.summaryLead, contains('6+ years'));
  });

  test('resume is a two-page text PDF with a vector QR and links', () async {
    final bytes = await buildResumePdf(now: DateTime(2026, 12, 7));
    final raw = latin1.decode(bytes, allowInvalid: true);
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(resumePageCount(bytes), 2);
    // Real embedded fonts, no raster images (the QR is vector).
    expect(raw, contains('LiberationSans'));
    expect(raw, isNot(contains('/Subtype /Image')));
    // Masked links point at the same destinations as the source PDF.
    for (final url in [
      'mailto:sarthakgupta2912@gmail.com',
      'https://www.linkedin.com/in/sarthakgupta2912/',
      'https://github.com/SarthakGupta2912',
      'https://sarthakgupta2912.github.io/Sarthak_Portfolio_Website/',
      'https://drive.google.com/file/d/1oTVVP0BWlnSpawTK0GNRwbL3xR1U5-ns/view?usp=drive_link',
      'https://play.google.com/store/apps/details?id=com.Sarthak.pathkosh',
      'https://play.google.com/store/apps/details?id=com.Sarthak.lims',
      'https://github.com/SarthakGupta2912/Disk-Scheduling-Algorithms-OS-Unity',
    ]) {
      expect(raw, contains(url), reason: url);
    }
  });
}
