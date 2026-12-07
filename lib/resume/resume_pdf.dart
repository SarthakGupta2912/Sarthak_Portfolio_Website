import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../content/content.dart';

/// A masked link: the PDF shows [label] but the annotation points at [url].
class ResumeLink {
  const ResumeLink(this.label, this.url);

  final String label;
  final String url;
}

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
    this.links = const [],
  });

  final String title;
  final String subtitle;
  final List<String> bullets;
  final List<ResumeLink> links;
}

/// One "label: items" line under Core Skills.
class ResumeSkill {
  const ResumeSkill(this.label, this.items);

  final String label;
  final String items;
}

/// Everything the PDF renders, derived from the live portfolio content.
class ResumeData {
  const ResumeData({
    required this.name,
    required this.headline,
    required this.email,
    required this.location,
    required this.links,
    required this.summary,
    required this.skills,
    required this.jobs,
    required this.projects,
    required this.education,
    required this.achievements,
  });

  final String name;
  final String headline;
  final String email;
  final String location;
  final List<ResumeLink> links;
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

const _achievements = [
  'Shipped production applications to Google Play Store, including the live AI app PathKosh and the LIMS billing app.',
  'Built four portfolio projects spanning on-device AI, LLM applications, offline-first billing and Flutter Web.',
  'Won 1st position in Chess (Boys) at Khelotsav, the 10th Annual Sports Meet of Panjab University Swami Sarvanand Giri Regional Centre, Hoshiarpur.',
  'Secured 2nd position at the Chess Competition, IFB Point, Panchkula.',
  'Won 1st position at the Haryana State Chess Championship and received a gold medal.',
  'Received the Excellence in Sports award for Outstanding Achievement in Chess, Bhavan Vidyalaya, Panchkula.',
];

const _skills = [
  ResumeSkill(
    'Mobile Development',
    'Flutter, Dart, Android, iOS, Windows Desktop, Cross-Platform Development, '
        'Material 3, Responsive UI, State Management, Clean Architecture, '
        'Offline-First Design',
  ),
  ResumeSkill(
    'AI/ML',
    'Large Language Models (LLMs), OpenAI, OpenRouter, Generative AI, NLP, RAG '
        '(Retrieval-Augmented Generation), Model Context Protocol (MCP), Prompt '
        'Engineering, On-Device AI (MediaPipe, LiteRT), Computer Vision, YOLO, '
        'ML Kit, OCR, Fine-Tuning Data Prep',
  ),
  ResumeSkill(
    'Backend & Data',
    'RESTful APIs, WebSockets, Firebase, SQLite, MySQL, JDBC, Stripe, JSON, '
        'Wi-Fi Direct, Local Network Sync',
  ),
  ResumeSkill('Languages', 'Dart, Java, C#, C/C++, SQL'),
  ResumeSkill(
    'Tools & Delivery',
    'Git, GitHub, CI/CD, Unity, Google Play Console, App Store Connect',
  ),
];

/// Resume-level detail for each company on the site. The company, role and
/// period still come from [PortfolioContent.experience], so a new job appears
/// automatically (with its site bullets); these richer bullets are used for
/// the jobs that have them.
const _jobDetail = <String, List<String>>{
  'BigVision Software Services': [
    'Led Flutter front-end development for production mobile apps, partnering with Node.js and PHP teams to accelerate feature delivery by 25%.',
    'Integrated OpenAI ChatGPT APIs and built RAG pipelines over domain-specific content, powering conversational AI/NLP features and increasing user engagement by 15%.',
    'Architected REST APIs and WebSockets, optimizing data serialization, endpoints and caching to cut latency by 30% and increase throughput.',
    'Owned end-to-end app architecture (state management, module structure, data flow, API contracts) and introduced clean architecture and a modular widget library, reducing code duplication by 40%.',
    'Improved performance through lazy loading, intelligent caching and profiling (~30% faster load times, 25% lower memory usage); added offline support, retry logic and fallback screens, cutting crash incidents by 90%.',
    'Implemented Stripe SDK payments, reducing transaction failures by 20%, and published Android and iOS releases to Google Play Store.',
  ],
  'Immersivevision Technology': [
    'Built immersive VR and game environments in Unity and C#, implementing gameplay mechanics, Cinemachine camera control and event-driven systems.',
    'Optimized runtime performance with object pooling and AnimationEvent callbacks, reducing allocations and GC overhead for smooth cross-platform play.',
  ],
  'K12 Techno Services': [
    'Developed educational game logic and gameplay features in Unity/C# with designers, focusing on engaging user experience and performance.',
  ],
};

/// Resume-level detail for the shipped builds, keyed by project title.
const _projectDetail = <String, List<String>>{
  'Fridge Roulette': [
    'Built a 100% on-device AI pipeline: two YOLO detectors and ML Kit OCR identify ingredients from one fridge photo, then a Qwen2.5 0.5B LLM streams kid-safe recipes token by token via MediaPipe.',
    'Combined COCO and FoodSeg103 detectors with a 96-food catalog; photos never leave the phone, with no account, ads or analytics.',
    'Engineered a multi-pass scan (full photo, nine overlapping close-ups and a package-label pass) with bounding boxes and per-food confidence thresholds.',
    'Built as a fully offline Android app with zero network dependency during normal use.',
    'Added a one-time 521 MB model download with foreground progress, CPU-first Qwen inference, stop/release controls and a Quick Chef fallback.',
  ],
  'PathKosh': [
    "Published Android app that turns a learner's goal, level and timeline into a prerequisite-ordered skill tree with difficulty, time estimates and XP.",
    'Designed a model-agnostic LLM layer through OpenRouter with bring-your-own-key access, model switching and failover; supports English and Hindi.',
    'Built the Forge AI chat experience for doubts, next-step guidance and goal-specific coaching inside each roadmap.',
    'Implemented local persistence for active roadmaps, XP and progress so learners can continue later.',
    'Live on Google Play with a published privacy policy and a no-data-collection declaration.',
  ],
  'LIMS': [
    'Built a local-first billing and order desk with SQLite as the source of truth, plus PDF invoice generation, templates, role-based profiles and delta sync between devices.',
    'Enabled QR-paired hotspot ordering so customers can browse the menu, place orders and track pickup over the local network without a cloud backend.',
    'Runs on Android and Windows from a shared Flutter codebase.',
    'Built a responsive shopkeeper dashboard with revenue, pending amounts, invoice/product counts, recent activity and order-status filters.',
    'Implemented Wi-Fi Direct/local-network discovery with reconnect handling and foreground connection support, plus Shopkeeper/Customer profiles on one device.',
  ],
};

const _monthNames = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

DateTime? _parseMonth(String value) {
  final match = RegExp(r'([A-Za-z]{3,})\.?\s+(\d{4})').firstMatch(value.trim());
  if (match == null) return null;
  final month = _monthNames[match.group(1)!.substring(0, 3).toLowerCase()];
  if (month == null) return null;
  return DateTime(int.parse(match.group(2)!), month);
}

int _monthsInPeriod(String period, DateTime now) {
  final parts = period.split(RegExp(r'\s*[\u2013\u2014-]\s*'));
  if (parts.length != 2) return 0;
  final start = _parseMonth(parts[0]);
  final end = parts[1].trim().toLowerCase() == 'present'
      ? DateTime(now.year, now.month)
      : _parseMonth(parts[1]);
  if (start == null || end == null) return 0;
  final months = (end.year - start.year) * 12 + end.month - start.month;
  return months > 0 ? months : 0;
}

/// Total months across every entry in [PortfolioContent.experience], counted
/// from the periods on the site so the summary's experience claim ages with
/// the visitor's calendar instead of being hardcoded.
int resumeExperienceMonths(DateTime now) {
  var months = 0;
  for (final entry in PortfolioContent.experience) {
    months += _monthsInPeriod(entry.period, now);
  }
  return months;
}

/// "3+ years" (or "N+ months" for the first year).
String resumeExperienceLabel(DateTime now) {
  final months = resumeExperienceMonths(now);
  if (months < 12) return '$months+ months';
  return '${months ~/ 12}+ years';
}

/// Builds the content of the resume from [PortfolioContent].
ResumeData buildResumeData({DateTime? now, bool compact = false}) {
  final profile = PortfolioContent.profile;
  final date = now ?? DateTime.now();
  final experience = resumeExperienceLabel(date);

  final jobs = <ResumeJob>[
    for (final entry in PortfolioContent.experience)
      ResumeJob(
        role: entry.role,
        company: entry.company,
        period: entry.period,
        bullets: (_jobDetail[entry.company] ?? entry.points)
            .take(compact ? 3 : 6)
            .toList(),
      ),
  ];

  const projectOrder = ['Fridge Roulette', 'PathKosh', 'LIMS'];
  final projects = <ResumeProject>[];
  for (final title in projectOrder) {
    for (final project in PortfolioContent.projects) {
      if (project.title != title) continue;
      final links = <ResumeLink>[
        for (final link in project.links)
          ResumeLink(
            link.url.contains('play.google.com')
                ? 'Google Play'
                : link.url.contains('github.com')
                ? 'GitHub'
                : link.label,
            link.url,
          ),
      ];
      projects.add(
        ResumeProject(
          title: project.title,
          subtitle: '${project.tagline}  |  ${project.tags.join(', ')}',
          bullets: (_projectDetail[project.title] ?? project.highlights)
              .take(compact ? 2 : 5)
              .toList(),
          links: links,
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
      links: [ResumeLink('Portfolio', profile.portfolio)],
    ),
  );

  return ResumeData(
    name: profile.name,
    headline: 'Software Engineer  |  AI Developer',
    email: profile.email,
    location: profile.location,
    links: [
      ResumeLink('LinkedIn', profile.linkedin),
      ResumeLink('GitHub', profile.github),
      ResumeLink('Portfolio', profile.portfolio),
    ],
    summary:
        'Software Engineer and AI developer with $experience of experience building and '
        'shipping production applications for Android, iOS and Windows. Specializes in '
        'offline-first architecture and on-device AI, with hands-on experience integrating '
        'OpenAI and OpenRouter large language models (LLMs), RAG pipelines, YOLO/ML Kit '
        'vision and MediaPipe/LiteRT inference into real products. Published apps to Google '
        'Play Store and built PathKosh (live AI learning-roadmap app) and Fridge Roulette '
        '(fully on-device AI game). Strong in Dart, clean architecture, REST APIs, SQLite, '
        'performance optimization and CI/CD.',
    skills: _skills,
    jobs: jobs,
    projects: projects,
    education: _education,
    achievements: compact ? _achievements.take(3).toList() : _achievements,
  );
}

const _body = pw.TextStyle(fontSize: 8.8, height: 1.28);
const _bulletStyle = pw.TextStyle(fontSize: 8.8, height: 1.28);
const _meta = pw.TextStyle(fontSize: 8.2, color: PdfColors.grey700);
const _linkColor = PdfColor.fromInt(0xFF1F4E79);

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
        pw.SizedBox(width: 9, child: pw.Text('-', style: _bulletStyle)),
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

pw.Widget _link(String label, String url) {
  return pw.UrlLink(
    destination: url,
    child: pw.Text(
      label,
      style: _meta.copyWith(
        color: _linkColor,
        decoration: pw.TextDecoration.underline,
        decorationColor: _linkColor,
      ),
    ),
  );
}

/// Counts page objects in a generated PDF. Used by the tests to enforce the
/// two-page limit without pulling in a PDF parser.
int resumePageCount(Uint8List bytes) {
  final text = latin1.decode(bytes, allowInvalid: true);
  return RegExp(r'/Type\s*/Page(?!s)').allMatches(text).length;
}

Future<Uint8List> _render({required bool compact, DateTime? now}) async {
  final data = buildResumeData(compact: compact, now: now);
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
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
        boldItalic: pw.Font.helveticaBoldOblique(),
      ),
      build: (context) => [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              _ascii(data.name.toUpperCase()),
              style: pw.TextStyle(
                fontSize: 21,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            pw.SizedBox(height: 1),
            pw.Text(
              _ascii(data.headline),
              style: pw.TextStyle(fontSize: 10.4, color: PdfColors.grey800),
            ),
            pw.SizedBox(height: 3),
            pw.Wrap(
              alignment: pw.WrapAlignment.center,
              crossAxisAlignment: pw.WrapCrossAlignment.center,
              spacing: 3,
              children: [
                _link(data.email, 'mailto:${data.email}'),
                pw.Text('  |  ${_ascii(data.location)}', style: _meta),
              ],
            ),
            pw.SizedBox(height: 2),
            pw.Wrap(
              alignment: pw.WrapAlignment.center,
              crossAxisAlignment: pw.WrapCrossAlignment.center,
              spacing: 6,
              children: [
                for (var i = 0; i < data.links.length; i++) ...[
                  if (i > 0) pw.Text('|', style: _meta),
                  _link(data.links[i].label, data.links[i].url),
                ],
              ],
            ),
          ],
        ),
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
        _sectionTitle('Selected Projects'),
        for (final project in data.projects) ...[
          _richLine([
            (project.title, _boldStyle(9)),
            ('  -  ${project.subtitle}', _meta),
          ]),
          if (project.links.isNotEmpty) ...[
            pw.SizedBox(height: 1),
            pw.Wrap(
              spacing: 8,
              crossAxisAlignment: pw.WrapCrossAlignment.center,
              children: [
                for (final link in project.links) _link(link.label, link.url),
              ],
            ),
          ],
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
Future<Uint8List> buildResumePdf({DateTime? now}) async {
  final full = await _render(compact: false, now: now);
  if (resumePageCount(full) <= 2) return full;
  return _render(compact: true, now: now);
}
