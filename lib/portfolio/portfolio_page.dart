import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/portfolio_data.dart';
import '../core/widgets/resume_modal.dart';
import '../models/project_model.dart';

const _lime = Color(0xFFD2F832);
const _ink = Color(0xFF101110);
const _panel = Color(0xFF191B18);
const _white = Color(0xFFF1F2E9);
const _muted = Color(0xFFADB0A5);
const _line = Color(0xFF30332C);

TextStyle _type(
  double size, {
  Color color = _white,
  FontWeight weight = FontWeight.w400,
  double height = 1.3,
}) => TextStyle(
  fontFamily: 'Arial',
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
  letterSpacing: size > 35 ? -size * .045 : -.15,
);

Widget _label(String text, {Color color = _muted}) => Text(
  text,
  style: TextStyle(
    fontFamily: 'monospace',
    fontSize: 10,
    letterSpacing: 1.5,
    color: color,
    height: 1.6,
  ),
);

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});
  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final _scroll = ScrollController();
  final _keys = List.generate(5, (_) => GlobalKey());
  final _progress = ValueNotifier<double>(0);
  int _active = 0;
  int _filter = 0;
  static const _nav = ['Home', 'Work', 'About', 'Experience', 'Contact'];
  static const _sectionIds = ['home', 'work', 'about', 'experience', 'contact'];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    final initialFragment = Uri.base.fragment.toLowerCase();
    final initialIndex = _sectionIds.indexOf(initialFragment);
    if (initialIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _go(initialIndex, updateHistory: false);
      });
    }
  }

  void _onScroll() {
    final extent = _scroll.position.maxScrollExtent;
    _progress.value = extent > 0 ? (_scroll.offset / extent).clamp(0, 1) : 0;
    var current = 0;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero).dy <= 160) current = i;
    }
    if (_scroll.position.extentAfter < 10) current = 4;
    if (_active != current) setState(() => _active = current);
  }

  void _go(int index, {bool updateHistory = true}) {
    if (updateHistory) {
      SystemNavigator.routeInformationUpdated(
        uri: Uri(path: '/', fragment: index == 0 ? '' : _sectionIds[index]),
      );
    }
    final target = _keys[index].currentContext;
    if (target != null) {
      final box = target.findRenderObject() as RenderBox;
      final offset = (_scroll.offset + box.localToGlobal(Offset.zero).dy - 100)
          .clamp(0.0, _scroll.position.maxScrollExtent);
      _scroll.animateTo(
        offset,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _open(String url) async {
    try {
      final success = await launchUrl(
        PortfolioData.resolveSiteUri(url),
        mode: LaunchMode.platformDefault,
      );
      if (!success) throw StateError('Unable to open link');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open the link. Please visit $url')),
        );
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 800;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1440),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: mobile ? 22 : 64),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: mobile ? 110 : 150),
                        Container(key: _keys[0], child: _hero(mobile)),
                        const SizedBox(height: 56),
                        _capabilities(mobile),
                        SizedBox(height: mobile ? 80 : 120),
                        Container(
                          key: _keys[1],
                          child: _Reveal(child: _work(mobile)),
                        ),
                        SizedBox(height: mobile ? 80 : 120),
                        Container(
                          key: _keys[2],
                          child: _Reveal(child: _about(mobile)),
                        ),
                        SizedBox(height: mobile ? 80 : 120),
                        Container(
                          key: _keys[3],
                          child: _Reveal(child: _experience(mobile)),
                        ),
                        SizedBox(height: mobile ? 80 : 120),
                        _Reveal(child: _openSource(mobile)),
                        SizedBox(height: mobile ? 80 : 120),
                        Container(
                          key: _keys[4],
                          child: _Reveal(child: _contact(mobile)),
                        ),
                        _footer(mobile),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: 0, left: 0, right: 0, child: _navbar(mobile)),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (_, value, child) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(widthFactor: value, child: child),
                ),
                child: Container(
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_lime, Color(0xFF70E6C2)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navbar(bool mobile) => Container(
    decoration: BoxDecoration(
      color: _ink,
      border: const Border(bottom: BorderSide(color: _line)),
    ),
    child: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: mobile ? 22 : 64,
              vertical: 18,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: InkWell(
                        onTap: () => _go(0),
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _lime,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x22D2F832),
                                    blurRadius: 18,
                                  ),
                                ],
                              ),
                              child: Text(
                                PortfolioData.monogram,
                                style: _type(
                                  18,
                                  color: _ink,
                                  weight: FontWeight.w800,
                                  height: 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Text(
                              'sudhanshu',
                              style: _type(17, weight: FontWeight.w600),
                            ),
                            Text('.dev', style: _type(17, color: _muted)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (!mobile) ...[
                  for (var i = 1; i < 4; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: Link(
                        uri: Uri(path: '/', fragment: _sectionIds[i]),
                        target: LinkTarget.self,
                        builder: (context, _) => TextButton(
                          onPressed: () => _go(i),
                          child: Text(
                            _nav[i],
                            style: _type(
                              13,
                              color: _active == i ? _lime : _muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Link(
                    uri: Uri(path: '/', fragment: _sectionIds[4]),
                    target: LinkTarget.self,
                    builder: (context, _) => _Action(
                      'Let’s talk',
                      onTap: () => _go(4),
                      icon: Icons.north_east,
                      compact: true,
                    ),
                  ),
                ] else
                  PopupMenuButton<int>(
                    tooltip: 'Open navigation',
                    icon: const Icon(Icons.menu_rounded, color: _white),
                    color: _panel,
                    onSelected: _go,
                    itemBuilder: (_) => [
                      for (var i = 0; i < _nav.length; i++)
                        PopupMenuItem(value: i, child: Text(_nav[i])),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _hero(bool mobile) {
    final titleSize = mobile
        ? ((MediaQuery.sizeOf(context).width - 44) * .145).clamp(37.0, 53.0)
        : 82.0;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _Dot(),
            const SizedBox(width: 9),
            Flexible(child: _label('AVAILABLE FOR FREELANCE', color: _lime)),
          ],
        ),
        const SizedBox(height: 28),
        _Reveal(
          child: Semantics(
            header: true,
            label: 'Sudhanshu Singh — Flutter Developer in Mumbai',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Small screens.',
                  style: _type(
                    titleSize,
                    weight: FontWeight.w600,
                    height: 1.03,
                  ),
                ),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [_lime, Color(0xFFA5E8B2)],
                  ).createShader(bounds),
                  child: Text(
                    'Big possibilities.',
                    style: _type(
                      titleSize,
                      weight: FontWeight.w600,
                      height: 1.08,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 25),
        _Reveal(
          delay: .12,
          child: RichText(
            text: TextSpan(
              style: _type(17, color: _muted, height: 1.7),
              children: [
                const TextSpan(text: 'Hey, I’m '),
                TextSpan(
                  text: 'Sudhanshu Singh.',
                  style: _type(17, weight: FontWeight.w600),
                ),
                const TextSpan(
                  text:
                      '\nA Flutter developer in Mumbai building Android, iOS\nand web apps with Dart, Firebase and Supabase.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        _Reveal(
          delay: .22,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Action(
                'Explore my work',
                onTap: () => _go(1),
                primary: true,
                icon: Icons.south_east,
              ),
              _Action(
                'About me',
                onTap: () => _go(2),
                icon: Icons.arrow_forward,
              ),
            ],
          ),
        ),
        const SizedBox(height: 34),
        Wrap(
          spacing: 18,
          runSpacing: 12,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: _muted),
                const SizedBox(width: 6),
                _label('MUMBAI, INDIA'),
              ],
            ),
            _label('ANDROID + iOS + WEB'),
          ],
        ),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _HeroFieldPainter()),
            ),
          ),
        ),
        Column(
          children: [
            if (mobile) ...[
              copy,
              const SizedBox(height: 38),
              const _AppOrbit(),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 11, child: copy),
                  const SizedBox(width: 30),
                  const Expanded(flex: 10, child: _AppOrbit()),
                ],
              ),
            const SizedBox(height: 38),
            Row(
              children: [
                Expanded(
                  child: _label('INDEPENDENT MIND. PRODUCT-FOCUSED CODE.'),
                ),
                if (!mobile)
                  InkWell(
                    onTap: () => _go(1),
                    child: Row(
                      children: [
                        _label('SCROLL TO EXPLORE'),
                        const SizedBox(width: 12),
                        const Icon(Icons.south, size: 15, color: _muted),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _capabilities(bool mobile) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(vertical: 25, horizontal: mobile ? 0 : 12),
    decoration: const BoxDecoration(
      border: Border(
        top: BorderSide(color: _line),
        bottom: BorderSide(color: _line),
      ),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 32,
      runSpacing: 22,
      children: [
        for (final item in [
          (Icons.flutter_dash, 'Flutter & Dart'),
          (Icons.layers_outlined, 'Clean architecture'),
          (Icons.cloud_outlined, 'Firebase, Supabase & APIs'),
          (Icons.phone_iphone, 'Android, iOS & Web'),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.$1, color: _lime, size: 20),
              const SizedBox(width: 10),
              Flexible(
                child: Text(item.$2, style: _type(14, color: _muted)),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _heading(
    String index,
    String label,
    String title,
    bool mobile, {
    Widget? trailing,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label('$index / $label', color: _lime),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: _type(
                  mobile ? 37 : 52,
                  weight: FontWeight.w500,
                  height: 1.1,
                ),
              ),
            ),
          ),
          if (trailing != null && !mobile) trailing,
        ],
      ),
      const SizedBox(height: 32),
    ],
  );

  Widget _work(bool mobile) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading(
        '01',
        'SELECTED WORK',
        'Ideas, built into reality.',
        mobile,
        trailing: _label('REAL APPS. REAL-WORLD USE.'),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < 3; i++)
            ChoiceChip(
              label: Text(['All work', 'Published apps', 'Private work'][i]),
              selected: _filter == i,
              onSelected: (_) => setState(() => _filter = i),
              showCheckmark: false,
              selectedColor: _lime,
              backgroundColor: _panel,
              labelStyle: _type(
                12,
                color: _filter == i ? _ink : _muted,
                weight: FontWeight.w500,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: BorderSide(color: _filter == i ? _lime : _line),
              ),
            ),
        ],
      ),
      const SizedBox(height: 24),
      if (_filter != 2)
        _responsivePair(mobile, [
          for (var i = 0; i < PortfolioData.publishedProjects.length; i++)
            _projectCard(PortfolioData.publishedProjects[i], i),
        ]),
      if (_filter == 0) const SizedBox(height: 20),
      if (_filter != 1)
        _responsivePair(mobile, [
          for (final project in PortfolioData.privateProjects)
            _privateCard(project),
        ]),
    ],
  );

  Widget _responsivePair(bool mobile, List<Widget> children) => mobile
      ? Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 20),
              children[i],
            ],
          ],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 22),
              Expanded(child: children[i]),
            ],
          ],
        );

  Widget _projectCard(ProjectModel project, int index) => _HoverPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _gallery(project),
          child: SizedBox(
            height: 340,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: index == 0
                              ? [
                                  const Color(0xFF283B36),
                                  const Color(0xFF182824),
                                ]
                              : [
                                  const Color(0xFF433326),
                                  const Color(0xFF29241E),
                                ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    left: 20,
                    child: _Pill(
                      '●  PUBLISHED',
                      color: index == 0
                          ? const Color(0xFFBDE7C8)
                          : const Color(0xFFF3D4AA),
                    ),
                  ),
                  Center(
                    child: Transform.translate(
                      offset: const Offset(-40, 52),
                      child: Transform.rotate(
                        angle: -.10,
                        child: _Phone(
                          asset: project.screenshotAssets[0],
                          height: 330,
                          semanticLabel: '${project.title} screenshot 1',
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 25,
                    top: 75,
                    child: Transform.rotate(
                      angle: .12,
                      child: _Phone(
                        asset: project.screenshotAssets[1],
                        height: 300,
                        semanticLabel: '${project.title} screenshot 2',
                      ),
                    ),
                  ),
                  Positioned(
                    right: 18,
                    bottom: 18,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: _ink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.fullscreen,
                        size: 18,
                        color: _white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(project.category),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        project.title,
                        style: _type(25, weight: FontWeight.w500),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Explore ${project.title}',
                    onPressed: () => _gallery(project),
                    icon: const Icon(Icons.north_east, color: _lime, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                project.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: _type(13, color: _muted, height: 1.7),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tech in project.technologies.take(3)) _Pill(tech),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 18,
                runSpacing: 8,
                children: [
                  if (project.playStoreUrl != null)
                    _textLink(
                      'Google Play',
                      () => _open(project.playStoreUrl!),
                      url: project.playStoreUrl,
                    ),
                  if (project.appStoreUrl != null)
                    _textLink(
                      'App Store',
                      () => _open(project.appStoreUrl!),
                      url: project.appStoreUrl,
                    ),
                  _textLink('Explore app', () => _gallery(project)),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _privateCard(ProjectModel project) => _HoverPanel(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_outlined, color: _lime, size: 27),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _label('PRIVATE / ENTERPRISE'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Semantics(
            header: true,
            child: Text(
              project.title,
              style: _type(23, weight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            project.description,
            style: _type(13, color: _muted, height: 1.7),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final feature in project.keyFeatures.take(3)) _Pill(feature),
            ],
          ),
          const SizedBox(height: 22),
          _textLink(
            'Discuss this project',
            () => _open(
              'mailto:${PortfolioData.email}?subject=${Uri.encodeComponent('Let’s discuss ${project.title}')}',
            ),
            url:
                'mailto:${PortfolioData.email}?subject=${Uri.encodeComponent('Let’s discuss ${project.title}')}',
          ),
        ],
      ),
    ),
  );

  Widget _textLink(String text, VoidCallback action, {String? url}) {
    final button = TextButton(
      onPressed: action,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        foregroundColor: _lime,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(text, style: _type(12, color: _lime)),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.north_east, size: 14),
        ],
      ),
    );
    if (url == null) return button;
    final resolvedUri = PortfolioData.resolveSiteUri(url);
    final isExternal =
        resolvedUri.scheme == 'http' || resolvedUri.scheme == 'https';
    return Link(
      uri: resolvedUri,
      target: isExternal && !url.startsWith('resume')
          ? LinkTarget.blank
          : LinkTarget.self,
      builder: (context, followLink) => TextButton(
        onPressed: followLink ?? action,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
          foregroundColor: _lime,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(text, style: _type(12, color: _lime)),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.north_east, size: 14),
          ],
        ),
      ),
    );
  }

  void _gallery(ProjectModel project) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: _panel,
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.title,
                        style: _type(26, weight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close app details',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  project.description,
                  style: _type(14, color: _muted, height: 1.7),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 390,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: project.screenshotAssets.length,
                    separatorBuilder: (_, index) => const SizedBox(width: 18),
                    itemBuilder: (_, index) => _Phone(
                      asset: project.screenshotAssets[index],
                      height: 390,
                      semanticLabel: '${project.title} screenshot ${index + 1}',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                for (final feature in project.keyFeatures)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('↗  $feature', style: _type(14)),
                  ),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    if (project.playStoreUrl != null)
                      Link(
                        uri: Uri.parse(project.playStoreUrl!),
                        target: LinkTarget.blank,
                        builder: (context, followLink) => _Action(
                          'Google Play',
                          onTap:
                              followLink ?? () => _open(project.playStoreUrl!),
                          primary: true,
                        ),
                      ),
                    if (project.appStoreUrl != null)
                      Link(
                        uri: Uri.parse(project.appStoreUrl!),
                        target: LinkTarget.blank,
                        builder: (context, followLink) => _Action(
                          'App Store',
                          onTap:
                              followLink ?? () => _open(project.appStoreUrl!),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _about(bool mobile) {
    final portrait = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: mobile ? 350 : 430,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              PortfolioData.portraitAsset,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -.6),
              semanticLabel:
                  'Portrait of Sudhanshu Singh, Flutter developer based in Mumbai, India',
              cacheWidth: (560 * MediaQuery.devicePixelRatioOf(context))
                  .ceil()
                  .clamp(320, 1200),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xDD101110)],
                  stops: [.5, 1],
                ),
              ),
            ),
            Positioned(
              bottom: 24,
              left: 24,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sudhanshu Singh',
                    style: _type(24, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  _label('DEVELOPER. BUILDER. ALWAYS LEARNING.', color: _white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('02 / THE PERSON BEHIND THE PIXELS', color: _lime),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: Text(
            'A builder’s mindset.\nAn eye for the details.',
            style: _type(
              mobile ? 37 : 49,
              weight: FontWeight.w500,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(PortfolioData.aboutStatement, style: _type(17, height: 1.7)),
        const SizedBox(height: 16),
        Text(
          'From community platforms to daily delivery operations, I enjoy making complex workflows feel simple. My work brings together thoughtful interfaces, reliable APIs, and maintainable Flutter code.',
          style: _type(14, color: _muted, height: 1.8),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tech in [
              'Flutter',
              'Dart',
              'Firebase',
              'Supabase',
              'REST APIs',
              'Bloc',
              'Provider',
              'Hive',
              'SQLite',
              'Git',
              'Figma',
            ])
              _Pill(tech),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Action(
              'View my profile',
              onTap: () => ResumeModal.show(context),
              icon: Icons.north_east,
            ),
            _textLink(
              'Open résumé',
              () => _open(PortfolioData.resumeUrl),
              url: PortfolioData.resumeUrl,
            ),
          ],
        ),
      ],
    );
    return mobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [copy, const SizedBox(height: 28), portrait],
          )
        : Row(
            children: [
              Expanded(flex: 4, child: portrait),
              const SizedBox(width: 65),
              Expanded(flex: 6, child: copy),
            ],
          );
  }

  Widget _experience(bool mobile) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('03', 'THE JOURNEY', 'Learning by shipping.', mobile),
      for (final experience in PortfolioData.experiences)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: _line)),
          ),
          child: Flex(
            direction: mobile ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: mobile ? null : 250,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label(
                      experience.status,
                      color: experience.status == 'CURRENT' ? _lime : _muted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      experience.company,
                      style: _type(23, weight: FontWeight.w500),
                    ),
                    const SizedBox(height: 7),
                    _label(experience.location.toUpperCase()),
                  ],
                ),
              ),
              if (mobile) const SizedBox(height: 20),
              Flexible(
                flex: mobile ? 0 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      experience.role,
                      style: _type(19, weight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      experience.summary,
                      style: _type(14, color: _muted, height: 1.8),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tech in experience.technologies) _Pill(tech),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _openSource(bool mobile) => Container(
    padding: EdgeInsets.all(mobile ? 24 : 36),
    decoration: BoxDecoration(
      color: _panel,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('04 / OUT IN THE OPEN', color: _lime),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Always building something.',
                  style: _type(mobile ? 29 : 38, weight: FontWeight.w500),
                ),
              ),
            ),
            if (!mobile)
              _textLink(
                'All repositories',
                () => _open(PortfolioData.githubUrl),
                url: PortfolioData.githubUrl,
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Experiments, side projects, and the code behind the learning.',
          style: _type(14, color: _muted),
        ),
        const SizedBox(height: 24),
        for (final repo in PortfolioData.githubRepos.take(3))
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: _line)),
            ),
            child: Link(
              uri: Uri.parse(repo.url),
              target: LinkTarget.blank,
              builder: (context, followLink) => ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                onTap: followLink ?? () => _open(repo.url),
                leading: const Icon(Icons.code, color: _lime, size: 22),
                title: Semantics(
                  header: true,
                  child: Text(
                    repo.name.replaceAll(
                      'Flutter---Offline-Database--Sqlite',
                      'Offline Database · SQLite',
                    ),
                    style: _type(16),
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    repo.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _type(12, color: _muted, height: 1.6),
                  ),
                ),
                trailing: const Icon(Icons.north_east, size: 18, color: _muted),
              ),
            ),
          ),
        if (mobile)
          _textLink(
            'All repositories',
            () => _open(PortfolioData.githubUrl),
            url: PortfolioData.githubUrl,
          ),
      ],
    ),
  );

  Widget _contact(bool mobile) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(mobile ? 26 : 55),
    decoration: BoxDecoration(
      color: _lime,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('05 / HAVE SOMETHING IN MIND?', color: _ink),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          child: Text(
            'Let’s make\nsomething matter.',
            style: _type(
              mobile ? 43 : 76,
              color: _ink,
              weight: FontWeight.w600,
              height: 1.03,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'A new product, an ambitious idea, or just a hello.\nMy inbox is open.',
          style: _type(15, color: _ink, height: 1.7),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Link(
              uri: Uri.parse('mailto:${PortfolioData.email}'),
              target: LinkTarget.self,
              builder: (context, followLink) => FilledButton(
                onPressed:
                    followLink ?? () => _open('mailto:${PortfolioData.email}'),
                style: FilledButton.styleFrom(
                  backgroundColor: _ink,
                  foregroundColor: _white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 20,
                  ),
                ),
                child: const Text('Say hello  ↗'),
              ),
            ),
            IconButton(
              tooltip: 'Copy email address',
              onPressed: () async {
                await Clipboard.setData(
                  const ClipboardData(text: PortfolioData.email),
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Email address copied')),
                  );
                }
              },
              icon: const Icon(Icons.copy_outlined, color: _ink, size: 19),
            ),
            Text(
              PortfolioData.email,
              style: _type(mobile ? 12 : 15, color: _ink),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _footer(bool mobile) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 34),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 16,
        spacing: 32,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _label('© ${DateTime.now().year} SUDHANSHU SINGH'),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _textLink(
                'GitHub',
                () => _open(PortfolioData.githubUrl),
                url: PortfolioData.githubUrl,
              ),
              _textLink(
                'LinkedIn',
                () => _open(PortfolioData.linkedinUrl),
                url: PortfolioData.linkedinUrl,
              ),
              _textLink(
                'Instagram',
                () => _open(PortfolioData.instagramUrl),
                url: PortfolioData.instagramUrl,
              ),
              _textLink(
                'X',
                () => _open(PortfolioData.twitterUrl),
                url: PortfolioData.twitterUrl,
              ),
              _textLink(
                'Résumé',
                () => _open(PortfolioData.resumeUrl),
                url: PortfolioData.resumeUrl,
              ),
              IconButton(
                tooltip: 'Back to top',
                onPressed: () => _go(0),
                icon: const Icon(Icons.north, color: _muted, size: 18),
              ),
            ],
          ),
          _label('CRAFTED WITH FLUTTER'),
        ],
      ),
    ),
  );
}

class _AppOrbit extends StatefulWidget {
  const _AppOrbit();
  @override
  State<_AppOrbit> createState() => _AppOrbitState();
}

class _AppOrbitState extends State<_AppOrbit>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _animation;
  final _pointer = ValueNotifier<Offset>(Offset.zero);
  ScrollPosition? _position;
  bool _visible = false;
  bool _foreground = true;
  bool _reducedMotion = false;
  int _app = 0;
  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _position?.removeListener(_updateVisibility);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_updateVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateVisibility();
    });
    _syncMotion();
  }

  void _updateVisibility() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final visible =
        top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
    if (_visible != visible) {
      _visible = visible;
      _syncMotion();
    }
  }

  void _syncMotion() {
    if (!_reducedMotion && _visible && _foreground) {
      if (!_animation.isAnimating) _animation.repeat(reverse: true);
    } else {
      _animation.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncMotion();
  }

  @override
  void dispose() {
    _animation.dispose();
    _pointer.dispose();
    _position?.removeListener(_updateVisibility);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = width < 360 ? 390.0 : 470.0;
      final project = PortfolioData.publishedProjects[_app];
      return MouseRegion(
        onHover: (event) {
          if (!MediaQuery.disableAnimationsOf(context)) {
            _pointer.value = Offset(
              (event.localPosition.dx / width - .5) * 10,
              (event.localPosition.dy / height - .5) * 10,
            );
          }
        },
        onExit: (_) => _pointer.value = Offset.zero,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _OrbitPainter(_animation)),
                ),
              ),
              Container(
                width: width * .85,
                height: width * .85,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x284B6321), Color(0x00101110)],
                  ),
                ),
              ),
              Positioned(
                top: 18,
                right: 8,
                child: _label('BUILT TO FEEL NATIVE'),
              ),
              AnimatedBuilder(
                animation: Listenable.merge([_animation, _pointer]),
                builder: (_, child) => Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, .0015)
                    ..translateByDouble(
                      _pointer.value.dx,
                      math.sin(_animation.value * math.pi * 2) * 9 +
                          _pointer.value.dy,
                      0,
                      1,
                    )
                    ..rotateX(-_pointer.value.dy * .008)
                    ..rotateY(_pointer.value.dx * .008)
                    ..rotateZ(-.09),
                  child: child,
                ),
                child: RepaintBoundary(
                  child: AnimatedSwitcher(
                    duration: _reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 450),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween(begin: .92, end: 1.0).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _Phone(
                      key: ValueKey(_app),
                      asset: project.screenshotAssets.first,
                      height: height - 75,
                      semanticLabel: '${project.title} preview screenshot',
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: height * .21,
                child: _floatingCard(
                  const Icon(
                    Icons.flutter_dash,
                    size: 27,
                    color: Color(0xFF65D3F4),
                  ),
                  'Flutter',
                  'One codebase. Both platforms.',
                ),
              ),
              Positioned(
                right: 0,
                bottom: 73,
                child: _floatingCard(
                  const Icon(
                    Icons.check_circle_outline,
                    size: 24,
                    color: _lime,
                  ),
                  'Shipped, not just designed.',
                  'Live on Google Play',
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 2; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: TextButton(
                            onPressed: () => setState(() => _app = i),
                            style: TextButton.styleFrom(
                              foregroundColor: _app == i ? _lime : _muted,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: _app == i ? _lime : _muted,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    i == 0 ? 'StartupVapi' : 'Bhajan & Kirtan',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _floatingCard(Widget icon, String title, String subtitle) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xF520231E),
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 25,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _type(11, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(subtitle, style: _type(9, color: _muted)),
          ],
        ),
      ],
    ),
  );
}

class _OrbitPainter extends CustomPainter {
  final Animation<double> motion;
  _OrbitPainter(this.motion) : super(repaint: motion);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = _line
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    for (final factor in [.55, .78, 1.0]) {
      canvas.drawCircle(center, size.width * .48 * factor, paint);
    }
    final angle = motion.value * math.pi * 2;
    final radius = size.width * .48;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle,
      .65,
      false,
      Paint()
        ..color = _lime.withValues(alpha: .4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      center + Offset(math.cos(angle), math.sin(angle)) * radius,
      4,
      Paint()..color = _lime,
    );
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), paint);
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * .88, size.height * .31),
      4,
      Paint()..color = _lime,
    );
    canvas.drawCircle(
      Offset(size.width * .13, size.height * .70),
      3,
      Paint()..color = _lime.withValues(alpha: .4),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) =>
      oldDelegate.motion != motion;
}

class _Phone extends StatelessWidget {
  final String asset;
  final double height;
  final String semanticLabel;
  const _Phone({
    super.key,
    required this.asset,
    required this.height,
    this.semanticLabel = 'Application screenshot',
  });
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Container(
      height: height,
      width: height * .47,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF090A09),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF555A50), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 35,
            offset: Offset(10, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          semanticLabel: semanticLabel,
          cacheWidth: (height * .47 * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(180, 900),
        ),
      ),
    ),
  );
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: const BoxDecoration(
      color: _lime,
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: Color(0x55D2F832), blurRadius: 9)],
    ),
  );
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill(this.text, {this.color = _muted});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: _ink.withValues(alpha: .5),
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: _line),
    ),
    child: Text(text, style: _type(10, color: color)),
  );
}

class _Action extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool compact;
  final IconData icon;
  const _Action(
    this.label, {
    required this.onTap,
    this.primary = false,
    this.compact = false,
    this.icon = Icons.north_east,
  });
  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final primary = widget.primary;
    final compact = widget.compact;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _hovered ? 1 : 0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        builder: (_, value, child) =>
            Transform.translate(offset: Offset(0, -3 * value), child: child),
        child: OutlinedButton(
          onPressed: widget.onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: primary ? _lime : Colors.transparent,
            foregroundColor: primary ? _ink : _white,
            side: BorderSide(color: primary || _hovered ? _lime : _line),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 18 : 22,
              vertical: compact ? 16 : 21,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: _type(
                  13,
                  color: primary ? _ink : _white,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              AnimatedRotation(
                turns: _hovered ? -.06 : 0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                child: Icon(widget.icon, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverPanel extends StatefulWidget {
  final Widget child;
  const _HoverPanel({required this.child});
  @override
  State<_HoverPanel> createState() => _HoverPanelState();
}

class _HoverPanelState extends State<_HoverPanel> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: _hovered ? -5 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      builder: (_, value, child) =>
          Transform.translate(offset: Offset(0, value), child: child),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _hovered ? const Color(0xFF74813C) : _line),
          boxShadow: [
            BoxShadow(
              color: _hovered ? const Color(0x22000000) : Colors.transparent,
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: widget.child,
      ),
    ),
  );
}

/// A one-shot reveal. Scroll listeners detach after entry; the child is cached
/// by AnimatedBuilder rather than rebuilt on each animation frame.
class _Reveal extends StatefulWidget {
  final Widget child;
  final double delay;
  const _Reveal({required this.child, this.delay = 0});
  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  ScrollPosition? _position;
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    if (MediaQuery.disableAnimationsOf(context)) {
      _entered = true;
      _controller.value = 1;
    } else if (!_entered) {
      _position = Scrollable.maybeOf(context)?.position;
      _position?.addListener(_check);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _check();
      });
    }
  }

  void _check() {
    if (_entered || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height - 35 &&
        top + box.size.height > 0) {
      _entered = true;
      _position?.removeListener(_check);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, child) {
      final value = Interval(
        widget.delay,
        1,
        curve: Curves.easeOutCubic,
      ).transform(_controller.value);
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: child,
        ),
      );
    },
    child: RepaintBoundary(child: widget.child),
  );
}

class _HeroFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0x125A8734), Color(0x00101110)],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * .7, size.height * .4),
              radius: size.width * .55,
            ),
          );
    canvas.drawRect(Offset.zero & size, glow);
    final paint = Paint()..color = const Color(0x125F6854);
    for (double x = 5; x < size.width; x += 26) {
      for (double y = 5; y < size.height; y += 26) {
        canvas.drawCircle(Offset(x, y), .65, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
