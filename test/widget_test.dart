import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:picnic_pairs/main.dart';
import 'package:picnic_pairs/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start screen opens the picnic board', (tester) async {
    SharedPreferences.setMockInitialValues({'picnic.ageGateAnswered': true});
    await tester.pumpWidget(const PicnicPairsApp());
    await tester.pumpAndSettle();

    expect(find.text('Picnic Pairs'), findsOneWidget);
    expect(find.text('Test ad: peek at all cards'), findsNothing);
    await tester.tap(find.text('Start the picnic'));
    await tester.pumpAndSettle();
    expect(find.text('Level one'), findsOneWidget);
    expect(find.text('Moves 0'), findsOneWidget);
    expect(find.text('Test ad: peek at all cards'), findsNothing);
  });

  testWidgets(
    'age gate shows a pre-checked 16+ box and continues when unchecked',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const PicnicPairsApp());
      await tester.pumpAndSettle();

      expect(find.text('I am 16 or older'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Picnic Pairs'), findsNothing);
      final box = tester.widget<CheckboxListTile>(
        find.byKey(const Key('age-16-checkbox')),
      );
      expect(box.value, isTrue);

      await tester.tap(find.byKey(const Key('age-16-checkbox')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('age-16-checkbox')))
            .value,
        isFalse,
      );

      await tester.tap(find.byKey(const Key('age-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Picnic Pairs'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('picnic.ageGateAnswered'), isTrue);
      expect(prefs.getBool('picnic.age16OrOlder'), isFalse);
      expect(await PicnicProgressStore().isSixteenOrOlder(), isFalse);
    },
  );

  testWidgets('age gate records 16 or older when the box stays checked', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PicnicPairsApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('age-continue')));
    await tester.pumpAndSettle();
    expect(find.text('Picnic Pairs'), findsOneWidget);
    expect(await PicnicProgressStore().isSixteenOrOlder(), isTrue);
  });
}
