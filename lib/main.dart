import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/app/shineon_app.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SessionStore.load();
  final session = AppSession(
    hasCompletedOnboarding: store.hasCompletedOnboarding,
    store: store,
  );
  await session.restoreSession();
  runApp(ShineOnApp(session: session));
}
