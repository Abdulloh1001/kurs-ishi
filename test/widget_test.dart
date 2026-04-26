import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:my_app/main.dart';

class _FakeNotificationRepository implements NotificationRepository {
  @override
  Future<void> init() async {}

  @override
  Future<bool> scheduleMatchReminder(MatchEntity match) async => true;
}

void main() {
  testWidgets('Shows matches home screen title', (WidgetTester tester) async {
    await tester.pumpWidget(
      TicketBookingApp(notificationRepository: _FakeNotificationRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sport Matches'), findsOneWidget);
  });
}
