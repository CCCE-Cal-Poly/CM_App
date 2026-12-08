import 'package:ccce_application/common/collections/calevent.dart';
import 'package:ccce_application/common/collections/club.dart';
import 'package:ccce_application/common/features/home_screen.dart';
import 'package:ccce_application/common/providers/app_state.dart';
import 'package:ccce_application/common/providers/event_provider.dart';
import 'package:ccce_application/common/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _FakeEventProvider extends EventProvider {
  final List<CalEvent> events = [];
  bool loaded = false;

  @override
  List<CalEvent> get allEvents => events;

  @override
  bool get isLoaded => loaded;

  @override
  Future<void> fetchAllEvents() async {}

  @override
  void startRealtimeListening() {}
}

class _FakeAppState extends ChangeNotifier implements AppState {
  @override
  Set<String>? checkedInEventIds = {};

  @override
  Set<Club>? joinedClubs = {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('shows events loaded after the home screen mounts',
      (tester) async {
    final eventProvider = _FakeEventProvider();
    addTearDown(eventProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<EventProvider>.value(value: eventProvider),
          ChangeNotifierProvider<AppState>.value(value: _FakeAppState()),
          ChangeNotifierProvider<UserProvider>(create: (_) => UserProvider()),
        ],
        child: MaterialApp(
          home: HomeScreen(scaffoldKey: GlobalKey<ScaffoldState>()),
        ),
      ),
    );

    expect(find.text('Provider-loaded event'), findsNothing);

    final now = DateTime.now();
    eventProvider.events.add(
      CalEvent(
        id: 'provider-loaded-event',
        eventName: 'Provider-loaded event',
        startTime: DateTime(now.year, now.month, now.day, 10),
        endTime: DateTime(now.year, now.month, now.day, 11),
        eventLocation: 'Building 1',
        eventType: 'infoSession',
      ),
    );
    eventProvider.loaded = true;
    eventProvider.notifyListeners();
    await tester.pumpAndSettle();

    expect(find.text('Provider-loaded event'), findsOneWidget);
  });
}
