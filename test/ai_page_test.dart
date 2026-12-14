import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/ai_page.dart';
import 'package:lesson_08_widgets/ai_service.dart';

void main() {
  testWidgets('empty state, then success', (tester) async {
    final ai = FakeAiService(
      answer: 'Visit the Sarawak Museum.',
      delay: const Duration(milliseconds: 50),
    );
    await tester.pumpWidget(MaterialApp(home: AiPage(service: ai)));
    expect(find.text('Ask a question to see the answer here.'), findsOneWidget);

    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Visit the Sarawak Museum.'), findsOneWidget);
    expect(ai.prompts, hasLength(1));
  });

  testWidgets('rate limit shows a friendly error', (tester) async {
    final ai = FakeAiService(error: const RateLimitException());
    await tester.pumpWidget(MaterialApp(home: AiPage(service: ai)));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Too many requests'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('unknown error shows a generic message', (tester) async {
    final ai = FakeAiService(error: StateError('boom'));
    await tester.pumpWidget(MaterialApp(home: AiPage(service: ai)));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('empty prompt is ignored', (tester) async {
    final ai = FakeAiService();
    await tester.pumpWidget(MaterialApp(home: AiPage(service: ai)));
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(ai.prompts, isEmpty);
  });
}
