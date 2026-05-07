import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_app/main.dart';
import 'package:sakina_app/services/api_client.dart';

void main() {
  testWidgets('App renders splash screen on launch', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 3200);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final apiClient = ApiClient();
    await apiClient.init();

    await tester.pumpWidget(SakinaApp(apiClient: apiClient));
    await tester.pump();

    expect(find.text('SAKINA AI'), findsOneWidget);
  });
}
