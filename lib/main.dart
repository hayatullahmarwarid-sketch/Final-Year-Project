import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import 'app/app.dart';
import 'data/services/app_service.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final controller = AppController(
    service: MockAppService(),
    liveService: HttpAppService(
      baseUrl: 'https://api.example.com',
      httpClient: http.Client(),
    ),
  );
  await controller.initialize();

  runApp(ShariaDecreesFlutterApp(controller: controller));
}
