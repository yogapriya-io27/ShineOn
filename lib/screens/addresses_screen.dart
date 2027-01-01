import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/service_address.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({required this.session, super.key});

  final AppSession session;

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  Future<void> _openForm({ServiceAddress? address}) async {
    final result = await showModalBottomSheet<_AddressFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.panel)),
      ),
      builder: (context) => _AddressFormSheet(address: address),
    );
    if (result == null || !mounted) return;
    try {
      if (address == null) {
        await widget.session.addAddress(
          ServiceAddress(
            id: 'addr_${DateTime.now().microsecondsSinceEpoch}',
            houseNumber: result.houseNumber,
            street: result.street,
            city: result.city,
            pincode: result.pincode,
            locationDetails: result.locationDetails,
          ),
        );
      } else {
        await widget.session.updateAddress(
          address.copyWith(
            houseNumber: result.houseNumber,
            street: result.street,
            city: result.city,
            pincode: result.pincode,
            locationDetails: result.locationDetails,
          ),
        );
      }
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(address == null ? 'Address added.' : 'Address updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _deleteAddress(ServiceAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text('Remove "${address.line1}" from your saved addresses?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.session.deleteAddress(address.id);
      if (!mounted) return;
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _selectAddress(ServiceAddress address) async {
    try {
      await widget.session.selectAddress(address.id);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service address selected.'), behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.currentUser;
    final addresses = user?.addresses ?? const <ServiceAddress>[];
    final selectedId = user?.selectedAddressId;

    return Scaffold(
      appBar: AppBar(title: const Text('Service addresses')),
      body: AppPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Text('Saved addresses', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Save and select where you want your doorstep car wash.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: addresses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIconTile(
                            icon: Icons.location_on_outlined,
                            size: 72,
                            iconSize: AppIconSizes.xl,
                            backgroundColor: AppColors.silverLight,
                            borderRadius: AppRadius.pill,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('No addresses saved yet', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text('Add an address for doorstep service.', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      itemCount: addresses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final address = addresses[index];
                        final selected = address.id == selectedId;
                        return AppCard(
                          onTap: () => _selectAddress(address),
                          borderColor: selected ? AppColors.royalBlue : AppColors.border,
                          color: selected ? AppColors.royalBlue.withValues(alpha: 0.04) : AppColors.surface,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                    color: selected ? AppColors.royalBlue : AppColors.silver,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      address.line1,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ),
                                  if (selected)
                                    const AppBadge(
                                      label: 'SELECTED',
                                      backgroundColor: AppColors.royalBlue,
                                      foregroundColor: Colors.white,
                                    ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 32),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(address.line2, style: Theme.of(context).textTheme.bodyMedium),
                                    if (address.locationDetails.trim().isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        address.locationDetails,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.steel),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.sm),
                                    Row(
                                      children: [
                                        TextButton.icon(
                                          onPressed: () => _openForm(address: address),
                                          icon: const Icon(Icons.edit_outlined, size: 18),
                                          label: const Text('Edit'),
                                        ),
                                        TextButton.icon(
                                          onPressed: () => _deleteAddress(address),
                                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                                          label: const Text('Delete', style: TextStyle(color: AppColors.error)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.royalBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add address'),
      ),
    );
  }
}

class _AddressFormResult {
  const _AddressFormResult({
    required this.houseNumber,
    required this.street,
    required this.city,
    required this.pincode,
    required this.locationDetails,
  });
  final String houseNumber;
  final String street;
  final String city;
  final String pincode;
  final String locationDetails;
}

class _AddressFormSheet extends StatefulWidget {
  const _AddressFormSheet({this.address});
  final ServiceAddress? address;

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _house;
  late final TextEditingController _street;
  late final TextEditingController _city;
  late final TextEditingController _pincode;
  late final TextEditingController _details;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _house = TextEditingController(text: a?.houseNumber ?? '');
    _street = TextEditingController(text: a?.street ?? '');
    _city = TextEditingController(text: a?.city ?? '');
    _pincode = TextEditingController(text: a?.pincode ?? '');
    _details = TextEditingController(text: a?.locationDetails ?? '');
  }

  @override
  void dispose() {
    _house.dispose();
    _street.dispose();
    _city.dispose();
    _pincode.dispose();
    _details.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _AddressFormResult(
        houseNumber: _house.text.trim(),
        street: _street.text.trim(),
        city: _city.text.trim(),
        pincode: _pincode.text.trim(),
        locationDetails: _details.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.address != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xl + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.silver, borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(isEditing ? 'Edit address' : 'Add service address', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _house,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'House / Flat number', hintText: 'A-12', prefixIcon: Icon(Icons.home_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter house/flat number.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _street,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Street / Area', hintText: 'Lakeview Road', prefixIcon: Icon(Icons.signpost_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter street/area.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _city,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'City', hintText: 'Chennai', prefixIcon: Icon(Icons.location_city_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter city.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _pincode,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pincode', hintText: '600001', prefixIcon: Icon(Icons.markunread_mailbox_outlined)),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Please enter pincode.';
                  if (value.length < 4 || value.length > 10) return 'Enter a valid pincode.';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _details,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Location details (optional)',
                  hintText: 'Near park gate / basement parking',
                  prefixIcon: Icon(Icons.info_outline_rounded),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: isEditing ? 'Save changes' : 'Save address', icon: Icons.check_rounded, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
