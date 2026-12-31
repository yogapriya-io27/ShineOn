import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        children: [
          Text(
            'Your profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
                children: [
                  const AppIconTile(
                    icon: Icons.person_rounded,
                    size: 54,
                    iconSize: 26,
                    backgroundColor: AppColors.silverLight,
                    borderRadius: AppRadius.pill,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome to ShineOn',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Your clean-car club starts here.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _ProfileOption(
            icon: Icons.directions_car_outlined,
            title: 'My vehicles',
            subtitle: 'Save a vehicle for faster booking',
          ),
          const SizedBox(height: AppSpacing.md),
          const _ProfileOption(
            icon: Icons.location_on_outlined,
            title: 'Preferred location',
            subtitle: 'ShineOn Downtown',
          ),
          const SizedBox(height: AppSpacing.md),
          const _ProfileOption(
            icon: Icons.help_outline_rounded,
            title: 'Help & support',
            subtitle: 'We’re happy to help',
          ),
          const SizedBox(height: AppSpacing.md),
          const _ProfileOption(
            icon: Icons.info_outline_rounded,
            title: 'About ShineOn',
            subtitle: 'A little more shine, every day',
          ),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: Icon(icon, color: AppColors.royalBlue),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.silver,
        ),
      ),
    );
  }
}
