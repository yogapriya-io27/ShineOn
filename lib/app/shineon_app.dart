import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/core/theme/app_theme.dart';
import 'package:shineon_car_wash/features/navigation/presentation/main_shell.dart';

class ShineOnApp extends StatelessWidget {
  const ShineOnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShineOn Car Wash',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}
