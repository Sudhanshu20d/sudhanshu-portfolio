import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudhanshu_portfolio/core/constants/portfolio_data.dart';
import 'package:sudhanshu_portfolio/main.dart';

void main() {
  test('Portfolio data verification test', () {
    expect(PortfolioData.name, 'Sudhanshu Singh');
    expect(PortfolioData.monogram, 'SD');
    expect(PortfolioData.company, 'RND Technosoft');
    expect(PortfolioData.publishedProjects.length, 2);
    expect(PortfolioData.privateProjects.length, 2);
    expect(PortfolioData.githubRepos.length, 5);

    final vapiProject = PortfolioData.publishedProjects.firstWhere(
      (p) => p.id == 'vapi-startup-community',
    );
    expect(
      vapiProject.playStoreUrl,
      'https://play.google.com/store/apps/details?id=com.app.mycitycommunity&pcampaignid=web_share',
    );
    expect(
      vapiProject.appStoreUrl,
      'https://apps.apple.com/us/app/vapi-startup-community/id6759277348',
    );

    final bhajanProject = PortfolioData.publishedProjects.firstWhere(
      (p) => p.id == 'bhajan-kirtan',
    );
    expect(bhajanProject.playStoreUrl, isNotNull);
    expect(bhajanProject.appStoreUrl, isNull);

    final resumeUri = PortfolioData.resolveSiteUri(PortfolioData.resumeUrl);
    expect(resumeUri.hasScheme, isTrue);
    expect(resumeUri.path, endsWith('/resume.html'));
    final resumePdfUri = PortfolioData.resolveSiteUri(
      PortfolioData.resumePdfUrl,
    );
    expect(resumePdfUri.hasScheme, isTrue);
    expect(resumePdfUri.path, endsWith('/resume.pdf'));
    expect(
      PortfolioData.resolveSiteUri('mailto:${PortfolioData.email}').scheme,
      'mailto',
    );
  });

  const viewports = [
    Size(320, 700),
    Size(360, 780),
    Size(375, 812),
    Size(390, 844),
    Size(768, 1024),
    Size(800, 900),
    Size(960, 900),
    Size(1280, 800),
    Size(1440, 900),
  ];

  for (final vp in viewports) {
    testWidgets(
      'Renders without overflow at ${vp.width.toInt()}x${vp.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final caught = <FlutterErrorDetails>[];
        final oldOnError = FlutterError.onError;
        FlutterError.onError = (details) {
          caught.add(details);
        };

        await tester.pumpWidget(const PortfolioApp());
        await tester.pump(const Duration(milliseconds: 500));

        FlutterError.onError = oldOnError;
        expect(caught.map((e) => e.toString()).join('\n'), isEmpty);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('SUDHANSHU'), findsWidgets);
        expect(find.text('SD'), findsOneWidget);
        expect(find.text('s.'), findsNothing);
      },
    );
  }

  testWidgets('Project filters and app gallery work', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 500));
    await Scrollable.ensureVisible(
      tester.element(find.text('Private work')),
      alignment: .3,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.tap(find.text('Private work'));
    await tester.pump();
    expect(find.text('StartupVapi Community'), findsNothing);
    expect(find.text('Saifee Milk Driver App'), findsOneWidget);
    await tester.tap(find.text('Published apps'));
    await tester.pump();
    expect(find.text('Saifee Milk Driver App'), findsNothing);
    await Scrollable.ensureVisible(
      tester.element(find.text('Explore app').first),
      alignment: .5,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.tap(find.text('Explore app').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Dialog), findsOneWidget);
    expect(
      find.textContaining('Entrepreneurship & founder networking hub'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close app details'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mobile menu navigates to contact', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Contact'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Say hello  ↗').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduced motion leaves no repeating animation frames', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('SD'), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hero motion stops while outside the viewport', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await Scrollable.ensureVisible(
      tester.element(find.text('05 / HAVE SOMETHING IN MIND?')),
      alignment: .3,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });
}
