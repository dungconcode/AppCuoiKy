import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/models/ui_models.dart';
import 'package:midnight_checkout/ui/screens/shift_intro_screen.dart';

void main() {
  Widget intro({
    UiLanguage language = UiLanguage.en,
    required VoidCallback onFinish,
    bool enabled = true,
    bool reducedMotion = false,
  }) {
    return MaterialApp(
      home: ShiftIntroScreen(
        language: language,
        enabled: enabled,
        reduceMotion: reducedMotion,
        onFinish: onFinish,
        onBack: () {},
      ),
    );
  }

  testWidgets('English panels advance by tap, with Skip pinned to the header',
      (tester) async {
    int finished = 0;
    await tester.pumpWidget(intro(onFinish: () => finished++));
    final next = find.byKey(const Key('shift_intro_next'));
    final skip = find.byKey(const Key('shift_intro_skip'));
    final initialSkipPosition = tester.getTopRight(skip);
    expect(find.text('>>> Skip'), findsOneWidget);
    expect(find.text('The cost of going home'), findsOneWidget);

    for (final title in ['The flyer', 'Hired on the spot', 'The first shift']) {
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(title), findsOneWidget);
      expect(tester.getTopRight(skip), initialSkipPosition);
      expect(finished, 0);
    }

    await tester.tap(next);
    await tester.tap(skip);
    await tester.pump();
    expect(finished, 1);
  });

  testWidgets('Vietnamese localizes all visible controls and the flyer',
      (tester) async {
    await tester.pumpWidget(
        intro(language: UiLanguage.vi, reducedMotion: true, onFinish: () {}));
    expect(find.text('CA 01 · MỞ ĐẦU'), findsOneWidget);
    expect(find.text('>>> Bỏ qua'), findsOneWidget);
    expect(find.text('Chạm để tiếp tục'), findsOneWidget);
    await tester.tap(find.byKey(const Key('shift_intro_next')));
    await tester.pump();
    expect(find.text('30.000.000 đồng mỗi ngày.'), findsOneWidget);
    expect(find.text('30,000,000 VND per day.'), findsNothing);
  });

  testWidgets('Automatic playback pauses while the intro is obscured',
      (tester) async {
    int finished = 0;
    void finish() => finished++;
    await tester.pumpWidget(intro(onFinish: finish));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpWidget(intro(onFinish: finish, enabled: false));
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('The cost of going home'), findsOneWidget);
    await tester.pumpWidget(intro(onFinish: finish));
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('The flyer'), findsOneWidget);
    expect(finished, 0);
    await tester.tap(find.byKey(const Key('shift_intro_skip')));
    await tester.pump(const Duration(seconds: 15));
    expect(finished, 1);
  });
}
