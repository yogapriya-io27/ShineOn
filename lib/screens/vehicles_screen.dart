import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/vehicle.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({required this.session, super.key});

  final AppSession session;

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  Future<void> _openVehicleForm({Vehicle? vehicle}) async {
    final result = await showModalBottomSheet<_VehicleFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.panel)),
      ),
      builder: (context) => _VehicleFormSheet(vehicle: vehicle),
    );
    if (result == null || !mounted) return;

    try {
      if (vehicle == null) {
        await widget.session.addVehicle(
          Vehicle(
            id: 'veh_${DateTime.now().microsecondsSinceEpoch}',
            type: result.type,
            brand: result.brand,
            model: result.model,
            registrationNumber: result.registrationNumber,
          ),
        );
      } else {
        await widget.session.updateVehicle(
          vehicle.copyWith(
            type: result.type,
            brand: result.brand,
            model: result.model,
            registrationNumber: result.registrationNumber,
          ),
        );
      }
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vehicle == null ? 'Vehicle added.' : 'Vehicle updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteVehicle(Vehicle vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete vehicle?'),
        content: Text(
          'Remove ${vehicle.displayName} (${vehicle.registrationNumber}) from your saved vehicles?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.session.deleteVehicle(vehicle.id);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicle removed.'),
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

  @override
  Widget build(BuildContext context) {
    final user = widget.session.currentUser;
    final vehicles = user?.vehicles ?? const <Vehicle>[];

    return Scaffold(
      appBar: AppBar(title: const Text('My vehicles')),
      body: AppPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Saved vehicles',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Vehicles are stored securely under your ShineOn account.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: vehicles.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIconTile(
                            icon: Icons.directions_car_outlined,
                            size: 72,
                            iconSize: AppIconSizes.xl,
                            backgroundColor: AppColors.silverLight,
                            borderRadius: AppRadius.pill,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'No vehicles saved yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Add a vehicle to speed up booking.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      itemCount: vehicles.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        return AppCard(
                          child: Row(
                            children: [
                              const AppIconTile(
                                icon: Icons.directions_car_filled_outlined,
                                backgroundColor: AppColors.silverLight,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vehicle.displayName.isEmpty
                                          ? vehicle.registrationNumber
                                          : vehicle.displayName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      vehicle.summary,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit vehicle',
                                onPressed: () =>
                                    _openVehicleForm(vehicle: vehicle),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete vehicle',
                                onPressed: () => _deleteVehicle(vehicle),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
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
        onPressed: () => _openVehicleForm(),
        backgroundColor: AppColors.royalBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add vehicle'),
      ),
    );
  }
}

class _VehicleFormResult {
  const _VehicleFormResult({
    required this.type,
    required this.brand,
    required this.model,
    required this.registrationNumber,
  });
  final String type;
  final String brand;
  final String model;
  final String registrationNumber;
}

class _VehicleFormSheet extends StatefulWidget {
  const _VehicleFormSheet({this.vehicle});

  final Vehicle? vehicle;

  @override
  State<_VehicleFormSheet> createState() => _VehicleFormSheetState();
}

class _VehicleFormSheetState extends State<_VehicleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _regController;
  late String _type;

  static const _types = ['Sedan', 'SUV', 'Truck', 'Hatchback', 'Van', 'Coupe'];

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _brandController = TextEditingController(text: v?.brand ?? '');
    _modelController = TextEditingController(text: v?.model ?? '');
    _regController = TextEditingController(text: v?.registrationNumber ?? '');
    _type = v?.type ?? _types.first;
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _regController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _VehicleFormResult(
        type: _type,
        brand: _brandController.text.trim(),
        model: _modelController.text.trim(),
        registrationNumber: _regController.text.trim().toUpperCase(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.vehicle != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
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
                  decoration: BoxDecoration(
                    color: AppColors.silver,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isEditing ? 'Edit vehicle' : 'Add a vehicle',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Vehicle type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final t in _types)
                    DropdownMenuItem(value: t, child: Text(t)),
                ],
                onChanged: (value) => setState(() => _type = value ?? _type),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _brandController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Brand',
                  hintText: 'Toyota',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter the vehicle brand.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _modelController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Model',
                  hintText: 'Corolla',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter the vehicle model.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _regController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Registration number',
                  hintText: 'ABC-1234',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter the registration number.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: isEditing ? 'Save changes' : 'Add vehicle',
                icon: Icons.check_rounded,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
