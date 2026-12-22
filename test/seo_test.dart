import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudhanshu_portfolio/core/constants/portfolio_data.dart';
import 'package:sudhanshu_portfolio/core/widgets/accessible_action.dart';
import 'package:sudhanshu_portfolio/main.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  final home = File('web/index.html').readAsStringSync();
  final resume = File('web/resume.html').readAsStringSync();
  const origin = 'https://sudhanshu-flutter-portfolio.web.app/';
  const sections = [
    'hero',
    'apps',
    'projects',
    'about',
    'experience',
    'contact',
  ];

  test('HTML and structured profile follow the published Flutter data', () {
    final json = home
        .split('<script type="application/ld+json">')
        .last
        .split('</script>')
        .first;
    final profile = jsonDecode(json) as Map<String, dynamic>;
    expect(profile['@type'], 'ProfilePage');
    final site = profile['isPartOf'];
    expect(site['@type'], 'WebSite');
    expect(site['name'], PortfolioData.name);
    expect(site['url'], origin);
    final person = profile['mainEntity'] as Map<String, dynamic>;
    expect(person['@type'], 'Person');
    expect(person['name'], PortfolioData.name);
    expect(person['url'], origin);
    expect(person['image'], '${origin}assets/${PortfolioData.portraitAsset}');
    final resumePage = jsonDecode(
      resume
          .split('<script type="application/ld+json">')
          .last
          .split('</script>')
          .first,
    );
    expect(resumePage['url'], '${origin}resume.html');
    expect(resumePage['about']['@id'], person['@id']);
    expect(resumePage['isPartOf']['@id'], site['@id']);
    expect(
      person['address']['addressLocality'],
      PortfolioData.location.split(',').first,
    );
    final socials = [
      PortfolioData.githubUrl,
      PortfolioData.linkedinUrl,
      PortfolioData.instagramUrl,
      PortfolioData.twitterUrl,
    ];
    expect(person['sameAs'], unorderedEquals(socials));
    expect(home, contains('<title>${PortfolioData.pageTitle}</title>'));
    const escape = HtmlEscape(HtmlEscapeMode.attribute);
    for (final url in [
      ...socials,
      'mailto:${PortfolioData.email}',
      'resume.html',
      for (final repo in PortfolioData.githubRepos) repo.url,
      for (final app in PortfolioData.publishedProjects) ...[
        ?app.playStoreUrl,
        ?app.appStoreUrl,
      ],
    ]) {
      expect(home, contains('href="${escape.convert(url)}"'));
    }
    for (final app in PortfolioData.publishedProjects) {
      expect(home, contains('<h3>${escape.convert(app.title)}</h3>'));
    }
    for (final job in PortfolioData.experiences) {
      expect(home, contains(job.company));
      expect(resume, contains(job.company));
    }
  });

  test('Only real HTML pages are canonical sitemap entries', () {
    final sitemap = File('web/sitemap.xml').readAsStringSync();
    for (final (html, path) in [(home, ''), (resume, 'resume.html')]) {
      expect('<h1>'.allMatches(html), hasLength(1));
      expect('rel="canonical"'.allMatches(html), hasLength(1));
      expect(html, contains('rel="canonical" href="$origin$path"'));
      expect(sitemap, contains('<loc>$origin$path</loc>'));
      expect(html, contains('property="og:url" content="$origin$path"'));
      expect(
        html,
        contains('property="og:image" content="${origin}share.png"'),
      );
      expect(
        html,
        contains('name="twitter:image" content="${origin}share.png"'),
      );
    }
    expect(sitemap, isNot(contains('#')));
    expect(resume, contains('href="resume.pdf" download'));
    expect(
      File('web/robots.txt').readAsStringSync(),
      contains('Sitemap: ${origin}sitemap.xml'),
    );
    for (final id in sections) {
      expect(home, contains('id="$id"'));
      expect(home, contains('href="#$id"'));
    }
  });

  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'Flutter has one main heading and linked actions at width $width',
      (tester) async {
        VisibilityDetectorController.instance.updateInterval = Duration.zero;
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const PortfolioApp());
        await tester.pump(const Duration(milliseconds: 500));
        final headings = tester
            .widgetList<Semantics>(find.byType(Semantics))
            .where((s) => s.properties.headingLevel == 1);
        expect(headings.single.properties.label, PortfolioData.pageTitle);
        final links = tester
            .widgetList<AccessibleAction>(find.byType(AccessibleAction))
            .map((a) => a.href)
            .whereType<String>();
        expect(
          links,
          containsAll([
            '#apps',
            'resume.html',
            PortfolioData.githubUrl,
            PortfolioData.linkedinUrl,
            'mailto:${PortfolioData.email}',
            for (final app in PortfolioData.publishedProjects)
              ?app.playStoreUrl,
          ]),
        );
      },
    );
  }
}
