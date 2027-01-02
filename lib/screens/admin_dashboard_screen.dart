import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/customer_account.dart';
import 'package:shineon_car_wash/models/payment.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/login_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({required this.session, super.key});
  final AppSession session;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _index = 0;
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _stats = const {};
  List<CustomerAccount> _customers = const [];
  List<WashBooking> _bookings = const [];
  List<PaymentOrder> _payments = const [];
  List<CarWashService> _services = const [];

  bool get _isAdmin => widget.session.currentUser?.isAdmin == true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_isAdmin) {
      setState(() { _loading = false; _error = 'Admin access required.'; });
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait<Object>([
        widget.session.adminBusinessStats(),
        widget.session.adminListCustomers(),
        widget.session.adminListAllBookings(),
        widget.session.adminListPaymentRecords(),
        widget.session.adminFetchServices(),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, dynamic>;
        _customers = results[1] as List<CustomerAccount>;
        _bookings = results[2] as List<WashBooking>;
        _payments = results[3] as List<PaymentOrder>;
        _services = results[4] as List<CarWashService>;
        _loading = false;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _error = 'Could not load admin data.'; _loading = false; });
    }
  }

  Future<void> _signOut() async {
    await widget.session.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(session: widget.session)),
      (_) => false,
    );
  }

  Future<void> _updateStatus(WashBooking booking) async {
    const statuses = ['Pending', 'Confirmed', 'Assigned', 'In Progress', 'Completed', 'Cancelled'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Update booking status', style: TextStyle(fontWeight: FontWeight.w700))),
            for (final s in statuses)
              ListTile(
                title: Text(s),
                trailing: s == booking.status ? const Icon(Icons.check, color: AppColors.royalBlue) : null,
                onTap: () => Navigator.pop(context, s),
              ),
          ],
        ),
      ),
    );
    if (selected == null || selected == booking.status) return;
    try {
      await widget.session.adminUpdateBookingStatus(
        customerUserId: booking.customerId,
        confirmationCode: booking.confirmationCode,
        status: selected,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking ${booking.confirmationCode} updated to $selected.'), behavior: SnackBarBehavior.floating));
      _load();
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _editService({CarWashService? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final category = TextEditingController(text: existing?.category ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    final price = TextEditingController(text: existing?.price.toString() ?? '');
    final duration = TextEditingController(text: existing?.durationMinutes.toString() ?? '');
    final image = TextEditingController(text: existing?.imageUrl ?? '');
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add service/package' : 'Edit service/package'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => (v==null||v.trim().isEmpty)?'Required':null),
                const SizedBox(height: 8),
                TextFormField(controller: category, decoration: const InputDecoration(labelText: 'Category'), validator: (v) => (v==null||v.trim().isEmpty)?'Required':null),
                const SizedBox(height: 8),
                TextFormField(controller: desc, decoration: const InputDecoration(labelText: 'Description'), validator: (v) => (v==null||v.trim().isEmpty)?'Required':null),
                const SizedBox(height: 8),
                TextFormField(controller: price, decoration: const InputDecoration(labelText: 'Price (INR)'), keyboardType: TextInputType.number, validator: (v) => int.tryParse((v??'').trim()) == null ? 'Enter a valid price':null),
                const SizedBox(height: 8),
                TextFormField(controller: duration, decoration: const InputDecoration(labelText: 'Duration (minutes)'), keyboardType: TextInputType.number, validator: (v) => int.tryParse((v??'').trim()) == null ? 'Enter minutes':null),
                const SizedBox(height: 8),
                TextFormField(controller: image, decoration: const InputDecoration(labelText: 'Image URL')),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () { if(formKey.currentState?.validate() ?? false) Navigator.pop(context, true); }, child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    final id = existing?.id ?? name.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final service = CarWashService(
      id: id,
      name: name.text.trim(),
      category: category.text.trim(),
      description: desc.text.trim(),
      price: int.parse(price.text.trim()),
      durationMinutes: int.parse(duration.text.trim()),
      imageUrl: image.text.trim().isEmpty ? (existing?.imageUrl ?? 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?auto=format&fit=crop&w=1200&q=80') : image.text.trim(),
      features: existing?.features ?? const ['Professional doorstep service'],
      inclusions: existing?.inclusions ?? const ['Service as described'],
      exclusions: existing?.exclusions ?? const ['Repairs not included'],
    );
    await widget.session.adminUpsertService(service);
    _load();
  }

  Future<void> _deleteService(CarWashService service) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete service/package?'),
        content: Text('Delete "${service.name}"? This removes it from the catalog.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;
    await widget.session.adminDeleteService(service.id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin')),
        body: const Center(child: Text('Access denied. Admins only.')),
      );
    }

    final pages = [
      _OverviewTab(stats: _stats, onRefresh: _load),
      _BookingsTab(bookings: _bookings, customers: _customers, onUpdateStatus: _updateStatus),
      _PaymentsTab(payments: _payments),
      _CustomersTab(customers: _customers),
      _ServicesTab(services: _services, onAdd: () => _editService(), onEdit: (s) => _editService(existing: s), onDelete: _deleteService),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ShineOn Admin'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded), tooltip: 'Refresh'),
          IconButton(onPressed: _signOut, icon: const Icon(Icons.logout_rounded), tooltip: 'Sign out'),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)))
              : Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      labelType: NavigationRailLabelType.all,
                      destinations: const [
                        NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: Text('Overview')),
                        NavigationRailDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: Text('Bookings')),
                        NavigationRailDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments), label: Text('Payments')),
                        NavigationRailDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: Text('Customers')),
                        NavigationRailDestination(icon: Icon(Icons.local_car_wash_outlined), selectedIcon: Icon(Icons.local_car_wash), label: Text('Services')),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages[_index]),
                  ],
                ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.stats, required this.onRefresh});
  final Map<String, dynamic> stats;
  final VoidCallback onRefresh;
  @override
  Widget build(BuildContext context) {
    Widget stat(String label, Object? value, IconData icon) => AppCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: AppColors.royalBlue),
              const SizedBox(height: 8),
              Text('$value', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
        );
    return AppPage(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Text('Business overview', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text('Live stats from ShineOn backend records.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [
            SizedBox(width: 180, child: stat('Customers', stats['customers'] ?? 0, Icons.people_outline)),
            SizedBox(width: 180, child: stat('Bookings', stats['bookings'] ?? 0, Icons.calendar_month_outlined)),
            SizedBox(width: 180, child: stat('Upcoming', stats['upcoming'] ?? 0, Icons.schedule)),
            SizedBox(width: 180, child: stat('Completed', stats['completed'] ?? 0, Icons.check_circle_outline)),
            SizedBox(width: 180, child: stat('Cancelled', stats['cancelled'] ?? 0, Icons.cancel_outlined)),
            SizedBox(width: 180, child: stat('Paid payments', stats['paidPayments'] ?? 0, Icons.payments_outlined)),
            SizedBox(width: 220, child: stat('Revenue (INR)', '₹${stats['revenueInr'] ?? 0}', Icons.currency_rupee)),
          ]),
        ],
      ),
    );
  }
}

class _BookingsTab extends StatelessWidget {
  const _BookingsTab({required this.bookings, required this.customers, required this.onUpdateStatus});
  final List<WashBooking> bookings;
  final List<CustomerAccount> customers;
  final void Function(WashBooking) onUpdateStatus;

  String _customerName(String customerId) {
    for (final c in customers) { if (c.id == customerId) return c.name; }
    return customerId.isEmpty ? 'Customer' : customerId;
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Text('Bookings', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('View bookings and update service status. Updates sync to the customer.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          if (bookings.isEmpty) const AppCard(child: Text('No bookings yet.'))
          else for (final b in bookings) ...[
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('${b.service.name} · ${b.confirmationCode}', style: Theme.of(context).textTheme.titleMedium)),
                  AppBadge(label: b.status.toUpperCase(), backgroundColor: AppColors.silverLight, foregroundColor: AppColors.deepBlue),
                ]),
                const SizedBox(height: 6),
                Text('Customer: ${_customerName(b.customerId)}', style: Theme.of(context).textTheme.bodySmall),
                Text('When: ${b.date.day}/${b.date.month}/${b.date.year} ${b.timeSlot}', style: Theme.of(context).textTheme.bodySmall),
                Text('Vehicle: ${b.vehicle}', style: Theme.of(context).textTheme.bodySmall),
                Text('Payment: ${b.paymentStatus} · ₹${b.totalAmount > 0 ? b.totalAmount : b.service.price}', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(onPressed: () => onUpdateStatus(b), icon: const Icon(Icons.sync), label: const Text('Update status')),
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _PaymentsTab extends StatelessWidget {
  const _PaymentsTab({required this.payments});
  final List<PaymentOrder> payments;
  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Text('Payment records', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Backend-verified payment orders.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          if (payments.isEmpty) const AppCard(child: Text('No payment records yet.'))
          else for (final p in payments) ...[
            AppCard(child: Row(children: [
              const Icon(Icons.receipt_long_outlined, color: AppColors.royalBlue),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.orderId, style: Theme.of(context).textTheme.titleMedium),
                Text('${p.currency} ${p.amountInr} · ${p.description}', style: Theme.of(context).textTheme.bodySmall),
              ])),
              AppBadge(label: p.status.name.toUpperCase(), backgroundColor: AppColors.silverLight, foregroundColor: p.status == PaymentStatus.success ? AppColors.success : AppColors.steel),
            ])),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _CustomersTab extends StatelessWidget {
  const _CustomersTab({required this.customers});
  final List<CustomerAccount> customers;
  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Text('Customers', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Registered customer accounts (admin accounts hidden).', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          if (customers.isEmpty) const AppCard(child: Text('No customers yet.'))
          else for (final c in customers) ...[
            AppCard(child: Row(children: [
              const AppIconTile(icon: Icons.person_outline, size: 44, iconSize: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                Text('${c.email} · ${c.phone}', style: Theme.of(context).textTheme.bodySmall),
                Text('Bookings: ${c.bookings.length} · Vehicles: ${c.vehicles.length}', style: Theme.of(context).textTheme.bodySmall),
              ])),
            ])),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _ServicesTab extends StatelessWidget {
  const _ServicesTab({required this.services, required this.onAdd, required this.onEdit, required this.onDelete});
  final List<CarWashService> services;
  final VoidCallback onAdd;
  final void Function(CarWashService) onEdit;
  final void Function(CarWashService) onDelete;
  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Row(children: [
            Expanded(child: Text('Services & packages', style: Theme.of(context).textTheme.headlineMedium)),
            FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add')),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Text('Manage the service catalog shown to customers.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          if (services.isEmpty) const AppCard(child: Text('No services. Add one to get started.'))
          else for (final s in services) ...[
            AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(s.name, style: Theme.of(context).textTheme.titleMedium)),
                IconButton(onPressed: () => onEdit(s), icon: const Icon(Icons.edit_outlined)),
                IconButton(onPressed: () => onDelete(s), icon: const Icon(Icons.delete_outline)),
              ]),
              Text('${s.category} · ₹${s.price} · ${s.durationMinutes} min', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(s.description, style: Theme.of(context).textTheme.bodyMedium),
            ])),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
