import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/screens/main_shell.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({required this.session, super.key});

  final AppSession session;

  void _finish(BuildContext context, {bool signIn = false}) {
    session.completeOnboarding();
    if (signIn) {
      session.signIn();
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPage(
        maxWidth: 560,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            const AppIconTile(
              icon: Icons.auto_awesome_rounded,
              size: 88,
              iconSize: AppIconSizes.xxl,
              backgroundColor: AppColors.silverLight,
              foregroundColor: AppColors.royalBlue,
              borderRadius: AppRadius.panel,
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppBadge(
              label: 'WELCOME TO SHINEON',
              backgroundColor: AppColors.silverLight,
              foregroundColor: AppColors.royalBlue,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'A cleaner ride, on your schedule.',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Pick a wash package, choose your time slot, and roll out shining.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.steel,
                  ),
              textAlign: TextAlign.center,
            ),
            const Spacer(flex: 2),
            AppButton(
              label: 'Get started',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => _finish(context, signIn: true),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Continue as guest',
              variant: AppButtonVariant.outline,
              onPressed: () => _finish(context),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
