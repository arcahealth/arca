import 'package:arca_ui/arca_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Layout & Chrome', () {
    testWidgets('ArcaScaffold with slivers collapses ArcaSliverHeader on scroll', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: ArcaScaffold(
              scrollController: controller,
              slivers: [
                const ArcaSliverHeader(
                  title: 'Health Vault',
                  subtitle: 'On-device encrypted records',
                ),
                SliverList.builder(
                  itemCount: 25,
                  itemBuilder: (_, index) => SizedBox(
                    height: 64.0,
                    child: Text('Item $index'),
                  ),
                ),
              ],
              navigationBar: ArcaNavigationBar(
                selectedIndex: 0,
                onSelected: (_) {},
                items: const [
                  ArcaNavigationItem(
                    label: 'Vault',
                    icon: SizedBox.square(dimension: 20.0),
                  ),
                  ArcaNavigationItem(
                    label: 'Settings',
                    icon: SizedBox.square(dimension: 20.0),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final headerBoxFinder = find
          .descendant(
            of: find.byType(ArcaSliverHeader),
            matching: find.byType(DecoratedBox),
          )
          .first;

      final initialHeaderHeight = tester.getSize(headerBoxFinder).height;
      expect(initialHeaderHeight, greaterThan(100.0));

      controller.jumpTo(300.0);
      await tester.pump();

      final collapsedHeaderHeight = tester.getSize(headerBoxFinder).height;
      expect(collapsedHeaderHeight, lessThan(initialHeaderHeight));
      expect(collapsedHeaderHeight, greaterThanOrEqualTo(56.0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ArcaBottomBar inline renders without surface box', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaBottomBar(
            inline: true,
            leading: ArcaButton(
              label: 'Back',
              variant: .secondary,
              onPressed: () {},
            ),
            trailing: ArcaButton(
              label: 'Continue',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.byType(SafeArea), findsNothing);
    });
  });
}
