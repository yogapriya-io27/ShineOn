import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/customer_account.dart';
import 'package:shineon_car_wash/screens/addresses_screen.dart';
import 'package:shineon_car_wash/screens/login_screen.dart';
import 'package:shineon_car_wash/screens/notifications_screen.dart';
import 'package:shineon_car_wash/screens/register_screen.dart';
import 'package:shineon_car_wash/screens/support_screen.dart';
import 'package:shineon_car_wash/screens/vehicles_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({this.session, super.key});
  final AppSession? session;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppSession? get session => widget.session;

  Future<void> _editProfile(CustomerAccount user) async {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final formKey = GlobalKey<FormState>();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Edit personal details'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(error!, style: const TextStyle(color: AppColors.error)),
                  ),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a valid name.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (digits.length < 7 || digits.length > 15) return 'Enter a valid phone number.';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Email: ${user.email}', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  await session!.updateProfile(name: nameController.text, phone: phoneController.text);
                  if (context.mounted) Navigator.pop(context);
                } on AuthException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changePassword() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? error;
    bool obscure = true;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Change password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(error!, style: const TextStyle(color: AppColors.error)),
                  ),
                TextFormField(
                  controller: currentController,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'Current password',
                    suffixIcon: IconButton(
                      onPressed: () => setLocal(() => obscure = !obscure),
                      icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your current password.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: newController,
                  obscureText: obscure,
                  decoration: const InputDecoration(labelText: 'New password'),
                  validator: (v) {
                    final value = v ?? '';
                    if (value.length < 8) return 'Use at least 8 characters.';
                    if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
                      return 'Include a letter and a number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: confirmController,
                  obscureText: obscure,
                  decoration: const InputDecoration(labelText: 'Confirm new password'),
                  validator: (v) => v != newController.text ? 'Passwords do not match.' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  await session!.changePassword(
                    currentPassword: currentController.text,
                    newPassword: newController.text,
                  );
                  if (context.mounted) Navigator.pop(context);
                  if (!mounted) return;
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(content: Text('Password updated securely.'), behavior: SnackBarBehavior.floating),
                  );
                } on AuthException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Update password'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    final nav = Navigator.of(context);
    final activeSession = session!;
    await activeSession.signOut();
    nav.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(session: activeSession)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = this.session;
    if (session == null) return _build(context, null);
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
          Text('Your profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            user != null
                ? 'Manage your personal information and account settings.'
                : 'Sign in to view and manage your ShineOn account.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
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
                      Text(user?.name ?? 'Welcome to ShineOn', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        user != null ? '${user.email} · ${user.phone}' : 'Your clean-car club starts here.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (user != null)
                  IconButton(
                    onPressed: () => _editProfile(user),
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit profile',
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (user != null) ...[
            _SectionTitle('Personal information'),
            AppCard(
              child: Column(
                children: [
                  _InfoRow(label: 'Name', value: user.name),
                  _InfoRow(label: 'Email', value: user.email),
                  _InfoRow(label: 'Phone', value: user.phone),
                  _InfoRow(label: 'Customer ID', value: user.id, isLast: true),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _SectionTitle('Account settings'),
          _ProfileOption(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Booking updates, payments and service alerts',
            onTap: () {
              if (session == null) return;
              if (user == null) { _showSignInNeeded('view notifications'); return; }
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => NotificationsScreen(session: session!)),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _ProfileOption(
            icon: Icons.directions_car_outlined,
            title: 'My vehicles',
            subtitle: user == null || user.vehicles.isEmpty
                ? 'Save a vehicle for faster booking'
                : '${user.vehicles.length} saved vehicle(s)',
            onTap: () {
              if (session == null) return;
              if (user == null) { _showSignInNeeded('manage your vehicles'); return; }
              Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => VehiclesScreen(session: session!)));
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _ProfileOption(
            icon: Icons.location_on_outlined,
            title: 'Service address',
            subtitle: user?.selectedAddress?.summary ?? user?.preferredLocation ?? 'Add and select your doorstep address',
            onTap: () {
              if (session == null) return;
              if (user == null) { _showSignInNeeded('manage addresses'); return; }
              Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => AddressesScreen(session: session!)));
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _ProfileOption(
            icon: Icons.lock_outline_rounded,
            title: 'Password & security',
            subtitle: 'Change your password securely',
            onTap: () {
              if (user == null) { _showSignInNeeded('change your password'); return; }
              _changePassword();
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _ProfileOption(
            icon: Icons.help_outline_rounded,
            title: 'Help & support',
            subtitle: 'FAQs, contact & support requests',
            onTap: () {
              if (session == null) return;
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => SupportScreen(session: session!)),
              );
            },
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
              icon: user != null ? Icons.logout_rounded : Icons.person_add_alt_1_rounded,
              onPressed: () async {
                if (user != null) {
                  await _signOut();
                } else {
                  Navigator.of(context).pushAndRemoveUntil<void>(
                    MaterialPageRoute<void>(builder: (_) => RegisterScreen(session: session!)),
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

  void _showSignInNeeded(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Please sign in to $action.'), behavior: SnackBarBehavior.floating),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.isLast = false});
  final String label;
  final String value;
  final bool isLast;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.deepBlue, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.title, required this.subtitle, this.onTap});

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
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
        leading: Icon(icon, color: AppColors.royalBlue),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.silver),
      ),
    );
  }
}
