import 'package:photo_manager/photo_manager.dart';

class VideoAlbum {
  const VideoAlbum({
    required this.id,
    required this.name,
    required this.videoCount,
    this.isAll = false,
    this.isImported = false,
    this.assetPath,
  });

  static const allId = '__all__';
  static const importedId = '__imported__';

  final String id;
  final String name;
  final int videoCount;
  final bool isAll;
  final bool isImported;
  final AssetPathEntity? assetPath;
}
