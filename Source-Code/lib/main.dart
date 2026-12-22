import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/compensation_repository.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await CompensationRepository.create();
  final controller = AppController(repository);
  runApp(CareerSpecificApplicationsApp(controller: controller));
}
