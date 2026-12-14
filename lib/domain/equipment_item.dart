import 'package:gym_app/domain/exercise.dart';

/// A piece of equipment of the user's gym, such as "Inside cable". Items of
/// the same [base] kind can weigh differently, so sets remember which one
/// was used and progress is followed per item.
class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.name,
    required this.base,
    this.notes,
    this.incrementKg,
  });

  final int id;
  final String name;
  final Equipment base;
  final String? notes;

  /// Weight step of the item. Null uses the routine increment.
  final double? incrementKg;
}
