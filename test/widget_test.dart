import 'package:flutter_test/flutter_test.dart';
import 'package:score_ghost/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ScoreGhostApp());
    expect(find.text('SCORE GHOST'), findsOneWidget);
    expect(find.text('START GAME'), findsOneWidget);
  });
}
