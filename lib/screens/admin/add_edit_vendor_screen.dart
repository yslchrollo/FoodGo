import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/school_locations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/vendor_model.dart';
import '../../providers/app_state.dart';
import '../../widgets/food_image.dart';

class AddEditVendorScreen extends StatefulWidget {
  final Vendor? vendor;
  const AddEditVendorScreen({super.key, this.vendor});

  @override
  State<AddEditVendorScreen> createState() => _AddEditVendorScreenState();
}

class _AddEditVendorScreenState extends State<AddEditVendorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _descController;
  late final TextEditingController _prepTimeController;
  final _operatorNameController = TextEditingController();
  final _operatorEmailController = TextEditingController();
  final _operatorPhoneController = TextEditingController();
  final _passwordController = TextEditingController();

  late String _imagePath;
  late List<String> _selectedCategories;
  late bool _isActive;

  static const List<String> _vendorImages = [
    'assets/images/chicken_silog.jpg',
    'assets/images/cheese_burger.jpg',
    'assets/images/spaghetti.jpg',
    'assets/images/fries_snack.jpg',
    'assets/images/iced_tea.jpg',
    'assets/images/mango_shake.jpg',
  ];

  bool get _isEditing => widget.vendor != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vendor;
    _nameController = TextEditingController(text: v?.name ?? '');
    _locationController = TextEditingController(text: v?.stallLocation ?? '');
    _descController = TextEditingController(text: v?.description ?? '');
    _prepTimeController = TextEditingController(
      text: (v?.prepTimeMinutes ?? 15).toString(),
    );
    _imagePath = v?.imagePath ?? _vendorImages.first;
    _selectedCategories = List<String>.from(v?.categories ?? ['Rice Meals']);
    _isActive = v?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descController.dispose();
    _prepTimeController.dispose();
    _operatorNameController.dispose();
    _operatorEmailController.dispose();
    _operatorPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one food category.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    final state = context.read<AppState>();
    final prepTime = int.tryParse(_prepTimeController.text.trim()) ?? 15;

    if (_isEditing) {
      final ok = await state.updateVendor(
        widget.vendor!.copyWith(
          name: _nameController.text.trim(),
          stallLocation: _locationController.text.trim(),
          description: _descController.text.trim(),
          prepTimeMinutes: prepTime,
          categories: _selectedCategories,
          imagePath: _imagePath,
          isActive: _isActive,
        ),
      );
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vendor updated successfully.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        Navigator.pop(context);
      }
      return;
    }

    final ok = await state.registerVendor(
      vendorName: _nameController.text,
      description: _descController.text,
      stallLocation: _locationController.text,
      categories: _selectedCategories,
      imagePath: _imagePath,
      prepTimeMinutes: prepTime,
      operatorName: _operatorNameController.text,
      operatorEmail: _operatorEmailController.text,
      operatorPhone: _operatorPhoneController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Campus vendor registered successfully.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage ?? 'Could not register vendor.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AppState>().isLoading;
    final availableCategories =
        SchoolConstants.foodCategories.where((c) => c != 'All').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Campus Vendor' : 'Register Campus Vendor'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Vendor Profile Image',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _vendorImages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final path = _vendorImages[index];
                  final selected = _imagePath == path;
                  return GestureDetector(
                    onTap: () => setState(() => _imagePath = path),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppTheme.primaryOrange
                              : AppTheme.borderSubtle,
                          width: selected ? 2.5 : 1,
                        ),
                      ),
                      child: FoodImage(
                        imagePath: path,
                        width: 72,
                        height: 72,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Vendor / Stall Name *',
                hintText: 'e.g., Matina Canteen Grill',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Vendor name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Campus Stall Location *',
                hintText: 'e.g., Main Canteen - Stall A4',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Stall location is required'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _prepTimeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimated Prep Time (mins) *',
              ),
              validator: (v) {
                final val = int.tryParse((v ?? '').trim());
                if (val == null || val <= 0) return 'Enter valid minutes';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Vendor Description *',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Description is required'
                  : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Assigned Food Categories *',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableCategories.map((cat) {
                final selected = _selectedCategories.contains(cat);
                return FilterChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: AppTheme.primarySoft,
                  checkmarkColor: AppTheme.primaryOrange,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedCategories.add(cat);
                      } else {
                        _selectedCategories.remove(cat);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            if (!_isEditing) ...[
              const SizedBox(height: 22),
              const Text(
                'Vendor Account Credentials',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _operatorNameController,
                decoration: const InputDecoration(
                  labelText: 'Operator Full Name *',
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Operator name is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _operatorEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Vendor Login Email *',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@') || !v.contains('.')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _operatorPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact Number *',
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Contact number is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Initial Password *',
                ),
                validator: (v) => v == null || v.length < 6
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
            ] else ...[
              const SizedBox(height: 14),
              Card(
                child: SwitchListTile(
                  title: const Text(
                    'Vendor Account Active',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Inactive vendors are hidden from students and cannot sign in',
                  ),
                  value: _isActive,
                  activeTrackColor: AppTheme.successGreen,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: isLoading ? null : _save,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(_isEditing ? 'Save Vendor Changes' : 'Register Vendor'),
            ),
          ],
        ),
      ),
    );
  }
}
