import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/school_locations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/product_model.dart';
import '../../models/vendor_model.dart';
import '../../providers/app_state.dart';
import '../../widgets/food_image.dart';

class AddEditProductScreen extends StatefulWidget {
  final Vendor vendor;
  final FoodProduct? product;

  const AddEditProductScreen({
    super.key,
    required this.vendor,
    this.product,
  });

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _priceController;
  late String _category;
  late String _imagePath;
  late bool _isAvailable;

  static const List<String> _sampleImages = [
    'assets/images/chicken_silog.jpg',
    'assets/images/spaghetti.jpg',
    'assets/images/cheese_burger.jpg',
    'assets/images/fries_snack.jpg',
    'assets/images/iced_tea.jpg',
    'assets/images/mango_shake.jpg',
  ];

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(2) : '',
    );
    _category = p?.category ?? 'Rice Meals';
    _imagePath = p?.imagePath ?? _sampleImages.first;
    _isAvailable = p?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    final price = double.tryParse(_priceController.text.trim()) ?? 0;

    if (_isEditing) {
      await state.updateProduct(
        widget.product!.copyWith(
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          price: price,
          category: _category,
          imagePath: _imagePath,
          isAvailable: _isAvailable,
        ),
      );
    } else {
      await state.addProduct(
        vendorId: widget.vendor.id,
        vendorName: widget.vendor.name,
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        price: price,
        category: _category,
        imagePath: _imagePath,
        isAvailable: _isAvailable,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        SchoolConstants.foodCategories.where((c) => c != 'All').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Food Product' : 'Add New Food Product'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Product Image',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _sampleImages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final path = _sampleImages[index];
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
              decoration: const InputDecoration(labelText: 'Product Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price (₱) *',
                prefixText: '₱ ',
              ),
              validator: (v) {
                final val = double.tryParse((v ?? '').trim());
                if (val == null || val <= 0) return 'Enter a valid price';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description *'),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Description is required'
                  : null,
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: const Text(
                  'Available for Order',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Toggle off when sold out'),
                value: _isAvailable,
                activeTrackColor: AppTheme.successGreen,
                onChanged: (v) => setState(() => _isAvailable = v),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save Changes' : 'Add Food Product'),
            ),
          ],
        ),
      ),
    );
  }
}
