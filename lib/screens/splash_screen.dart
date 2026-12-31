import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/screens/main_shell.dart';
import 'package:shineon_car_wash/screens/onboarding_screen.dart';
import 'package:shineon_car_wash/screens/register_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    required this.session,
    this.minimumDisplayDuration = const Duration(milliseconds: 1400),
    super.key,
  });

  final AppSession session;
  final Duration minimumDisplayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _progressAnimation;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );
    _progressAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 1.0, curve: Curves.easeInOut),
    );

    _controller.forward();
    _scheduleNavigation();
  }

  Future<void> _scheduleNavigation() async {
    await Future<void>.delayed(widget.minimumDisplayDuration);
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    final Widget destination;
    if (!widget.session.hasCompletedOnboarding) {
      destination = OnboardingScreen(session: widget.session);
    } else if (!widget.session.isAuthenticated) {
      destination = RegisterScreen(session: widget.session);
    } else {
      destination = MainShell(session: widget.session);
    }

    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.royalHero),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.silver.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.panel + 4),
                              border: Border.all(
                                color: AppColors.silver.withValues(alpha: 0.35),
                              ),
                            ),
                            child: const AppIconTile(
                              icon: Icons.local_car_wash_rounded,
                              size: 84,
                              iconSize: AppIconSizes.xxl,
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.royalBlue,
                              borderRadius: AppRadius.panel,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          Text(
                            'ShineOn',
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  letterSpacing: -0.6,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'CAR WASH',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.silverLight,
                                  letterSpacing: 3.2,
                                  fontSize: 12,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  AnimatedBuilder(
                    animation: _progressAnimation,
                    builder: (context, _) {
                      return SizedBox(
                        width: 160,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: _progressAnimation.value,
                            minHeight: 4,
                            backgroundColor:
                                AppColors.silver.withValues(alpha: 0.25),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.silverLight,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Preparing your shine…',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.silverLight.withValues(alpha: 0.85),
                        ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
