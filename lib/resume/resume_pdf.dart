import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../content/content.dart';

/// One job block on the resume.
class ResumeJob {
  const ResumeJob({
    required this.role,
    required this.company,
    required this.period,
    required this.bullets,
  });

  final String role;
  final String company;
  final String period;
  final List<String> bullets;
}

/// One project block on the resume.
class ResumeProject {
  const ResumeProject({
    required this.title,
    required this.subtitle,
    required this.bullets,
  });

  final String title;
  final String subtitle;
  final List<String> bullets;
}

/// One "label: items" line under Core Skills.
class ResumeSkill {
  const ResumeSkill(this.label, this.items);

  final String label;
  final String items;
}

/// Everything the PDF renders, derived from the live portfolio content.
///
/// This is the only place the resume reads its facts from, so a new company,
/// role, period or shipped build on the site is in the next generated PDF.
class ResumeData {
  const ResumeData({
    required this.name,
    required this.headline,
    required this.contact,
    required this.summary,
    required this.skills,
    required this.jobs,
    required this.projects,
    required this.education,
    required this.achievements,
  });

  final String name;
  final String headline;
  final List<String> contact;
  final String summary;
  final List<ResumeSkill> skills;
  final List<ResumeJob> jobs;
  final List<ResumeProject> projects;
  final List<String> education;
  final List<String> achievements;
}

const _education = [
  'Master of Computer Applications (MCA)  |  Panjab University  |  2022 - 2024',
  'Bachelor of Computer Applications (BCA)  |  Rayat Bahra University  |  2019 - 2022',
];

/// Builds the content of the resume from [PortfolioContent].
///
/// Nothing is cached: every call reflects the current site content, which is
/// what makes the download button produce an up-to-date resume each time.
ResumeData buildResumeData({bool compact = false}) {
  final profile = PortfolioContent.profile;

  String shortLink(String url) {
    var short = url.replaceFirst(RegExp(r'^https?://'), '');
    if (short.startsWith('www.')) short = short.substring(4);
    return short.endsWith('/') ? short.substring(0, short.length - 1) : short;
  }

  final jobs = <ResumeJob>[
    for (final entry in PortfolioContent.experience)
      ResumeJob(
        role: entry.role,
        company: entry.company,
        period: entry.period,
        bullets: entry.points
            .take(entry.role.toLowerCase().contains('intern') ? (compact ? 1 : 3) : 6)
            .toList(),
      ),
  ];

  // Role-relevant order, but the text itself still comes from the projects
  // listed on the site.
  const projectOrder = ['Fridge Roulette', 'PathKosh', 'LIMS'];
  final projects = <ResumeProject>[];
  for (final title in projectOrder) {
    for (final project in PortfolioContent.projects) {
      if (project.title != title) continue;
      projects.add(
        ResumeProject(
          title: project.title,
          subtitle: [project.tagline, ...project.tags].join('  |  '),
          bullets: project.highlights.take(compact ? 1 : 2).toList(),
        ),
      );
    }
  }
  projects.add(
    ResumeProject(
      title: 'Portfolio Website',
      subtitle: 'Flutter Web  |  GitHub Pages',
      bullets: [
        'Designed and deployed a responsive personal portfolio with custom theming, animation and project case studies.',
      ],
    ),
  );

  final skills = <ResumeSkill>[
    for (final group in PortfolioContent.skillGroups)
      ResumeSkill(group.title, group.items.join(', ')),
    const ResumeSkill(
      'Tools & Delivery',
      'Git, GitHub, CI/CD, REST APIs, WebSockets, Stripe, Google Play Console',
    ),
  ];

  final achievements = <String>[
    'Shipped PathKosh and LIMS to Google Play and built Fridge Roulette, a 100% on-device AI cooking game.',
    'Won 1st position at the Haryana State Chess Championship with a gold medal, and 1st position in Chess at Khelotsav, Panjab University.',
    'Received the Excellence in Sports award for Outstanding Achievement in Chess, Bhavan Vidyalaya, Panchkula.',
  ];

  return ResumeData(
    name: profile.name,
    headline: 'Software Engineer  |  AI Developer',
    contact: [
      '${profile.location}  |  ${profile.email}',
      '${shortLink(profile.linkedin)}  |  ${shortLink(profile.github)}  |  ${shortLink(profile.portfolio)}',
    ],
    summary:
        'Software Engineer and AI Developer with 3+ years of experience building and shipping '
        'production apps for Android, iOS and Windows. Specializes in offline-first architecture '
        'and on-device AI, with hands-on experience integrating OpenAI and OpenRouter LLMs, RAG '
        'pipelines, YOLO/ML Kit computer vision and MediaPipe/LiteRT inference into real products. '
        'Shipped PathKosh and LIMS to Google Play and built Fridge Roulette, a fully on-device AI '
        'game. Strong in Dart, clean architecture, REST APIs, SQLite, performance optimization and CI/CD.',
    skills: skills,
    jobs: jobs,
    projects: projects,
    education: _education,
    achievements: compact ? achievements.take(1).toList() : achievements,
  );
}

const _body = pw.TextStyle(fontSize: 8.8, height: 1.28);
const _bulletStyle = pw.TextStyle(fontSize: 8.8, height: 1.28);
const _meta = pw.TextStyle(fontSize: 8.2, color: PdfColors.grey700);

/// The standard PDF fonts are the most reliably parsed by ATS software, but
/// they only cover Latin-1. Fold the typographic characters used on the site
/// into plain ASCII equivalents.
String _ascii(String value) {
  return value
      .replaceAll('\u2013', '-')
      .replaceAll('\u2014', '-')
      .replaceAll('\u2022', '-')
      .replaceAll('\u00b7', '|')
      .replaceAll('\u2018', "'")
      .replaceAll('\u2019', "'")
      .replaceAll('\u201c', '"')
      .replaceAll('\u201d', '"')
      .replaceAll('\u00a0', ' ');
}

pw.TextStyle _boldStyle(double size) =>
    pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold);

pw.Widget _sectionTitle(String title) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(top: 9, bottom: 4),
    padding: const pw.EdgeInsets.only(bottom: 1.5),
    decoration: const pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(width: 0.7, color: PdfColors.grey600),
      ),
    ),
    child: pw.Text(
      title.toUpperCase(),
      style: pw.TextStyle(
        fontSize: 9.6,
        fontWeight: pw.FontWeight.bold,
        letterSpacing: 0.7,
      ),
    ),
  );
}

pw.Widget _bullet(String text) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 1.4),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 9,
          child: pw.Text('-', style: _bulletStyle),
        ),
        pw.Expanded(child: pw.Text(_ascii(text), style: _bulletStyle)),
      ],
    ),
  );
}

pw.Widget _richLine(List<(String, pw.TextStyle)> parts) {
  return pw.RichText(
    text: pw.TextSpan(
      children: [
        for (final (text, style) in parts)
          pw.TextSpan(text: _ascii(text), style: style),
      ],
    ),
  );
}

/// Counts page objects in a generated PDF. Used by the tests to enforce the
/// two-page limit without pulling in a PDF parser.
int resumePageCount(Uint8List bytes) {
  final text = latin1.decode(bytes, allowInvalid: true);
  return RegExp(r'/Type\s*/Page(?!s)').allMatches(text).length;
}

Future<Uint8List> _render({required bool compact}) async {
  final data = buildResumeData(compact: compact);
  final document = pw.Document(
    title: '${data.name} - Resume',
    author: data.name,
    subject: 'Software Engineer and AI Developer resume',
    keywords:
        'Flutter, Dart, Android, iOS, Windows, AI, LLM, RAG, on-device AI, '
        'MediaPipe, LiteRT, YOLO, ML Kit, SQLite, REST APIs',
    creator: 'sarthakgupta2912.github.io',
  );

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(38, 30, 38, 30),
      maxPages: 2,
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
        boldItalic: pw.Font.helveticaBoldOblique(),
      ),
      build: (context) => [
        pw.Text(
          _ascii(data.name.toUpperCase()),
          style: pw.TextStyle(
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        pw.SizedBox(height: 1),
        pw.Text(
          _ascii(data.headline),
          style: pw.TextStyle(fontSize: 10.4, color: PdfColors.grey800),
        ),
        pw.SizedBox(height: 3),
        for (final line in data.contact)
          pw.Text(_ascii(line), style: _meta),
        _sectionTitle('Professional Summary'),
        pw.Text(_ascii(data.summary), style: _body),
        _sectionTitle('Core Skills'),
        for (final skill in data.skills)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 1.6),
            child: _richLine([
              ('${skill.label}: ', _boldStyle(8.8)),
              (skill.items, _body),
            ]),
          ),
        _sectionTitle('Work Experience'),
        for (final job in data.jobs) ...[
          _richLine([
            (job.role, _boldStyle(9.1)),
            ('  |  ${job.company}  |  ${job.period}', _meta),
          ]),
          pw.SizedBox(height: 1.5),
          for (final bullet in job.bullets) _bullet(bullet),
          pw.SizedBox(height: 4),
        ],
        _sectionTitle('Projects'),
        for (final project in data.projects) ...[
          _richLine([
            (project.title, _boldStyle(9)),
            ('  |  ${project.subtitle}', _meta),
          ]),
          pw.SizedBox(height: 1.5),
          for (final bullet in project.bullets) _bullet(bullet),
          pw.SizedBox(height: 4),
        ],
        _sectionTitle('Education'),
        for (final line in data.education)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 1.5),
            child: pw.Text(_ascii(line), style: _body),
          ),
        _sectionTitle('Achievements'),
        for (final line in data.achievements) _bullet(line),
      ],
    ),
  );

  return document.save();
}

/// Builds the ATS-friendly, at-most-two-page resume PDF.
///
/// The full version is tried first; if the live content ever grows past two
/// pages, a compact version (fewer bullets) is generated instead.
Future<Uint8List> buildResumePdf() async {
  final full = await _render(compact: false);
  if (resumePageCount(full) <= 2) return full;
  return _render(compact: true);
}
