import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/responsive/adaptive_scaffold.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/l10n/app_localizations.dart';

Widget _buildTestApp({required Widget child}) {
  return MaterialApp(
    locale: const Locale('ar'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Directionality(textDirection: TextDirection.rtl, child: child),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  const bodyKey = ValueKey<String>('adaptive_body');

  group('AdaptiveScaffold breakpoints (RTL)', () {
    testWidgets('hides NavigationRail at width 390', (tester) async {
      _setViewport(tester, const Size(390, 844));

      await tester.pumpWidget(
        _buildTestApp(
          child: const AdaptiveScaffold(
            currentRoute: ScreensName.home,
            body: SizedBox.expand(key: bodyKey),
          ),
        ),
      );

      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(VerticalDivider), findsNothing);
      expect(find.byKey(bodyKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows collapsed NavigationRail on RTL start at width 700', (
      tester,
    ) async {
      _setViewport(tester, const Size(700, 900));

      await tester.pumpWidget(
        _buildTestApp(
          child: const AdaptiveScaffold(
            currentRoute: ScreensName.home,
            body: SizedBox.expand(key: bodyKey),
          ),
        ),
      );

      final railFinder = find.byType(NavigationRail);
      expect(railFinder, findsOneWidget);
      expect(find.byType(VerticalDivider), findsOneWidget);

      final rail = tester.widget<NavigationRail>(railFinder);
      expect(rail.extended, isFalse);
      expect(rail.selectedIndex, 0);

      final railLeft = tester.getTopLeft(railFinder).dx;
      final bodyLeft = tester.getTopLeft(find.byKey(bodyKey)).dx;
      expect(railLeft, greaterThan(bodyLeft));
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows extended NavigationRail on RTL start at width 1024', (
      tester,
    ) async {
      _setViewport(tester, const Size(1024, 768));

      await tester.pumpWidget(
        _buildTestApp(
          child: const AdaptiveScaffold(
            currentRoute: ScreensName.home,
            body: SizedBox.expand(key: bodyKey),
          ),
        ),
      );

      final railFinder = find.byType(NavigationRail);
      expect(railFinder, findsOneWidget);
      expect(find.byType(VerticalDivider), findsOneWidget);

      final rail = tester.widget<NavigationRail>(railFinder);
      expect(rail.extended, isTrue);
      expect(rail.selectedIndex, 0);

      final railLeft = tester.getTopLeft(railFinder).dx;
      final bodyLeft = tester.getTopLeft(find.byKey(bodyKey)).dx;
      expect(railLeft, greaterThan(bodyLeft));
      expect(tester.takeException(), isNull);
    });
  });
}
