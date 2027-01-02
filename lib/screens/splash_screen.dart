import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/screens/admin_dashboard_screen.dart';
import 'package:shineon_car_wash/screens/login_screen.dart';
import 'package:shineon_car_wash/screens/main_shell.dart';
import 'package:shineon_car_wash/screens/onboarding_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    required this.session,
    this.minimumDisplayDuration = const Duration(milliseconds: 1600),
    super.key,
  });

  final AppSession session;
  final Duration minimumDisplayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _progressController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _slideAnimation;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressController = AnimationController(
      vsync: this,
      duration: widget.minimumDisplayDuration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );
    _slideAnimation = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.1, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
    _progressController.forward();
    _scheduleNavigation();
  }

  Future<void> _scheduleNavigation() async {
    await Future<void>.delayed(widget.minimumDisplayDuration);
    if (!mounted || _hasNavigated) return;
    _navigateToNext();
  }

  void _navigateToNext() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final Widget destination = _resolveDestination();
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        pageBuilder: (_, animation, secondaryAnimation) => destination,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Widget _resolveDestination() {
    // Navigation is driven by persisted session state:
    // 1) New users see onboarding first.
    // 2) Returning users who aren't signed in go to sign-in.
    // 3) Authenticated users go straight to the app shell.
    if (!widget.session.hasCompletedOnboarding) {
      return OnboardingScreen(session: widget.session);
    }
    if (!widget.session.isAuthenticated) {
      return LoginScreen(session: widget.session);
    }
    if (widget.session.currentUser?.isAdmin == true) {
      return AdminDashboardScreen(session: widget.session);
    }
    return MainShell(session: widget.session);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.royalHero),
        child: Stack(
          children: [
            const Positioned(
              top: -80,
              right: -40,
              child: _DecorCircle(size: 220, opacity: 0.06),
            ),
            const Positioned(
              bottom: -60,
              left: -30,
              child: _DecorCircle(size: 180, opacity: 0.05),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      AnimatedBuilder(
                        animation: _entranceController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeAnimation.value,
                            child: Transform.translate(
                              offset: Offset(0, _slideAnimation.value),
                              child: Transform.scale(
                                scale: _scaleAnimation.value,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo mark
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.silver.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.panel + 4,
                                ),
                                border: Border.all(
                                  color: AppColors.silver.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 28,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: const AppIconTile(
                                icon: Icons.local_car_wash_rounded,
                                size: 88,
                                iconSize: AppIconSizes.xxl,
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.royalBlue,
                                borderRadius: AppRadius.panel,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(
                              'ShineOn',
                              style: textTheme.displayLarge?.copyWith(
                                color: Colors.white,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'CAR WASH',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.silverLight,
                                letterSpacing: 3.6,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Doorstep shine, on your schedule.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.silverLight.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      // Smooth loading indicator
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, _) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 168,
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                  child: LinearProgressIndicator(
                                    value: _progressController.value,
                                    minHeight: 4,
                                    backgroundColor: AppColors.silver
                                        .withValues(alpha: 0.22),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'Preparing your shine…',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.silverLight.withValues(
                                    alpha: 0.85,
                                  ),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'ROYAL CARE • SILVER FINISH',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.silver.withValues(alpha: 0.7),
                          letterSpacing: 2.0,
                          fontSize: 10,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}
