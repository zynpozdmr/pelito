import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pelito/main.dart';

void main() {
  testWidgets('Splash shows the brand, then opens Login', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const PelitoApp());
    expect(find.text('Pelito'), findsOneWidget);
    expect(find.text('Find your little joy'), findsOneWidget);

    // Let the 2.5 s splash animation finish and the page transition run.
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
