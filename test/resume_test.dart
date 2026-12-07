import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sarthak_portfolio/content/content.dart';
import 'package:sarthak_portfolio/resume/resume_pdf.dart';

void main() {
  test('resume content follows the live portfolio experience', () {
    final data = buildResumeData();
    expect(data.headline, contains('Software Developer'));
    expect(data.headline, contains('AI Application Developer'));
    expect(data.jobs, hasLength(PortfolioContent.experience.length));
    for (final entry in PortfolioContent.experience) {
      final job = data.jobs.firstWhere((job) => job.company == entry.company);
      expect(job.role, entry.role);
      expect(job.period, entry.period);
      expect(job.bullets, isNotEmpty);
    }
    expect(data.projects.map((project) => project.title).join(' '), contains('PathKosh'));
    expect(data.projects.map((project) => project.title).join(' '), contains('LIMS'));
    expect(data.education, isNotEmpty);
  });

  test('experience years follow the calendar', () {
    final early = buildResumeData(now: DateTime(2026, 12, 7));
    final later = buildResumeData(now: DateTime(2030, 1, 1));
    expect(early.summary, contains('3+ years'));
    expect(later.summary, contains('6+ years'));
  });

  test('resume is a linked text PDF in the two-page reference layout', () async {
    final bytes = await buildResumePdf();
    final raw = latin1.decode(bytes, allowInvalid: true);
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(resumePageCount(bytes), 2);
    // ATS-friendly: no images, QR codes or embedded photos.
    expect(raw, isNot(contains('/Subtype /Image')));
    // Masked links point at the real destinations.
    expect(raw, contains('mailto:sarthakgupta2912@gmail.com'));
    expect(raw, contains('https://www.linkedin.com/in/sarthakgupta2912/'));
    expect(raw, contains('https://github.com/SarthakGupta2912'));
    expect(raw, contains('https://play.google.com/store/apps/details?id=com.Sarthak.pathkosh'));
    expect(raw, contains('https://play.google.com/store/apps/details?id=com.Sarthak.lims'));
  });
}
