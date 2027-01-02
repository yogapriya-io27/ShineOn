import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/app_notification.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({required this.session, super.key});

  final AppSession session;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<AppNotification>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.session.getNotifications();
  }

  void _reload() {
    setState(() {
      _future = widget.session.getNotifications();
    });
  }

  Future<void> _markRead(AppNotification n) async {
    if (n.isRead) return;
    await widget.session.markNotificationRead(n.id);
    _reload();
  }

  Future<void> _markAllRead() async {
    await widget.session.markAllNotificationsRead();
    _reload();
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'payment':
        return Icons.payments_outlined;
      case 'cancellation':
        return Icons.cancel_outlined;
      case 'completion':
        return Icons.verified_outlined;
      case 'confirmation':
        return Icons.check_circle_outline;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'payment':
        return AppColors.royalBlue;
      case 'cancellation':
        return AppColors.error;
      case 'completion':
        return AppColors.success;
      default:
        return AppColors.deepBlue;
    }
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final m = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day}/${local.month}/${local.year} $h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: AppPage(
        child: FutureBuilder<List<AppNotification>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snapshot.data ?? const <AppNotification>[];
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppIconTile(
                      icon: Icons.notifications_none_rounded,
                      size: 76,
                      iconSize: AppIconSizes.xl,
                      backgroundColor: AppColors.silverLight,
                      borderRadius: AppRadius.pill,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('No notifications yet', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Booking confirmations, payments, and updates will appear here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final n = items[index];
                final color = _colorFor(n.type);
                return AppCard(
                  onTap: () => _markRead(n),
                  color: n.isRead ? Colors.white : AppColors.royalBlue.withValues(alpha: 0.04),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIconTile(
                        icon: _iconFor(n.type),
                        size: 44,
                        iconSize: 22,
                        backgroundColor: color.withValues(alpha: 0.12),
                        foregroundColor: color,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    n.title,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                                        ),
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: AppColors.royalBlue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(n.message, style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 6),
                            Text(
                              _formatTime(n.createdAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
