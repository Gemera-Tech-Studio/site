/// Every word the site shows, in one place, so the copy can be revised
/// without touching layout code. `web/index.html` carries a `<noscript>`
/// copy of the home page for crawlers; keep the two in step.
///
/// Column bodies use `**…**` to mark the phrases set in red.
///
/// TODO(operator): the copy is still being revised. Lines marked TODO are
/// placeholders; plan contents and prices are undecided and are not
/// invented here.
library;

/// Route paths.
abstract final class SitePaths {
  static const home = '/';
  static const solutions = '/solutions';
  static const pricing = '/pricing';
  static const contact = '/contact';
  static const about = '/about';

  static const all = {home, solutions, pricing, contact, about};
}

/// The navbar's items, in order.
enum NavDestination {
  solutions('SOLUTIONS', SitePaths.solutions),
  pricing('PRICING', SitePaths.pricing),
  contact('CONTACT US', SitePaths.contact),
  about('ABOUT', SitePaths.about);

  const NavDestination(this.label, this.path);
  final String label;
  final String path;
}

/// A labelled column: "ROI", "COST", "SOLO"…
class Pillar {
  const Pillar(this.label, this.body);
  final String label;

  /// Body copy; `**phrase**` marks a highlight.
  final String body;
}

/// A subscription tier. [id] is what the contact form sends as `plan`.
class Plan {
  const Plan({
    required this.id,
    required this.label,
    required this.summary,
    required this.price,
    required this.includes,
  });
  final String id;
  final String label;

  /// The home page's column body; `**phrase**` marks a highlight.
  final String summary;

  /// TODO(operator): undecided. Shown as written.
  final String price;

  /// TODO(operator): undecided. What the pricing page lists.
  final List<String> includes;
}

abstract final class SiteCopy {
  static const studioName = 'Gemera Tech Studio';
  static const wordmarkPrimary = 'GEMERA';
  static const wordmarkSecondary = 'TECH STUDIO';

  // ---- Home: hero ----
  static const heroKicker =
      'Tech shouldn’t be expensive, complicated, or fragmented.';
  static const heroTitle = 'One vendor. One price. Zero complexity.';
  static const seePlans = 'See plans';
  static const getInTouch = 'Get in touch';

  // ---- Home: the problem ----
  static const problemTitle =
      'So you’re a business owner wrangling with data and tooling '
      'yourself?';
  static const problemPillars = [
    Pillar(
      'ROI',
      'Most small businesses lose up to **30% of revenue** to operational '
          'inefficiencies. And **67% of businesses** don’t trust AI to '
          'generate value for customers.',
    ),
    Pillar(
      'COST',
      'Our solution gives you access to the technical freedom of having your '
          'own IT department, without the HR or payroll overhead. **Save '
          'hundreds of thousands of dollars** in operating costs with our '
          'fixed-price plans that absorb most of the variable costs.',
    ),
    Pillar(
      'EXPERTISE',
      'You’re not running a tech business, so software shouldn’t '
          'have to be your area of expertise. **Our consultant works with '
          'you** to understand your business and advise on the best '
          'long-term strategy',
    ),
  ];
  static const seePricing = 'See pricing';

  // ---- Home: dashboard ----
  static const dashboardTitle =
      'All your tools, data, and people unified in one dashboard';

  /// Shown in the panel until a video is set in [SiteMedia].
  static const dashboardPlaceholder = 'VIDEO';
  static const dashboardVideoLabel = 'A walkthrough of the Gemera dashboard';

  // ---- Home: plans ----
  static const plansTitle =
      'This isn’t for the ambitious or high-budget businesses';

  // ---- Home: email capture ----
  static const emailHint = 'Enter your email address';
  static const getStarted = 'Get started';
  static const sending = 'Sending…';
  // TODO(operator): add a response time here if you want to promise one.
  static const emailReceived = 'Thanks — we’ll be in touch.';
  static const emailInvalid = 'Enter a valid email address.';
  static const rateLimited =
      'Too many attempts — please try again in a few minutes.';
  static const sendFailed =
      'Something went wrong sending that. Please try again.';

  // ---- Pricing page ----
  static const pricingTitle = 'Plans';
  // TODO(operator): pricing page intro.
  static const pricingIntro =
      'One fixed monthly price per plan, covering the software, the '
      'consultant and the upkeep. Pricing is being finalised.';
  static const pricingCta = 'Ask about a plan';

  // ---- Contact page ----
  static const contactTitle = 'Get in touch';
  // TODO(operator): contact page intro.
  static const contactIntro =
      'Tell us about your business and what you need, and we’ll get back '
      'to you.';
  static const fieldName = 'Name';
  static const fieldContact = 'Email or phone number';
  static const fieldCompany = 'Company (optional)';
  static const fieldPlan = 'Plan you’re interested in (optional)';
  static const fieldMessage = 'What do you need?';
  static const planUnsure = 'Not sure yet';
  static const submit = 'Send';
  static const formReceived = 'Thanks — we’ve got your message and will reply.';
  static const nameRequired = 'Enter your name.';
  static const contactInvalid = 'Enter an email address or phone number.';
  static const messageRequired = 'Tell us what you need.';

  // ---- About page ----
  static const aboutTitle = 'About Gemera Tech Studio';
  // TODO(operator): about page copy.
  static const aboutSections = [
    Pillar(
      'WHO WE ARE',
      'TODO: a short introduction to the studio and the people behind it.',
    ),
    Pillar(
      'HOW WE WORK',
      'TODO: how an engagement runs, from the first conversation to the '
          'monthly plan.',
    ),
    Pillar(
      'WHY GEMERA',
      'TODO: what makes the studio different for a small business.',
    ),
  ];

  // ---- Solutions page ----
  static const solutionsTitle = 'Solutions';
  // TODO(operator): solutions page copy.
  static const solutionsIntro =
      'TODO: what Gemera Tech Studio builds and runs for a small business.';
  static const solutionsSections = [
    Pillar('DASHBOARD', 'TODO: the unified dashboard.'),
    Pillar('AUTOMATION', 'TODO: workflows and automations.'),
    Pillar('DATA', 'TODO: data, reporting and integrations.'),
  ];
}

/// SOLO / GROWTH / SCALE. The home page shows [Plan.summary]; the pricing
/// page shows all of it.
///
/// TODO(operator): the summaries are the Figma frame's draft copy (SOLO and
/// SCALE repeat the ROI and EXPERTISE text); prices and contents are
/// undecided.
const plans = [
  Plan(
    id: 'solo',
    label: 'SOLO',
    summary:
        'Most small businesses lose up to **30% of revenue** to operational '
        'inefficiencies. And **67% of businesses** don’t trust AI to '
        'generate value for customers.',
    price: 'Pricing to be announced',
    includes: ['TODO: what SOLO includes'],
  ),
  Plan(
    id: 'growth',
    label: 'GROWTH',
    summary:
        'Manpower costs are the biggest concern for SMBs. Our solution gives '
        'you access to the technical freedom of having your own IT '
        'department, without the HR or payroll overhead. **Save hundreds of '
        'thousands of dollars** in operating costs with our fixed-price '
        'plans.',
    price: 'Pricing to be announced',
    includes: ['TODO: what GROWTH includes'],
  ),
  Plan(
    id: 'scale',
    label: 'SCALE',
    summary:
        'You’re not running a tech business, so software shouldn’t '
        'have to be your area of expertise. **Our consultant works with '
        'you** to understand your business and advise on the best long-term '
        'strategy',
    price: 'Pricing to be announced',
    includes: ['TODO: what SCALE includes'],
  ),
];

/// Media the site shows.
abstract final class SiteMedia {
  /// The dashboard walkthrough: a URL (`https://…`) or a bundled asset
  /// path (`assets/video/…`, also listed under `flutter: assets:` in
  /// pubspec.yaml). Null shows the placeholder panel.
  ///
  /// TODO(operator): set once the video exists.
  static const String? dashboardVideo = null;
}
