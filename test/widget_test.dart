import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_pairs/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start screen opens the picnic board', (tester) async {
    SharedPreferences.setMockInitialValues({});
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
}
