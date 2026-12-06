import 'package:flutter/material.dart';

/// Every string, link and number shown on the site lives here.
/// Nothing on the site should invent a metric, employer or URL.
class Profile {
  const Profile({
    required this.name,
    required this.role,
    required this.location,
    required this.email,
    required this.github,
    required this.linkedin,
    required this.portfolio,
    required this.headlineLead,
    required this.headlineStrong,
    required this.headlineAccent,
    required this.headlineTail,
    required this.stack,
  });

  final String name;
  final String role;
  final String location;
  final String email;
  final String github;
  final String linkedin;
  final String portfolio;

  /// "I build " + [headlineStrong] + ", " + [headlineAccent] + " and " +
  /// [headlineTail]. Broken into runs so the accent word can be coloured.
  final String headlineLead;
  final String headlineStrong;
  final String headlineAccent;
  final String headlineTail;
  final String stack;

  String get firstName => name.split(' ').first;
}

class AboutNote {
  const AboutNote(this.text, {this.linkLabel, this.linkUrl});

  final String text;
  final String? linkLabel;
  final String? linkUrl;
}

class AboutContent {
  const AboutContent({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.notes,
  });

  final String eyebrow;
  final String title;
  final String body;
  final List<AboutNote> notes;
}

class ExperienceEntry {
  const ExperienceEntry({
    required this.role,
    required this.company,
    required this.period,
    required this.points,
  });

  final String role;
  final String company;
  final String period;
  final List<String> points;
}

class ProjectLink {
  const ProjectLink({required this.label, required this.url});

  final String label;
  final String url;
}

class ProjectEntry {
  const ProjectEntry({
    required this.title,
    required this.tagline,
    required this.description,
    required this.highlights,
    required this.tags,
    required this.status,
    required this.accent,
    required this.links,
    required this.monolithHeight,
  });

  final String title;
  final String tagline;
  final String description;
  final List<String> highlights;
  final List<String> tags;
  final String status;
  final Color accent;
  final List<ProjectLink> links;

  /// Used only for the procedural monolith silhouette.
  final double monolithHeight;

  bool get isExternalCollection => links.length == 1;
}

class SkillGroup {
  const SkillGroup({required this.title, required this.items});

  final String title;
  final List<String> items;
}

class ChessContent {
  const ChessContent({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.aside,
    required this.tags,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String aside;
  final List<String> tags;
}

class ContactContent {
  const ContactContent({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.closing,
    required this.footer,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String closing;
  final String footer;
}

class StationMeta {
  const StationMeta({
    required this.index,
    required this.id,
    required this.label,
  });

  final int index;
  final String id;
  final String label;
}

class PortfolioContent {
  const PortfolioContent._();

  static const profile = Profile(
    name: 'Sarthak Gupta',
    role: 'Software Engineer',
    location: 'India',
    email: 'sarthakgupta2912@gmail.com',
    github: 'https://github.com/SarthakGupta2912',
    linkedin: 'https://www.linkedin.com/in/sarthakgupta2912/',
    portfolio: 'https://sarthakgupta2912.github.io/Sarthak_Portfolio_Website/',
    headlineLead: 'I build ',
    headlineStrong: 'offline-first products',
    headlineAccent: 'on-device AI',
    headlineTail:
        'immersive experiences across mobile, desktop and game engines.',
    stack: 'FLUTTER  ·  DART  ·  AI  ·  UNITY',
  );

  static const about = AboutContent(
    eyebrow: '01 — SIGNAL',
    title: 'Offline-first by default.',
    body:
        "I'm a Flutter developer based in India. I enjoy building products that work offline, feel instant, and use AI where it actually helps.",
    notes: [
      AboutNote('I build production apps for Android, iOS and Windows.'),
      AboutNote("I'm exploring on-device LLMs, RAG, MCP and computer vision."),
      AboutNote(
        "I've shipped PathKosh to Google Play. ",
        linkLabel: 'View on Google Play',
        linkUrl: 'https://play.google.com/store/apps/details?id=com.Sarthak.pathkosh',
      ),
      AboutNote('I built Fridge Roulette, a 100% on-device AI cooking game.'),
      AboutNote(
        'LIMS is now on Google Play. Offline-first billing and local shop ordering for Android and Windows. ',
        linkLabel: 'View on Google Play',
        linkUrl: 'https://play.google.com/store/apps/details?id=com.Sarthak.lims',
      ),
    ],
  );

  static const experience = <ExperienceEntry>[
    ExperienceEntry(
      role: 'Software Developer',
      company: 'BigVision Software Services',
      period: 'Feb 2024 – Present',
      points: [
        'Led Flutter front-end dev, accelerating feature rollouts by 25%.',
        'Integrated OpenAI ChatGPT APIs, driving 15% increase in engagement.',
        'Optimized API latency by 30% and implemented robust Stripe payment flows.',
        'Slashed crash incidents by 90% via lazy loading and intelligent caching.',
      ],
    ),
    ExperienceEntry(
      role: 'Game Developer Intern',
      company: 'Immersivevision Technology',
      period: 'Feb 2022 – Jul 2022',
      points: [
        'Developed immersive virtual environments and mechanics in Unity.',
        'Integrated Cinemachine for dynamic camera control and cutscenes.',
        'Implemented Object Pooling, minimizing runtime allocations and GC overhead.',
      ],
    ),
    ExperienceEntry(
      role: 'Game Developer Intern',
      company: 'K12 Techno Services',
      period: 'Aug 2021 – Oct 2021',
      points: [
        'Coded game logic for educational games using Unity and C#.',
        'Collaborated closely with design teams to ensure engaging UX.',
      ],
    ),
  ];

  static const projects = <ProjectEntry>[
    ProjectEntry(
      title: 'Fridge Roulette',
      tagline: 'On-device AI cooking game for kids',
      description:
          'Snap one photo of your fridge and Fridge Roulette turns it into a cooking challenge. Two YOLO models and ML Kit label reading find the food, then a Qwen2.5 0.5B model writes a kid-safe recipe word by word — entirely on the phone, with no account, ads, or analytics.',
      highlights: [
        '100% on-device inference — photos never leave the phone',
        'Qwen2.5 0.5B streamed token-by-token via MediaPipe',
        'COCO + FoodSeg103 detectors and a 96-food catalog',
      ],
      tags: ['Flutter', 'On-Device LLM', 'YOLO', 'ML Kit OCR'],
      status: 'Android · Offline',
      accent: Color(0xFF4ADE80),
      links: [
        ProjectLink(
          label: 'View source',
          url: 'https://github.com/SarthakGupta2912/Fridge-Roulette',
        ),
      ],
      monolithHeight: 5.4,
    ),
    ProjectEntry(
      title: 'LIMS',
      tagline: 'Offline-first billing & local shop ordering',
      description:
          'LIMS gives small shops a complete billing and order desk without a cloud backend. It runs on Android and Windows, keeps products, invoices, and orders in local SQLite, and lets customers join a shop hotspot by QR to browse the menu, place orders, and track pickup over the local network.',
      highlights: [
        'SQLite is the source of truth, with delta sync between devices',
        'QR-paired hotspot ordering over local Wi-Fi discovery',
        'PDF invoices, templates, and role-based local profiles',
      ],
      tags: ['Flutter', 'SQLite', 'Windows', 'Wi-Fi Direct', 'Google Play'],
      status: 'Google Play · Windows',
      accent: Color(0xFF00E5FF),
      links: [
        ProjectLink(
          label: 'View on Google Play',
          url: 'https://play.google.com/store/apps/details?id=com.Sarthak.lims',
        ),
        ProjectLink(
          label: 'View source',
          url: 'https://github.com/SarthakGupta2912/LIMS',
        ),
      ],
      monolithHeight: 6.4,
    ),
    ProjectEntry(
      title: 'PathKosh',
      tagline: 'AI skill trees for any learning goal',
      description:
          'PathKosh turns a big goal into a clear skill tree. Tell Forge AI what you want to learn, your level and timeline, and it builds a step-by-step roadmap with prerequisites, difficulty, time estimates and XP. Chat for guidance, track progress, and pick up where you left off — in English or Hindi.',
      highlights: [
        'AI roadmaps and coaching through user-chosen OpenRouter models',
        'Prerequisite-locked steps with difficulty, time and XP',
        'Live on Google Play with saved progress and no data collected',
      ],
      tags: ['Flutter', 'OpenRouter AI', 'Google Play', 'English + Hindi'],
      status: 'Google Play · Live',
      accent: Color(0xFFE6BE8A),
      links: [
        ProjectLink(
          label: 'View on Google Play',
          url:
              'https://play.google.com/store/apps/details?id=com.Sarthak.pathkosh',
        ),
      ],
      monolithHeight: 5.9,
    ),
    ProjectEntry(
      title: 'More on GitHub',
      tagline: 'The builds that do not fit in a store listing',
      description:
          'Algorithm visualizers, Flutter experiments and the builds that do not fit in a store listing. Unity disk-scheduling demos (FCFS, SSTF, SCAN, LOOK) and C# quiz games sit beside Flutter packages like kinetic_lens_effect, contacts and task apps, with DSA work in C/C++/Java.',
      highlights: [
        'Unity algorithm visualizers — FCFS, SSTF, SCAN and LOOK, plus C# quiz games',
        'Flutter packages & apps — kinetic_lens_effect, contacts and task apps',
        'DSA & core coding — search, arrays, randomization and OOP in C/C++/Java',
      ],
      tags: ['Flutter', 'Unity', 'C#', 'Dart', 'C/C++', 'DSA'],
      status: 'Open source',
      accent: Color(0xFFEDEDE3),
      links: [
        ProjectLink(
          label: 'Explore repositories',
          url: 'https://github.com/SarthakGupta2912',
        ),
      ],
      monolithHeight: 4.8,
    ),
  ];

  static const skillGroups = <SkillGroup>[
    SkillGroup(
      title: 'Mobile & Desktop',
      items: [
        'Flutter & Dart',
        'Android · iOS · Windows',
        'Offline-First Architecture',
        'Stripe & Payment Flows',
      ],
    ),
    SkillGroup(
      title: 'AI',
      items: [
        'On-Device LLMs (LiteRT)',
        'YOLO & MediaPipe',
        'ML Kit / OCR Pipelines',
        'RAG & MCP Systems',
      ],
    ),
    SkillGroup(
      title: 'Game Dev',
      items: [
        'Unity Engine',
        'C# Scripting',
        'Gameplay Mechanics & Physics',
        'Object Pooling',
      ],
    ),
    SkillGroup(
      title: 'Core Languages',
      items: [
        'Java & C/C++',
        'Data Structures',
        'SQLite & MySQL',
        'Problem Solving',
      ],
    ),
  ];

  static const chess = ChessContent(
    eyebrow: '04 — ENDGAME',
    title: 'The quiet board.',
    body:
        'Chess is a game of positions, not moves. Read the constraints, choose the smallest move, and let the rest of the board answer.',
    aside:
        'The same discipline shapes the work: understand the system first, then make the one change everything else depends on.',
    tags: ['PATIENCE', 'POSITION', 'CONSEQUENCE'],
  );

  static const contact = ContactContent(
    eyebrow: '05 — TRANSMIT',
    title: "Let's make something useful.",
    body: 'Have an idea, a project, or a role in mind?',
    closing: 'Building useful things, one commit at a time.',
    footer: 'Designed and engineered by Sarthak Gupta',
  );

  static const stations = <StationMeta>[
    StationMeta(index: 0, id: 'hero', label: 'Signal'),
    StationMeta(index: 1, id: 'about', label: 'Profile'),
    StationMeta(index: 2, id: 'projects', label: 'Builds'),
    StationMeta(index: 3, id: 'skills', label: 'Arsenal'),
    StationMeta(index: 4, id: 'chess', label: 'Endgame'),
    StationMeta(index: 5, id: 'contact', label: 'Transmit'),
  ];
}
