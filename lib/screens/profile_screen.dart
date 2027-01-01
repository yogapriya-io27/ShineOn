import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/customer_account.dart';
import 'package:shineon_car_wash/screens/addresses_screen.dart';
import 'package:shineon_car_wash/screens/login_screen.dart';
import 'package:shineon_car_wash/screens/register_screen.dart';
import 'package:shineon_car_wash/screens/vehicles_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({this.session, super.key});

  final AppSession? session;

  @override
  Widget build(BuildContext context) {
    final session = this.session;
    if (session == null) {
      return _build(context, null);
    }
    return AnimatedBuilder(
      animation: session,
      builder: (context, _) => _build(context, session.currentUser),
    );
  }

  Widget _build(BuildContext context, CustomerAccount? user) {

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
                  iconSize: AppIconSizes.lg,
                  backgroundColor: AppColors.silverLight,
                  borderRadius: AppRadius.pill,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Welcome to ShineOn',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        user != null
                            ? '${user.email} · ${user.phone}'
                            : 'Your clean-car club starts here.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _ProfileOption(
            icon: Icons.directions_car_outlined,
            title: 'My vehicles',
            subtitle: user == null || user.vehicles.isEmpty
                ? 'Save a vehicle for faster booking'
                : '${user.vehicles.length} saved vehicle(s)',
            onTap: () {
              if (session == null) return;
              if (user == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please sign in to manage your vehicles.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => VehiclesScreen(session: session!),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _ProfileOption(
            icon: Icons.location_on_outlined,
            title: 'Service address',
            subtitle: user?.selectedAddress?.summary ??
                user?.preferredLocation ??
                'Add and select your doorstep address',
            onTap: () {
              if (session == null) return;
              if (user == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please sign in to manage addresses.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => AddressesScreen(session: session!),
                ),
              );
            },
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
          if (session != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: user != null ? 'Sign out' : 'Create account',
              variant: AppButtonVariant.outline,
              icon: user != null
                  ? Icons.logout_rounded
                  : Icons.person_add_alt_1_rounded,
              onPressed: () async {
                final nav = Navigator.of(context);
                final activeSession = session!;
                if (user != null) {
                  await activeSession.signOut();
                  nav.pushAndRemoveUntil<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => LoginScreen(session: activeSession),
                    ),
                    (_) => false,
                  );
                } else {
                  nav.pushAndRemoveUntil<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => RegisterScreen(session: activeSession),
                    ),
                    (_) => false,
                  );
                }
              },
            ),
          ],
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
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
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
