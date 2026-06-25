import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:taberu/main.dart' as app;
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('auto shots', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    int idx = 1;
    Future<void> shot() async { await tester.pumpAndSettle(const Duration(milliseconds: 700)); await binding.takeScreenshot('0${idx}_shot'); idx++; }
    await shot();
    try {
      final nb = find.byType(NavigationBar); final bb = find.byType(BottomNavigationBar);
      if (tester.any(nb)) {
        final d = find.descendant(of: nb, matching: find.byType(NavigationDestination));
        final n = tester.widgetList(d).length;
        for (int i = 1; i < n && idx <= 6; i++) { await tester.tap(d.at(i)); await tester.pumpAndSettle(const Duration(milliseconds: 900)); await shot(); }
      } else if (tester.any(bb)) {
        final ic = find.descendant(of: bb, matching: find.byType(Icon));
        final n = tester.widgetList(ic).length;
        for (int i = 1; i < n && idx <= 6; i++) { await tester.tap(ic.at(i)); await tester.pumpAndSettle(const Duration(milliseconds: 900)); await shot(); }
      }
    } catch (_) {}
  });
}
