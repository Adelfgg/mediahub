import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

/// Unified permission state used by the permission explanation screens.
enum AppPermissionState { granted, limited, denied, permanentlyDenied, restricted }

/// Wraps permission_handler (Music library) and photo_manager (Photos), which
/// has its own iOS-specific handling for "limited" access.
class PermissionService {
  const PermissionService();

  // ----- Photos -------------------------------------------------------------

  Future<AppPermissionState> photosStatus() async {
    final state = await PhotoManager.getPermissionState(
      requestOption: const PermissionRequestOption(
        iosAccessLevel: IosAccessLevel.readWrite,
      ),
    );
    return _fromPhotoState(state);
  }

  Future<AppPermissionState> requestPhotos() async {
    final state = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        iosAccessLevel: IosAccessLevel.readWrite,
      ),
    );
    return _fromPhotoState(state);
  }

  /// iOS 14+: shows the system sheet to change the limited selection.
  Future<void> presentLimitedPhotosPicker() => PhotoManager.presentLimited();

  AppPermissionState _fromPhotoState(PermissionState state) => switch (state) {
        PermissionState.authorized => AppPermissionState.granted,
        PermissionState.limited => AppPermissionState.limited,
        PermissionState.restricted => AppPermissionState.restricted,
        PermissionState.denied => AppPermissionState.permanentlyDenied,
        PermissionState.notDetermined => AppPermissionState.denied,
      };

  // ----- Music library ------------------------------------------------------

  Future<AppPermissionState> mediaLibraryStatus() async =>
      _fromStatus(await Permission.mediaLibrary.status);

  Future<AppPermissionState> requestMediaLibrary() async =>
      _fromStatus(await Permission.mediaLibrary.request());

  AppPermissionState _fromStatus(PermissionStatus status) => switch (status) {
        PermissionStatus.granted => AppPermissionState.granted,
        PermissionStatus.limited => AppPermissionState.limited,
        PermissionStatus.restricted => AppPermissionState.restricted,
        PermissionStatus.permanentlyDenied => AppPermissionState.permanentlyDenied,
        PermissionStatus.denied || PermissionStatus.provisional => AppPermissionState.denied,
      };

  // ----- Settings -----------------------------------------------------------

  Future<bool> openSettings() => openAppSettings();
}
