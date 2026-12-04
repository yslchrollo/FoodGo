import 'package:material_ui/material_ui.dart';
import '../../core/constants/school_locations.dart';
import '../../core/theme/app_theme.dart';

class DeliveryLocationScreen extends StatelessWidget {
  final String? selectedLocationName;
  const DeliveryLocationScreen({super.key, this.selectedLocationName});

  IconData _iconForType(String type) {
    return switch (type) {
      'Classroom' => Icons.meeting_room_outlined,
      'School Building' => Icons.apartment_rounded,
      _ => Icons.storefront_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select School Location')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: SchoolConstants.deliveryLocations.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final loc = SchoolConstants.deliveryLocations[index];
          final isSelected = loc.name == selectedLocationName;
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isSelected
                    ? AppTheme.primaryOrange
                    : AppTheme.borderSubtle,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryOrange
                      : AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconForType(loc.areaType),
                  color: isSelected ? Colors.white : AppTheme.primaryOrange,
                ),
              ),
              title: Text(
                loc.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                '${loc.areaType} • ${loc.details}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              trailing: isSelected
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.primaryOrange,
                    )
                  : const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textMuted,
                    ),
              onTap: () => Navigator.pop(context, loc.name),
            ),
          );
        },
      ),
    );
  }
}
