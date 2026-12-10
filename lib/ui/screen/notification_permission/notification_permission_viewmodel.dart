import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/domain/repository/settings/repositories.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:stacked/stacked.dart';

/// ViewModel de S04 Permiso de avisos previo al horneado o desde Ajustes.
class NotificationPermissionViewModel extends BaseViewModel
    with NavigatorMixin {
  NotificationPermissionViewModel(
    this._settingsRepository,
    this._notificationsRepository,
  );

  final SettingsRepository _settingsRepository;
  final NotificationsRepository _notificationsRepository;

  AppNotificationPermissionState get status =>
      _settingsRepository.current.notificationPermission;

  Future<void> grantPermission() async {
    await runBusyFuture(() async {
      final granted = await _notificationsRepository.requestPermissions();
      if (granted) {
        await _notificationsRepository.requestExactAlarmPermission();
      }
      await _settingsRepository.setNotificationPermission(
        granted
            ? AppNotificationPermissionState.granted
            : AppNotificationPermissionState.denied,
      );
    }());
    notifyListeners();
  }

  Future<void> denyPermission() async {
    await runBusyFuture(
      _settingsRepository.setNotificationPermission(
        AppNotificationPermissionState.denied,
      ),
    );
    notifyListeners();
  }

  void finish({bool granted = true}) => navigationService.back(result: granted);
}
