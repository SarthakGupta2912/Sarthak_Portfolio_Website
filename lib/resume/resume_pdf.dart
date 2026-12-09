import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../content/content.dart';

/// A masked link: [label] is drawn, [url] is the annotation target.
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

/// Everything the PDF renders.
class ResumeData {
  const ResumeData({
    required this.name,
    required this.headline,
    required this.email,
    required this.phone,
    required this.location,
    required this.links,
    required this.summaryLead,
    required this.summaryRest,
    required this.jobs,
    required this.experienceMonths,
  });

  final String name;
  final String headline;
  final String email;
  final String phone;
  final String location;
  final List<ResumeLink> links;

  /// First summary line (holds the dynamic years), then the remainder.
  final String summaryLead;
  final String summaryRest;
  final List<ResumeJob> jobs;
  final int experienceMonths;
}

/// The QR in the source PDF points here.
const _qrPayload =
    'https://drive.google.com/file/d/1oTVVP0BWlnSpawTK0GNRwbL3xR1U5-ns/view?usp=drive_link';

const _phone = '+91 7717537993';

const _skills = [
  (
    'Mobile Development',
    'Flutter, Dart, Android, iOS, Windows Desktop, Cross-Platform Development, '
        'Material 3, Responsive UI, State Management, Clean Architecture, '
        'Offline-First Design',
  ),
  (
    'AI/ML',
    'Large Language Models (LLMs), OpenAI, OpenRouter, Generative AI, NLP, RAG '
        '(Retrieval-Augmented Generation), Model Context Protocol (MCP), Prompt '
        'Engineering, On-Device AI (MediaPipe, LiteRT), Computer Vision, YOLO, '
        'ML Kit, OCR, Fine-Tuning Data Prep',
  ),
  (
    'Backend & Data',
    'RESTful APIs, WebSockets, Firebase, SQLite, MySQL, JDBC, Stripe, JSON, '
        'Wi-Fi Direct, Local Network Sync',
  ),
  ('Languages', 'Dart, Java, C#, C/C++, SQL'),
  (
    'Tools & Delivery',
    'Git, GitHub, CI/CD, Unity, Google Play Console, App Store Connect',
  ),
];

/// Long-form bullets from the reference resume, keyed by the company names in
/// [PortfolioContent]. A company without an entry falls back to the site.
const _companyDisplay = <String, String>{
  'BigVision Software Services': 'BigVision Software Services Pvt Ltd',
  'Immersivevision Technology': 'Immersive Vision Pvt Ltd',
};

const _jobDetail = <String, List<String>>{
  'BigVision Software Services': [
    'Led Flutter front-end development for production mobile apps, partnering with Node.js and PHP teams to accelerate feature delivery by 25%.',
    'Integrated OpenAI ChatGPT APIs and built RAG pipelines over domain-specific content, powering conversational AI/NLP features and increasing user engagement by 15%.',
    'Architected REST APIs and WebSockets, optimizing data serialization, endpoints and caching to cut latency by 30% and increase throughput.',
    'Owned end-to-end app architecture (state management, module structure, data flow, API contracts) and introduced clean architecture and a modular widget library, reducing code duplication by 40%.',
    'Improved performance through lazy loading, intelligent caching and profiling (~30% faster load times, 25% lower memory usage); added offline support, retry logic and fallback screens, cutting crash incidents by 90%.',
    'Implemented Stripe SDK payments, reducing transaction failures by 20%, and published Android and iOS releases to Google Play Store and the Apple App Store.',
  ],
  'Immersivevision Technology': [
    'Built immersive VR and game environments in Unity and C#, implementing gameplay mechanics, Cinemachine camera control and event-driven systems.',
    'Optimized runtime performance with object pooling and AnimationEvent callbacks, reducing allocations and GC overhead for smooth cross-platform play.',
  ],
  'K12 Techno Services': [
    'Developed educational game logic and gameplay features in Unity/C# with designers, focusing on engaging user experience and performance.',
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
/// the calendar instead of being hardcoded.
int resumeExperienceMonths(DateTime now) {
  var months = 0;
  for (final entry in PortfolioContent.experience) {
    months += _monthsInPeriod(entry.period, now);
  }
  return months;
}

/// "3+ years" (or "N+ months" during the first year).
String resumeExperienceLabel(DateTime now) {
  final months = resumeExperienceMonths(now);
  if (months < 12) return '$months+ months';
  return '${months ~/ 12}+ years';
}

/// Builds the content of the resume from [PortfolioContent].
ResumeData buildResumeData({DateTime? now}) {
  final profile = PortfolioContent.profile;
  final date = now ?? DateTime.now();
  final months = resumeExperienceMonths(date);
  final experience = resumeExperienceLabel(date);

  return ResumeData(
    name: profile.name,
    headline: 'Software Developer  |  AI Application Developer',
    email: profile.email,
    phone: _phone,
    location: profile.location,
    links: [
      ResumeLink('LinkedIn', profile.linkedin),
      ResumeLink('GitHub', profile.github),
      ResumeLink('Portfolio', profile.portfolio),
    ],
    // The source PDF breaks the first line after "production"; keeping the
    // break fixed reproduces its wrap exactly while the years stay dynamic.
    summaryLead:
        'Flutter and mobile app developer with $experience of experience building and '
        'shipping production',
    summaryRest:
        'applications for Android, iOS and Windows. Specializes in offline-first '
        'architecture and on-device AI, with hands-on experience integrating OpenAI and '
        'OpenRouter large language models (LLMs), RAG pipelines, YOLO/ML Kit vision and '
        'MediaPipe/LiteRT inference into real products. Published apps to Google Play '
        'Store and the Apple App Store, and built PathKosh (live AI learning-roadmap '
        'app) and Fridge Roulette (fully on-device AI game). Strong in Dart, clean '
        'architecture, REST APIs, Firebase, SQLite, performance optimization and CI/CD.',
    jobs: [
      for (final entry in PortfolioContent.experience)
        ResumeJob(
          role: entry.role,
          company: _companyDisplay[entry.company] ?? entry.company,
          period: entry.period.replaceAll('\u2013', '-'),
          bullets: _jobDetail[entry.company] ?? entry.points,
        ),
    ],
    experienceMonths: months,
  );
}

// ---------------------------------------------------------------------------
// Exact values measured from the source PDF with PyMuPDF.
// ---------------------------------------------------------------------------

const _ink = PdfColor.fromInt(0xFF111827);
const _blue = PdfColor.fromInt(0xFF1D4ED8);
const _grey = PdfColor.fromInt(0xFF4B5563);
const _navy = PdfColor.fromInt(0xFF0F3D5E);
const _rule = PdfColor.fromInt(0xFFCBD5E1);

const _pageWidth = 595.2755737304688;
const _sideMargin = 39.6;
const _contentWidth = _pageWidth - _sideMargin * 2;

class _Styles {
  _Styles(this.regular, this.bold);

  final pw.Font regular;
  final pw.Font bold;

  /// `lineSpacing` in package:pdf is extra leading added to the font's
  /// natural line height (ascent + descent = 1.1172 em for Liberation Sans).
  static double _lead(double size, double leading) =>
      leading - size * 1.1171875;

  pw.TextStyle _t(
    double size, {
    bool isBold = false,
    PdfColor color = _ink,
    double? leading,
  }) {
    return pw.TextStyle(
      font: isBold ? bold : regular,
      fontSize: size,
      color: color,
      lineSpacing: leading == null ? null : _lead(size, leading),
    );
  }

  late final name = _t(24, isBold: true);
  late final subtitle = _t(10.2, isBold: true, color: _blue);
  late final contact = _t(8.7);
  late final contactLink = _t(8.7, color: _blue);
  late final contactMuted = _t(8.7, color: _grey);
  late final heading = _t(10.6, isBold: true, color: _navy);
  late final summary = _t(10.2, leading: 14.2);
  late final skillLabel = _t(9.7, isBold: true, leading: 13.4);
  late final skill = _t(9.7, leading: 13.4);
  late final jobRole = _t(10.1, isBold: true);
  late final jobMeta = _t(10.1);
  late final jobPeriod = _t(10.1, color: _grey);
  late final jobBullet = _t(9.9, leading: 13.4);
  late final projectTitle = _t(10.1, isBold: true, color: _blue);
  late final projectMeta = _t(10.1, color: _grey);
  late final projectBullet = _t(9.8, leading: 13.1);
  late final education = _t(9.9, leading: 14.8);
  late final educationBold = _t(9.9, isBold: true, leading: 14.8);
  late final educationYear = _t(9.9, color: _grey, leading: 14.8);
  late final achievement = _t(9.9, leading: 13.4);
  late final projectTitleSmall = _t(9.8, isBold: true, color: _blue);
}

/// One run of text: optional link annotation, style and text.
class _Run {
  const _Run(this.text, this.style, {this.url});

  final String text;
  final pw.TextStyle style;
  final String? url;
}

pw.Widget _rich(List<_Run> runs) {
  return pw.RichText(
    text: pw.TextSpan(
      children: [
        for (final run in runs)
          pw.TextSpan(
            text: run.text,
            style: run.style,
            annotation: run.url == null ? null : pw.AnnotationUrl(run.url!),
          ),
      ],
    ),
  );
}

pw.Widget _sectionHeading(_Styles s, String title) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title.toUpperCase(), style: s.heading),
      pw.SizedBox(height: 0),
      pw.Container(height: 0.7, width: _contentWidth, color: _rule),
    ],
  );
}

pw.Widget _h(double height) => pw.SizedBox(height: height);

pw.Widget _bullet(
  _Styles s,
  String text,
  pw.TextStyle style, {
  double indent = 8.8,
  double gap = 3.84,
  double width = 482.3,
}) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(bottom: gap),
    child: pw.SizedBox(
      width: width,
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: indent, child: pw.Text('-  ', style: style)),
          pw.Expanded(child: pw.Text(text, style: style)),
        ],
      ),
    ),
  );
}

/// Counts page objects in a generated PDF.
int resumePageCount(Uint8List bytes) {
  final text = latin1.decode(bytes, allowInvalid: true);
  return RegExp(r'/Type\s*/Page(?!s)').allMatches(text).length;
}

Future<pw.Font> _loadFont(String asset) async {
  final data = await rootBundle.load(asset);
  return pw.Font.ttf(data);
}

pw.Widget _header(_Styles s, ResumeData data) {
  return pw.SizedBox(
    width: _contentWidth,
    height: 60,
    child: pw.Stack(
      children: [
        pw.Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: pw.Center(child: pw.Text(data.name, style: s.name)),
        ),
        pw.Positioned(
          top: 22.44,
          left: 0,
          right: 0,
          child: pw.Center(child: pw.Text(data.headline, style: s.subtitle)),
        ),
        pw.Positioned(
          top: 37.35,
          left: 0,
          right: 0,
          child: pw.Center(
            child: _rich([
              _Run(data.email, s.contactLink, url: 'mailto:${data.email}'),
              _Run('  |  ', s.contactMuted),
              _Run(
                data.phone,
                s.contactLink,
                url: 'tel:${data.phone.replaceAll(' ', '')}',
              ),
              _Run('  |  ${data.location}', s.contactMuted),
            ]),
          ),
        ),
        pw.Positioned(
          top: 50.1,
          left: 0,
          right: 0,
          child: pw.Center(
            child: _rich([
              for (var i = 0; i < data.links.length; i++) ...[
                if (i > 0) _Run('  |  ', s.contactMuted),
                _Run(data.links[i].label, s.contactLink, url: data.links[i].url),
              ],
            ]),
          ),
        ),
      ],
    ),
  );
}

pw.Widget _qr() {
  return pw.UrlLink(
    destination: _qrPayload,
    child: pw.BarcodeWidget(
      barcode: pw.Barcode.qrCode(
        typeNumber: 6,
        errorCorrectLevel: pw.BarcodeQRCorrectionLevel.medium,
      ),
      data: _qrPayload,
      width: 56,
      height: 56,
      margin: pw.EdgeInsets.zero,
      color: PdfColors.black,
      backgroundColor: PdfColors.white,
    ),
  );
}

Future<Uint8List> _render({DateTime? now}) async {
  final data = buildResumeData(now: now);
  final s = _Styles(
    await _loadFont('assets/fonts/LiberationSans-Regular.ttf'),
    await _loadFont('assets/fonts/LiberationSans-Bold.ttf'),
  );
  final document = pw.Document(
    title: '${data.name} - Resume',
    author: data.name,
    subject: 'Software Developer and AI Application Developer resume',
    keywords:
        'Flutter, Dart, Android, iOS, Windows, AI, LLM, RAG, on-device AI, '
        'MediaPipe, LiteRT, YOLO, ML Kit, SQLite, REST APIs',
    creator: 'sarthakgupta2912.github.io',
  );

  final projects = PortfolioContent.projects;
  final planLinks = <String, ResumeLink>{
    'Fridge Roulette': ResumeLink(
      'Fridge Roulette',
      projects
          .firstWhere((p) => p.title == 'Fridge Roulette')
          .links
          .first
          .url,
    ),
    'PathKosh': ResumeLink(
      'PathKosh',
      projects
          .firstWhere((p) => p.title == 'PathKosh')
          .links
          .firstWhere((l) => l.url.contains('play.google.com'))
          .url,
    ),
    'LIMS': ResumeLink(
      'LIMS',
      projects
          .firstWhere((p) => p.title == 'LIMS')
          .links
          .firstWhere((l) => l.url.contains('play.google.com'))
          .url,
    ),
  };
  final limsGithub = projects
      .firstWhere((p) => p.title == 'LIMS')
      .links
      .firstWhere((l) => l.url.contains('github.com'))
      .url;

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(_sideMargin, 24, _sideMargin, 24),
      build: (context) => pw.Stack(
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _h(11.62),
              _header(s, data),
              _h(15),
              _sectionHeading(s, 'Professional Summary'),
              _h(6.57),
              pw.SizedBox(
                width: 489,
                child: pw.Text(
                  '${data.summaryLead}\n${data.summaryRest}',
                  style: s.summary,
                ),
              ),
              _h(12.89),
              _sectionHeading(s, 'Core Skills'),
              _h(6.45),
              for (final skill in _skills)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3.56),
                  child: pw.SizedBox(
                    width: 500.4,
                    child: _rich([
                      _Run('${skill.$1}: ', s.skillLabel),
                      _Run(skill.$2, s.skill),
                    ]),
                  ),
                ),
              _h(9.22),
              _sectionHeading(s, 'Work Experience'),
              _h(7.54),
              for (final job in data.jobs) ...[
                _rich([
                  _Run(job.role, s.jobRole),
                  _Run('  |  ${job.company}  |  ', s.jobMeta),
                  _Run(job.period, s.jobPeriod),
                ]),
                _h(3.2),
                for (final bullet in job.bullets) _bullet(s, bullet, s.jobBullet),
                _h(4.65),
              ],
            ],
          ),
          pw.Positioned(top: 0, right: 0, child: _qr()),
        ],
      ),
    ),
  );

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(_sideMargin, 24, _sideMargin, 24),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _h(8.62),
          _sectionHeading(s, 'Selected Projects'),
          _h(7.54),
          _project(
            s,
            'Fridge Roulette',
            'On-Device AI Cooking Game',
            'Flutter, MediaPipe, LiteRT, YOLO, ML Kit OCR | Android',
            planLinks['Fridge Roulette'],
            [
              'Built a 100% on-device AI pipeline: two YOLO detectors and ML Kit OCR identify ingredients from one fridge photo, then a Qwen2.5 0.5B LLM streams kid-safe recipes token by token via MediaPipe.',
              'Combined COCO and FoodSeg103 detectors with a 96-food catalog; photos never leave the phone, with no account, ads or analytics.',
              'Engineered a multi-pass scan (full photo, nine overlapping close-ups and a package-label pass) with bounding boxes and per-food confidence thresholds.',
              'Built as a fully offline Android app with zero network dependency during normal use.',
              'Added a one-time 521 MB model download with foreground progress, CPU-first Qwen inference, stop/release controls and a Quick Chef fallback.',
            ],
          ),
          _project(
            s,
            'PathKosh',
            'AI Skill-Tree & Learning Roadmap App',
            'Flutter, OpenRouter LLM APIs, Google Play | Live',
            planLinks['PathKosh'],
            [
              "Published Android app that turns a learner's goal, level and timeline into a prerequisite-ordered skill tree with difficulty, time estimates and XP.",
              'Designed a model-agnostic LLM layer through OpenRouter with bring-your-own-key access, model switching and failover; supports English and Hindi.',
              'Built the Forge AI chat experience for doubts, next-step guidance and goal-specific coaching inside each roadmap.',
              'Implemented local persistence for active roadmaps, XP and progress so learners can continue later.',
              'Live on Google Play with a published privacy policy and a no-data-collection declaration.',
            ],
          ),
          _project(
            s,
            'LIMS',
            'Offline-First Billing & Ordering Platform',
            'Flutter, SQLite, Wi-Fi Direct | Android, Windows',
            planLinks['LIMS'],
            [
              'Built a local-first billing and order desk with SQLite as the source of truth, plus PDF invoice generation, templates, role-based profiles and delta sync between devices.',
              'Enabled QR-paired hotspot ordering so customers can browse the menu, place orders and track pickup over the local network without a cloud backend.',
              'Runs on Android and Windows from a shared Flutter codebase.',
              'Built a responsive shopkeeper dashboard with revenue, pending amounts, invoice/product counts, recent activity and order-status filters.',
              'Implemented Wi-Fi Direct/local-network discovery with reconnect handling and foreground connection support, plus Shopkeeper/Customer profiles on one device.',
            ],
            trailing: ResumeLink('GitHub', limsGithub),
          ),
          _project(
            s,
            'Portfolio Website',
            'Flutter Web',
            'Flutter Web, GitHub Pages',
            ResumeLink('Portfolio Website', PortfolioContent.profile.portfolio),
            [
              'Designed and deployed a responsive personal portfolio with custom theming, animation and project case studies.',
            ],
          ),
          _rich([_Run('Additional Project', s.jobRole)]),
          _h(3.25),
          pw.SizedBox(
            width: 480.6,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 8.71,
                  child: pw.Text('-', style: s.projectBullet),
                ),
                pw.Expanded(
                  child: _rich([
                    _Run(
                      'Disk Scheduling Algorithms Visualizer',
                      s.projectTitleSmall,
                      url:
                          'https://github.com/SarthakGupta2912/Disk-Scheduling-Algorithms-OS-Unity',
                    ),
                    _Run(
                      ' (Unity, C#): interactive FCFS, SSTF, SCAN and C-SCAN simulator with real-time animation and step-by-step playback.',
                      s.projectBullet,
                    ),
                  ]),
                ),
              ],
            ),
          ),
          _h(12.33),
          _sectionHeading(s, 'Education'),
          _h(6.5),
          _rich([
            _Run('Master of Computer Applications (MCA)', s.educationBold),
            _Run('  |  Panjab University  |  ', s.education),
            _Run('2022 - 2024', s.educationYear),
          ]),
          _h(3.74),
          _rich([
            _Run('Bachelor of Computer Applications (BCA)', s.educationBold),
            _Run('  |  Rayat Bahra University  |  ', s.education),
            _Run('2019 - 2022', s.educationYear),
          ]),
          _h(12.9),
          _sectionHeading(s, 'Achievements'),
          _h(6.5),
          for (final achievement in _achievements)
            _bullet(s, achievement, s.achievement),
        ],
      ),
    ),
  );

  return document.save();
}

const _achievements = [
  'Shipped production applications to Google Play Store and the Apple App Store, including the live AI app PathKosh and the LIMS billing app, both available on Google Play.',
  'Built four portfolio projects spanning on-device AI, LLM applications, offline-first billing and Flutter Web.',
  'Won 1st position in Chess (Boys) at Khelotsav, the 10th Annual Sports Meet of Panjab University Swami Sarvanand Giri Regional Centre, Hoshiarpur.',
  'Secured 2nd position at the Chess Competition, IFB Point, Panchkula.',
  'Won 1st position at the Haryana State Chess Championship and received a gold medal.',
  'Received the Excellence in Sports award for Outstanding Achievement in Chess, Bhavan Vidyalaya, Panchkula.',
];

pw.Widget _project(
  _Styles s,
  String title,
  String tagline,
  String tech,
  ResumeLink? link,
  List<String> bullets, {
  ResumeLink? trailing,
}) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _rich([
        _Run(title, s.projectTitle, url: link?.url),
        _Run(' - $tagline  |  ', s.jobMeta),
        _Run(tech, s.projectMeta),
        if (trailing != null) ...[
          _Run('  |  ', s.jobMeta),
          _Run(trailing.label, s.projectTitle, url: trailing.url),
        ],
      ]),
      _h(3.25),
      for (final bullet in bullets)
        _bullet(s, bullet, s.projectBullet, gap: 3.55, width: 480.6),
      _h(4.67),
    ],
  );
}

/// Builds the ATS-friendly resume PDF in the reference layout.
///
/// The experience years in the summary are derived from the periods in
/// [PortfolioContent.experience] at the moment of download.
Future<Uint8List> buildResumePdf({DateTime? now}) => _render(now: now);



