import 'package:fixit_app/data/repositories/review_repository.dart';
import 'package:fixit_app/features/client/review/widgets/review_bottom_sheet.dart';
import 'package:fixit_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'review_bottom_sheet_test.mocks.dart';

@GenerateMocks([ReviewRepository])
void main() {
  late MockReviewRepository mockReviewRepository;

  setUp(() {
    mockReviewRepository = MockReviewRepository();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: Scaffold(
        body: RepositoryProvider<ReviewRepository>.value(
          value: mockReviewRepository,
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ReviewBottomSheet.show(
                context,
                technicianId: 'tech_123',
                technicianName: 'John Doe',
                bookingId: 'booking_456',
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('should display review bottom sheet components', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget); // Submit button is FilledButton
  });

  testWidgets('should call addReview when submit is pressed', (tester) async {
    when(mockReviewRepository.addReview(
      technicianId: anyNamed('technicianId'),
      bookingId: anyNamed('bookingId'),
      rating: anyNamed('rating'),
      comment: anyNamed('comment'),
    )).thenAnswer((_) async => {});

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Great service!');
    
    // Tap the button using its text, but ensuring case sensitivity is handled.
    // The widget uses .toUpperCase(), so 'SUBMIT REVIEW' is what's displayed.
    await tester.tap(find.text('SUBMIT REVIEW'));
    await tester.pump(); // Start the async operation
    await tester.pump(); // Yield to the addReview future
    await tester.pumpAndSettle(); // Finish animations

    verify(mockReviewRepository.addReview(
      technicianId: 'tech_123',
      bookingId: 'booking_456',
      rating: 5.0,
      comment: 'Great service!',
    )).called(1);
    
    // Bottom sheet should be closed
    expect(find.byType(ReviewBottomSheet), findsNothing);
  });
}
