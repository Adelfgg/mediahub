import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

enum PhotoLibraryAccess { authorized, limited, denied }

abstract final class PermissionService {
  static Future<PhotoLibraryAccess> requestPhotosPermission() async {
    final state = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        iosAccessLevel: IosAccessLevel.readWrite,
      ),
    );
    if (state == PermissionState.authorized) {
      return PhotoLibraryAccess.authorized;
    }
    if (state == PermissionState.limited) {
      return PhotoLibraryAccess.limited;
    }
    return PhotoLibraryAccess.denied;
  }

  static Future<void> presentLimitedPhotoPicker() async {
    await PhotoManager.presentLimited(type: RequestType.video);
  }

  static Future<bool> requestMediaLibraryPermission() async {
    final status = await Permission.mediaLibrary.request();
    return status.isGranted || status.isLimited;
  }

  static Future<bool> openIosAppSettings() => openAppSettings();
}
