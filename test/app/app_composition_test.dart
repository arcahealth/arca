import 'package:arca/app/app.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('ArcaApp Composition Root Integration', () {
    testWidgets(
      'ArcaApp displays splash text on initial frame and transitions to router',
      (tester) async {
        final testRouter = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Text('Router Active'),
            ),
          ],
        );

        await tester.pumpWidget(
          ArcaApp(
            wires: [Wire<String>(() => 'ready')],
            routerConfig: testRouter,
          ),
        );

        expect(find.text('Arca'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('Router Active'), findsOneWidget);
      },
    );

    testWidgets(
      'ArcaApp displays error text when circuit compilation fails',
      (tester) async {
        final failingWire = AsyncWire<String>(
          () async => throw StateError('disk corruption'),
        );
        final testRouter = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Text('Router Active'),
            ),
          ],
        );

        await tester.pumpWidget(
          ArcaApp(
            wires: [failingWire],
            routerConfig: testRouter,
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('Failed to build vault'), findsOneWidget);
      },
    );
  });
}
