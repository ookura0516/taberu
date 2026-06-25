import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';
Future<void> main() async {
  await integrationDriver(onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? args]) async {
    final dir = Directory('shots_auto'); if (!dir.existsSync()) dir.createSync(recursive: true);
    File('shots_auto/$name.png').writeAsBytesSync(bytes); return true;
  });
}
