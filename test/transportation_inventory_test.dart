import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/dashboard/survey/transportation_inventory.dart';
import 'package:gasswatt_mobile/models/transportation.dart';

void main() {
  testWidgets('renders transport entries and forwards card actions', (
    tester,
  ) async {
    var editCalled = false;
    var deleteCalled = false;
    const entry = TransportationSurvey(
      id: 'transport-1',
      transportMode: 'krl_mrt_lrt',
      dailyDistanceKm: 6,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TransportationInventory(
              compact: false,
              entries: const [entry],
              filteredEntries: const [entry],
              selectedMode: null,
              isSaving: false,
              isEntryDialogOpen: false,
              isLoading: false,
              error: null,
              onAdd: () {},
              onModeChanged: (_) {},
              onRetry: () {},
              onEdit: (_) => editCalled = true,
              onDelete: (_) => deleteCalled = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('1 moda transportasi'), findsOneWidget);
    expect(find.text('KRL / MRT / LRT'), findsOneWidget);
    expect(find.text('6 Km'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.tap(find.text('Hapus'));

    expect(editCalled, isTrue);
    expect(deleteCalled, isTrue);
  });
}
