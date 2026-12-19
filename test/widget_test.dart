import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillswap/main.dart';

void main() {
  testWidgets('SkillSwap Login Screen Loads Test', (WidgetTester tester) async {
    // 1. Build our SkillSwap app inside the test environment.
    // We wrap it in a ProviderScope because our app uses Riverpod for state management.
    await tester.pumpWidget(
      const ProviderScope(
        child: SkillSwapApp(),
      ),
    );

    // 2. Verify that the Login Screen elements are actually showing up.
    // It looks for the AppBar title "SkillSwap Login"
    expect(find.text('SkillSwap Login'), findsOneWidget);

    // 3. Verify that the Input fields exist on the screen
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    // 4. Verify that our interaction buttons are present
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
  });
}