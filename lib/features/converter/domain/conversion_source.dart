import 'package:photo_manager/photo_manager.dart';

/// Input to the converter — either a local file path or a Photos `AssetEntity`.
/// If `assetEntity` is set and lives in iCloud, the queue worker downloads it first.
class ConversionSource {
  const ConversionSource({
    required this.id,
    required this.title,
    this.localPath,
    this.assetEntity,
    this.duration = Duration.zero,
  });

  final String id;
  final String title;
  final String? localPath;
  final AssetEntity? assetEntity;
  final Duration duration;
}
