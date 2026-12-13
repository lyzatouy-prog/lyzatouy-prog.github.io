import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lyza_portfolio/main.dart';

void main() {
  testWidgets('mobile scrolling and navigation remain responsive', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyPortfolio());
    await tester.pumpAndSettle();

    final title = find.text('HELLO, WELCOME TO MY PORTFOLIO');
    final initialTitleTop = tester.getTopLeft(title).dy;

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(title).dy, lessThan(initialTitleTop));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('About'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );

    final copyright = find.text('© 2026 Toypha Lyza. All rights reserved.');
    await tester.ensureVisible(copyright);
    await tester.pumpAndSettle();
    expect(tester.getCenter(copyright).dx, closeTo(195, 1));
  });

  testWidgets('footer is centered on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyPortfolio());
    await tester.pumpAndSettle();

    final copyright = find.text('© 2026 Toypha Lyza. All rights reserved.');
    await tester.ensureVisible(copyright);
    await tester.pumpAndSettle();

    expect(tester.getCenter(copyright).dx, closeTo(750, 1));
  });

  testWidgets('GitHub and LinkedIn buttons sit in a row', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final launchedUrls = <String>[];

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'canLaunch') return true;
        if (call.method == 'launch' || call.method == 'launchUrl') {
          final args = call.arguments as Map<dynamic, dynamic>;
          launchedUrls.add(args['url'] as String);
          return true;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    for (final size in const [Size(1280, 800), Size(390, 844)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyPortfolio());
      await tester.pumpAndSettle();

      final homeFinder = find.byType(HomeSection);
      final githubFinder = find.descendant(
        of: homeFinder,
        matching: find.text('GitHub'),
      );
      final linkedInFinder = find.descendant(
        of: homeFinder,
        matching: find.text('LinkedIn'),
      );

      expect(githubFinder, findsOneWidget);
      expect(linkedInFinder, findsOneWidget);

      final githubCenter = tester.getCenter(githubFinder);
      final linkedInCenter = tester.getCenter(linkedInFinder);

      expect(linkedInCenter.dy, closeTo(githubCenter.dy, 1));
      expect(linkedInCenter.dx, greaterThan(githubCenter.dx));
    }

    await tester.ensureVisible(find.text('GitHub'));
    await tester.tap(find.text('GitHub'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('LinkedIn'));
    await tester.tap(find.text('LinkedIn'));
    await tester.pumpAndSettle();

    expect(launchedUrls, [
      'https://github.com/lyzatouy-prog',
      'https://www.linkedin.com/in/toypha-lyza-37b619209/',
    ]);
  });

  testWidgets('contact section has an email box that opens a mailto message', (
    tester,
  ) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final launchedUrls = <String>[];

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'canLaunch') return true;
        if (call.method == 'launch' || call.method == 'launchUrl') {
          final args = call.arguments as Map<dynamic, dynamic>;
          launchedUrls.add(args['url'] as String);
          return true;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyPortfolio());
    await tester.pumpAndSettle();

    final contactFinder = find.byType(ContactSection);
    expect(contactFinder, findsOneWidget);
    expect(
      find.descendant(
        of: contactFinder,
        matching: find.text('Send Me an Email'),
      ),
      findsOneWidget,
    );

    final fields = find.descendant(
      of: contactFinder,
      matching: find.byType(TextFormField),
    );
    expect(fields, findsNWidgets(4));

    await tester.enterText(fields.at(0), 'Visitor');
    await tester.enterText(fields.at(1), 'visitor@example.com');
    await tester.enterText(fields.at(2), 'Hello from a visitor');
    await tester.enterText(fields.at(3), 'Great portfolio!');

    final sendButton = find.text('Send Email');
    await tester.ensureVisible(sendButton);
    await tester.pumpAndSettle();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    expect(launchedUrls, hasLength(1));
    final uri = Uri.parse(launchedUrls.single);
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'lyzatouy@gmail.com');
    expect(uri.queryParameters['subject'], 'Hello from a visitor');
    expect(uri.queryParameters['body'], contains('Great portfolio!'));
  });
}
