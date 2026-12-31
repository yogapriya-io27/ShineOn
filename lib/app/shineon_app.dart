import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/screens/splash_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';

class ShineOnApp extends StatefulWidget {
  const ShineOnApp({
    this.session,
    super.key,
  });

  final AppSession? session;

  @override
  State<ShineOnApp> createState() => _ShineOnAppState();
}

class _ShineOnAppState extends State<ShineOnApp> {
  late final AppSession _session;

  @override
  void initState() {
    super.initState();
    _session = widget.session ?? AppSession();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShineOn Car Wash',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashScreen(session: _session),
    );
  }
}
