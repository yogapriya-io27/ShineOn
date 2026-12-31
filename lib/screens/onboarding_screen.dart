import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/screens/main_shell.dart';
import 'package:shineon_car_wash/screens/register_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.session, super.key});

  final AppSession session;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isCompleting = false;

  static const _pages = [
    _OnboardingPageData(
      badge: 'DOORSTEP SERVICE',
      title: 'Car wash at your\ndoorstep.',
      description:
          'Skip the queue and waiting room. Our trained ShineOn crew brings everything straight to your home or office.',
      primaryIcon: Icons.local_car_wash_rounded,
      accentIcon: Icons.location_on_rounded,
      secondaryIcon: Icons.auto_awesome_rounded,
    ),
    _OnboardingPageData(
      badge: 'ECO-FRIENDLY CARE',
      title: 'Spotless finish,\ngentle on water.',
      description:
          'We use low-water microfiber techniques and biodegradable shampoos that leave your paint glowing and protected.',
      primaryIcon: Icons.water_drop_rounded,
      accentIcon: Icons.eco_rounded,
      secondaryIcon: Icons.shield_outlined,
    ),
    _OnboardingPageData(
      badge: 'QUICK BOOKING',
      title: 'Book your shine\nin seconds.',
      description:
          'Pick a package, choose a time slot that fits your day, and track your appointment right from the app.',
      primaryIcon: Icons.calendar_month_rounded,
      accentIcon: Icons.check_circle_rounded,
      secondaryIcon: Icons.directions_car_filled_rounded,
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  void _goToNext() {
    if (_isLastPage) {
      _completeOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  void _completeOnboarding() {
    if (_isCompleting) return;
    _isCompleting = true;
    widget.session.completeOnboarding();
    final destination = widget.session.isAuthenticated
        ? MainShell(session: widget.session)
        : RegisterScreen(session: widget.session);
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        pageBuilder: (_, animation, secondaryAnimation) => destination,
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPage(
        maxWidth: 640,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            children: [
              // Top bar with Skip option
              Row(
                children: [
                  const AppIconTile(
                    icon: Icons.local_car_wash_rounded,
                    size: 36,
                    iconSize: AppIconSizes.sm,
                    backgroundColor: AppColors.royalBlue,
                    foregroundColor: Colors.white,
                    borderRadius: AppRadius.control,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'ShineOn',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  if (!_isLastPage)
                    TextButton(
                      onPressed: _completeOnboarding,
                      child: const Text('Skip'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Smooth swipeable pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) => _OnboardingSlide(
                    data: _pages[index],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Animated Royal Blue & Silver page indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.royalBlue : AppColors.silver,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xxl),
              // Primary action: Next or Get Started
              AppButton(
                label: _isLastPage ? 'Get started' : 'Next',
                icon: _isLastPage
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _goToNext,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.badge,
    required this.title,
    required this.description,
    required this.primaryIcon,
    required this.accentIcon,
    required this.secondaryIcon,
  });

  final String badge;
  final String title;
  final String description;
  final IconData primaryIcon;
  final IconData accentIcon;
  final IconData secondaryIcon;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _IllustrationCard(
            primaryIcon: data.primaryIcon,
            accentIcon: data.accentIcon,
            secondaryIcon: data.secondaryIcon,
          ),
          const SizedBox(height: AppSpacing.section),
          AppBadge(
            label: data.badge,
            backgroundColor: AppColors.silverLight,
            foregroundColor: AppColors.royalBlue,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            data.title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              data.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.steel,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationCard extends StatelessWidget {
  const _IllustrationCard({
    required this.primaryIcon,
    required this.accentIcon,
    required this.secondaryIcon,
  });

  final IconData primaryIcon;
  final IconData accentIcon;
  final IconData secondaryIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 220,
      decoration: BoxDecoration(
        gradient: AppGradients.royalHero,
        borderRadius: BorderRadius.circular(AppRadius.panel + 8),
        boxShadow: AppShadows.hero,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative silver rings
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.silver.withValues(alpha: 0.22),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          // Center primary icon tile
          AppIconTile(
            icon: primaryIcon,
            size: 84,
            iconSize: AppIconSizes.xxl,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.royalBlue,
            borderRadius: AppRadius.panel,
          ),
          // Top-right accent badge
          Positioned(
            top: 26,
            right: 28,
            child: AppIconTile(
              icon: accentIcon,
              size: 44,
              iconSize: AppIconSizes.md,
              backgroundColor: AppColors.silverLight,
              foregroundColor: AppColors.deepBlue,
              borderRadius: AppRadius.pill,
            ),
          ),
          // Bottom-left secondary badge
          Positioned(
            bottom: 26,
            left: 28,
            child: AppIconTile(
              icon: secondaryIcon,
              size: 40,
              iconSize: AppIconSizes.sm,
              backgroundColor: AppColors.silver.withValues(alpha: 0.25),
              foregroundColor: Colors.white,
              borderRadius: AppRadius.pill,
            ),
          ),
        ],
      ),
    );
  }
}
