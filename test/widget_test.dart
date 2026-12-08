import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/main.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    final auth = AuthState(ApiClient());
    await tester.pumpWidget(MyApp(auth: auth));
    await tester.pumpAndSettle();

    expect(find.text('GassWatt'), findsWidgets);
  });
}