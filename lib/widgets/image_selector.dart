import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/app_state.dart';
import 'food_image.dart';

/// Reusable image selector supporting preset assets, gallery upload via
/// Firebase Storage, and custom network image URLs.
class ImageSelector extends StatefulWidget {
  final String label;
  final String imagePath;
  final String storageFolder;
  final List<String> presetImages;
  final ValueChanged<String> onChanged;

  const ImageSelector({
    super.key,
    required this.label,
    required this.imagePath,
    required this.storageFolder,
    required this.presetImages,
    required this.onChanged,
  });

  @override
  State<ImageSelector> createState() => _ImageSelectorState();
}

class _ImageSelectorState extends State<ImageSelector> {
  late final TextEditingController _urlController;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: widget.imagePath.startsWith('http') ? widget.imagePath : '',
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() => _uploading = true);
    final bytes = await picked.readAsBytes();
    if (!mounted) return;

    final state = context.read<AppState>();
    final url = await state.uploadImageBytes(
      bytes: bytes,
      folder: widget.storageFolder,
      fileName: '${DateTime.now().millisecondsSinceEpoch}_${picked.name}',
    );
    if (!mounted) return;
    setState(() => _uploading = false);

    if (url != null) {
      _urlController.text = url;
      widget.onChanged(url);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image uploaded to Firebase Storage.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ??
                'Firebase Storage is not configured. Select a preset image or paste an image URL.',
          ),
          backgroundColor: AppTheme.warningAmber,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.presetImages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final path = widget.presetImages[index];
              final selected = widget.imagePath == path;
              return GestureDetector(
                onTap: () {
                  _urlController.clear();
                  widget.onChanged(path);
                },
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
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'Or Image URL (optional)',
                  hintText: 'https://example.com/food.jpg',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
                validator: (v) {
                  final clean = (v ?? '').trim();
                  if (clean.isEmpty) return null;
                  if (!clean.startsWith('http://') &&
                      !clean.startsWith('https://')) {
                    return 'Enter a valid http(s) URL';
                  }
                  return null;
                },
                onChanged: (v) {
                  final clean = v.trim();
                  if (clean.startsWith('http://') ||
                      clean.startsWith('https://')) {
                    widget.onChanged(clean);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: _uploading ? null : _pickAndUpload,
                icon: _uploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined, size: 18),
                label: Text(_uploading ? 'Uploading' : 'Upload'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
