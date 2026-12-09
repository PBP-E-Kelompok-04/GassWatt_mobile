import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/widgets/header.dart';

void main() {
  testWidgets('PageHeader fits narrow screens without duplicate auth actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(258, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const PageHeader(),
          ),
        ),
      ),
    );

    expect(find.text('GassWatt'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! Image) return false;
        final image = widget.image;
        return image is AssetImage &&
            image.assetName == 'assets/images/logo.png';
      }),
      findsOneWidget,
    );
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Sign up'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PageHeader shows account details when signed in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PageHeader(userName: 'Ayu', userEmail: 'ayu@example.com'),
        ),
      ),
    );

    expect(find.text('Ayu'), findsOneWidget);
    expect(find.text('ayu@example.com'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Sign up'), findsNothing);
  });
}
