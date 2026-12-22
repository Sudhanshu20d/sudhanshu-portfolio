import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/animations/cursor_spotlight.dart';
import 'core/animations/marquee_strip.dart';
import 'core/animations/scroll_reveal.dart';
import 'core/constants/portfolio_data.dart';
import 'core/navigation/section_history.dart' as history;
import 'core/theme/app_colors.dart';
import 'core/widgets/difference_header.dart';
import 'core/widgets/resume_modal.dart';
import 'sections/about/about_section.dart';
import 'sections/contact/contact_section.dart';
import 'sections/experience/experience_section.dart';
import 'sections/footer/footer_section.dart';
import 'sections/github/github_section.dart';
import 'sections/hero/hero_section.dart';
import 'sections/navbar/desktop_navbar.dart';
import 'sections/navbar/mobile_drawer.dart';
import 'sections/projects/featured_projects.dart';
import 'sections/projects/private_projects.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // These fragments identify sections of one document, not Navigator routes.
  if (kIsWeb) setUrlStrategy(null);
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key});

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp>
    with WidgetsBindingObserver {
  SemanticsHandle? _webSemantics;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (kIsWeb) _webSemantics = SemanticsBinding.instance.ensureSemantics();
  }

  @override
  void didChangePlatformBrightness() {
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _webSemantics?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: PortfolioData.pageTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: AppColors.isLight ? Brightness.light : Brightness.dark,
        colorSchemeSeed: AppColors.accent,
        focusColor: AppColors.accentSubtle,
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      builder: (context, child) => TickerMode(
        enabled: !MediaQuery.disableAnimationsOf(context),
        child: child!,
      ),
      home: PortfolioHomePage(),
    );
  }
}

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  Offset _mousePosition = Offset.zero;
  StreamSubscription<String>? _historySubscription;
  bool _isScrolled = false;
  double _scrollProgress = 0.0;
  String _activeSection = 'hero';
  bool _isMobileMenuOpen = false;

  final _sections = {
    for (final id in [
      'hero',
      'apps',
      'projects',
      'about',
      'experience',
      'contact',
    ])
      id: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (kIsWeb) {
      _historySubscription = history.sectionChanges.listen(_restoreSection);
      if (history.currentSection != 'hero') {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _openInitialSection(),
        );
      }
    }
  }

  Future<void> _openInitialSection() async {
    // Wait for bundled fonts to settle before measuring the sections above us.
    await GoogleFonts.pendingFonts();
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _restoreSection(history.currentSection);
  }

  void _restoreSection(String section) {
    if (_isMobileMenuOpen) setState(() => _isMobileMenuOpen = false);
    _scrollToSection(section, fromHistory: true);
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final progress = maxScroll > 0 ? (offset / maxScroll).clamp(0.0, 1.0) : 0.0;

    final scrolled = offset > 40;
    if (scrolled != _isScrolled || progress != _scrollProgress) {
      setState(() {
        _isScrolled = scrolled;
        _scrollProgress = progress;
      });
    }

    _detectActiveSection();
  }

  void _detectActiveSection() {
    String active = 'hero';
    for (final entry in _sections.entries) {
      final box = entry.value.currentContext?.findRenderObject();
      if (box is RenderBox && box.localToGlobal(Offset.zero).dy <= 160) {
        active = entry.key;
      }
    }
    if (_activeSection != active) setState(() => _activeSection = active);
  }

  void _scrollToSection(String section, {bool fromHistory = false}) {
    final box = _sections[section]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !_scrollController.hasClients) return;
    if (!fromHistory) history.pushSection(section);

    final headerHeight = MediaQuery.paddingOf(context).top + 80;
    final target =
        (_scrollController.offset +
                box.localToGlobal(Offset.zero).dy -
                headerHeight)
            .clamp(0.0, _scrollController.position.maxScrollExtent);
    if (fromHistory || MediaQuery.disableAnimationsOf(context)) {
      _scrollController.jumpTo(target);
    } else {
      _scrollController.animateTo(
        target,
        duration: Duration(milliseconds: section == 'hero' ? 800 : 700),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _historySubscription?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 960;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: MouseRegion(
        onHover: (e) {
          setState(() {
            _mousePosition = e.position;
          });
        },
        child: Stack(
          children: [
            // Moving editorial grid and ambient spotlight background
            if (!isMobile)
              Positioned.fill(
                child: CustomPaint(
                  painter: BackgroundGridPainter(mousePosition: _mousePosition),
                ),
              ),

            // Scrollable Content
            Positioned.fill(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    children: [
                      SizedBox(
                        height: isMobile
                            ? MediaQuery.of(context).padding.top + 72
                            : 72,
                      ),

                      // Hero Section / Index
                      Container(
                        key: _sections['hero'],
                        child: HeroSection(
                          mousePosition: _mousePosition,
                          onViewProjectsTap: () => _scrollToSection('apps'),
                          onResumeTap: () => ResumeModal.show(context),
                          onGithubTap: () =>
                              _launchUrl(PortfolioData.githubUrl),
                        ),
                      ),

                      // Subtle Editorial Marquee Strip
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: MarqueeStrip(items: PortfolioData.marqueeSkills),
                      ),

                      // 01. Apps (Vapi Startup Community, Bhajan & Kirtan)
                      Container(
                        key: _sections['apps'],
                        child: ScrollReveal(child: FeaturedProjectsSection()),
                      ),

                      // 02. Selected Projects (Animal Pop Kids, CRM365, Saifee Milk)
                      Container(
                        key: _sections['projects'],
                        child: ScrollReveal(child: PrivateProjectsSection()),
                      ),

                      // 03. About Section
                      Container(
                        key: _sections['about'],
                        child: ScrollReveal(child: AboutSection()),
                      ),

                      // 04. Experience Section
                      Container(
                        key: _sections['experience'],
                        child: ScrollReveal(child: ExperienceSection()),
                      ),

                      // 05. GitHub Section (Terminal CLI view)
                      ScrollReveal(child: GitHubSection()),

                      // 06. Contact Section
                      Container(
                        key: _sections['contact'],
                        child: ScrollReveal(child: ContactSection()),
                      ),

                      // Footer
                      FooterSection(
                        onScrollToTop: () => _scrollToSection('hero'),
                        onNavTap: _scrollToSection,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Top Reading Progress Line (Minimal indicator)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 2.0,
                color: Colors.transparent,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: _scrollProgress,
                  child: Container(
                    decoration: BoxDecoration(color: AppColors.accent),
                  ),
                ),
              ),
            ),

            // Top Fixed Navbar
            Positioned(
              top: 2.0,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: Border(bottom: BorderSide(color: AppColors.hairline)),
                ),
                child: DifferenceHeader(
                  child: isMobile
                      ? MobileNavbar(
                          isScrolled: _isScrolled,
                          onOpenMenu: () =>
                              setState(() => _isMobileMenuOpen = true),
                          onResumeTap: () => ResumeModal.show(context),
                        )
                      : DesktopNavbar(
                          isScrolled: _isScrolled,
                          activeSection: _activeSection,
                          onNavTap: _scrollToSection,
                          onResumeTap: () => ResumeModal.show(context),
                        ),
                ),
              ),
            ),

            // Fullscreen Mobile Drawer
            if (isMobile && _isMobileMenuOpen)
              Positioned.fill(
                child: MobileDrawer(
                  onNavTap: _scrollToSection,
                  onClose: () => setState(() => _isMobileMenuOpen = false),
                  onResumeTap: () => ResumeModal.show(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
