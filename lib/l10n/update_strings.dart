import 'package:gym_app/l10n/app_strings.dart';

/// Copy for the notice of a new version.
extension UpdateStrings on AppStrings {
  String updateTitle() =>
      es ? 'Hay una versión nueva de Kilofy' : 'There is a new Kilofy version';

  String updateNow() => es ? 'Actualizar' : 'Update';

  String updateLater() => es ? 'Ahora no' : 'Not now';

  String updateRow() => es ? 'Actualizar Kilofy' : 'Update Kilofy';

  String updateRowDetail() =>
      es ? 'Hay una versión nueva' : 'There is a new version';

  String updateFailed() => es
      ? 'No se pudo actualizar. Prueba desde Google Play.'
      : 'Could not update. Try from Google Play.';
}
