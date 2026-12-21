import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shopped/features/settings/about_section.dart';
import 'package:shopped/features/guide/guide_page.dart';
import 'package:shopped/features/guide/guide_window.dart';
import 'package:shopped/ui/choice_field.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Shopped',
      packageName: 'shopped',
      version: '1.2.3',
      buildNumber: '42',
      buildSignature: '',
    );
    debugGuideOpensInSeparateWindow = false;
  });

  tearDown(() {
    debugGuideOpensInSeparateWindow = null;
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'wide guide layout is desktop, including half screen, and landscape tablet',
    () {
      expect(
        guideUsesWideLayout(
          size: const Size(1280, 800),
          platform: TargetPlatform.windows,
        ),
        isTrue,
      );
      expect(
        guideUsesWideLayout(
          size: const Size(960, 1080),
          platform: TargetPlatform.windows,
        ),
        isTrue,
      );
      expect(
        guideUsesWideLayout(
          size: const Size(1024, 768),
          platform: TargetPlatform.android,
        ),
        isTrue,
      );
      expect(
        guideUsesWideLayout(
          size: const Size(768, 1024),
          platform: TargetPlatform.iOS,
        ),
        isFalse,
      );
      expect(
        guideUsesWideLayout(
          size: const Size(390, 844),
          platform: TargetPlatform.android,
        ),
        isFalse,
      );
      expect(
        guideShowsSideNav(
          size: const Size(1280, 800),
          platform: TargetPlatform.windows,
        ),
        isTrue,
      );
      expect(
        guideShowsSideNav(
          size: const Size(640, 800),
          platform: TargetPlatform.windows,
        ),
        isFalse,
      );
      expect(
        guideShotDisplayWidth(declaredWidth: 280, availableWidth: 680),
        280,
      );
      expect(
        guideShotDisplayWidth(declaredWidth: 720, availableWidth: 350),
        350,
      );
    },
  );

  test('desktop User guide opens in a separate window', () {
    debugGuideOpensInSeparateWindow = null;
    expect(guideOpensInSeparateWindow(TargetPlatform.windows), isTrue);
    expect(guideOpensInSeparateWindow(TargetPlatform.macOS), isTrue);
    expect(guideOpensInSeparateWindow(TargetPlatform.linux), isTrue);
    expect(guideOpensInSeparateWindow(TargetPlatform.android), isFalse);
    expect(guideOpensInSeparateWindow(TargetPlatform.iOS), isFalse);
    expect(isShoppedGuideWindow('guide'), isTrue);
    expect(isShoppedGuideWindow(''), isFalse);
  });

  testWidgets(
    'in-app guide jumps on a phone and stays readable on wide windows',
    (tester) async {
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        tester.view.reset();
      });

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 48);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: AboutSection())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('User guide'));
      await _waitForGuide(tester);
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Using Shopped'), findsOneWidget);
      expect(find.text('On this page'), findsOneWidget);
      expect(find.textContaining('The app is named'), findsOneWidget);
      expect(find.byType(GuidePage), findsOneWidget);
      expect(find.byKey(guideSideNavKey), findsNothing);
      expect(find.byKey(guideBackToTopKey), findsNothing);
      expect(find.text('Back to top'), findsNothing);

      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.byType(ChoiceField<String>), findsOneWidget);
      await tester.tap(find.byType(ChoiceField<String>));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.widgetWithText(MenuItemButton, 'Recipes'));
      await tester.pumpAndSettle();
      final guideScroll = tester
          .widget<SingleChildScrollView>(
            find.descendant(
              of: find.byType(GuidePage),
              matching: find.byType(SingleChildScrollView),
            ),
          )
          .controller!;
      expect(guideScroll.offset, greaterThan(0));
      expect(tester.getTopLeft(find.text('Recipes').last).dy, lessThan(844));
      expect(find.byKey(guideBackToTopKey), findsOneWidget);
      expect(
        tester.getRect(find.byKey(guideBackToTopKey)).bottom,
        lessThanOrEqualTo(844 - 48),
      );
      await tester.tap(find.byKey(guideBackToTopKey));
      await tester.pumpAndSettle();
      expect(guideScroll.offset, 0);
      expect(find.textContaining('The app is named'), findsOneWidget);
      expect(find.byKey(guideBackToTopKey), findsNothing);

      await _closeGuide(tester);
      expect(find.text('User guide'), findsOneWidget);

      await _openGuideAt(
        tester,
        size: const Size(1280, 800),
        platform: TargetPlatform.windows,
      );
      expect(find.byKey(guideSideNavKey), findsOneWidget);
      expect(find.byType(ChoiceField<String>), findsNothing);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.byKey(guideBackToTopKey), findsNothing);
      expect(find.text('Back to top'), findsNothing);
      expect(
        tester.getSize(find.byKey(guideContentKey)).width,
        lessThanOrEqualTo(guideContentMaxWidth),
      );
      expect(
        tester
            .getSize(
              find.byKey(
                const Key('guide-shot-docs/screenshots/pantry-add.png'),
              ),
            )
            .width,
        280,
      );
      await _closeGuide(tester);

      await _openGuideAt(
        tester,
        size: const Size(960, 1080),
        platform: TargetPlatform.windows,
      );
      expect(find.byKey(guideSideNavKey), findsOneWidget);
      expect(
        tester.getSize(find.byKey(guideContentKey)).width,
        lessThanOrEqualTo(guideContentMaxWidth),
      );
      await _closeGuide(tester);

      await _openGuideAt(
        tester,
        size: const Size(1024, 768),
        platform: TargetPlatform.android,
      );
      expect(find.byKey(guideSideNavKey), findsOneWidget);
      expect(
        tester.getSize(find.byKey(guideContentKey)).width,
        lessThanOrEqualTo(guideContentMaxWidth),
      );
      await _closeGuide(tester);

      await _openGuideAt(
        tester,
        size: const Size(768, 1024),
        platform: TargetPlatform.iOS,
      );
      expect(find.byKey(guideSideNavKey), findsNothing);
      expect(find.byType(ChoiceField<String>), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.text('On this page'), findsOneWidget);
      expect(find.byKey(guideBackToTopKey), findsNothing);
      expect(tester.takeException(), isNull);

      debugDefaultTargetPlatformOverride = null;
      tester.view.reset();
    },
  );
}

Future<void> _openGuideAt(
  WidgetTester tester, {
  required Size size,
  required TargetPlatform platform,
}) async {
  debugDefaultTargetPlatformOverride = platform;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: AboutSection())),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('User guide'));
  await _waitForGuide(tester);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _closeGuide(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Close the user guide'));
  await tester.pumpAndSettle();
  expect(find.byType(GuidePage), findsNothing);
}

Future<void> _waitForGuide(WidgetTester tester) async {
  for (var i = 0; i < 80; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (find.textContaining('The app is named').evaluate().isNotEmpty) {
      return;
    }
  }
  fail('The user guide did not load docs/usage.md');
}
