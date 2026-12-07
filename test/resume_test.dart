import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sarthak_portfolio/content/content.dart';
import 'package:sarthak_portfolio/resume/resume_pdf.dart';

void main() {
  test('resume content follows the live portfolio experience', () {
    final data = buildResumeData();
    expect(data.headline, contains('Software Engineer'));
    expect(data.headline, contains('AI Developer'));
    expect(data.jobs, hasLength(PortfolioContent.experience.length));
    for (final entry in PortfolioContent.experience) {
      final job = data.jobs.firstWhere((job) => job.company == entry.company);
      expect(job.role, entry.role);
      expect(job.period, entry.period);
      expect(job.bullets, isNotEmpty);
    }
    expect(data.projects.map((project) => project.title), contains('PathKosh'));
    expect(data.education, isNotEmpty);
  });

  test('experience years follow the calendar', () {
    final early = buildResumeData(now: DateTime(2026, 12, 7));
    final later = buildResumeData(now: DateTime(2030, 1, 1));
    expect(early.summary, contains('3+ years'));
    expect(later.summary, contains('6+ years'));
  });

  test('resume is a text PDF of at most two pages', () async {
    final bytes = await buildResumePdf();
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(resumePageCount(bytes), inInclusiveRange(1, 2));
    // ATS-friendly: no images, QR codes or embedded photos.
    expect(
      latin1.decode(bytes, allowInvalid: true),
      isNot(contains('/Subtype /Image')),
    );
  });
}
