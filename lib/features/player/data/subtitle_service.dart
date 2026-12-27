import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/storage_service.dart';

enum SubtitleDetectionSource { savedCustom, sidecarFolder, subtitlesFolder }

class DetectedSubtitle {
  const DetectedSubtitle({
    required this.path,
    required this.displayName,
    required this.source,
  });

  final String path;
  final String displayName;
  final SubtitleDetectionSource source;
}

abstract final class SubtitleService {
  static const Set<String> supportedExtensions = {
    'srt',
    'vtt',
    'ass',
    'ssa',
    'sub',
  };

  static String _prefKey(String mediaKey) => 'linked_sub_$mediaKey';

  static String? getLinkedSubtitle(SharedPreferences prefs, String mediaKey) {
    final saved = prefs.getString(_prefKey(mediaKey));
    if (saved == null || saved.isEmpty) return null;
    if (saved.startsWith('http://') || saved.startsWith('https://')) {
      return saved;
    }
    return File(saved).existsSync() ? saved : null;
  }

  static Future<void> saveLinkedSubtitle(
    SharedPreferences prefs,
    String mediaKey,
    String subtitleUri,
  ) {
    return prefs.setString(_prefKey(mediaKey), subtitleUri);
  }

  static Future<void> clearLinkedSubtitle(
    SharedPreferences prefs,
    String mediaKey,
  ) {
    return prefs.remove(_prefKey(mediaKey));
  }

  static bool isSupportedSubtitlePath(String path) {
    final ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    return supportedExtensions.contains(ext);
  }

  /// Auto-detects a matching subtitle file for a video:
  /// 1. Previously user-linked subtitle for this video
  /// 2. Matching sidecar file in the same directory (.srt/.vtt/.ass/.ssa/.sub)
  /// 3. Matching file inside Documents/Subtitles or Documents/ImportedVideos
  static Future<DetectedSubtitle?> autoDetectForVideo({
    required SharedPreferences prefs,
    required String mediaKey,
    required String videoPath,
    required String videoTitle,
    required bool isLocalFile,
    String preferredLanguageCode = 'en',
  }) async {
    final linked = getLinkedSubtitle(prefs, mediaKey);
    if (linked != null) {
      return DetectedSubtitle(
        path: linked,
        displayName: p.basename(linked),
        source: SubtitleDetectionSource.savedCustom,
      );
    }

    final stems = <String>{};
    void addStem(String raw) {
      final clean = p.basenameWithoutExtension(raw).trim().toLowerCase();
      if (clean.length >= 2) stems.add(clean);
    }

    if (isLocalFile) {
      addStem(videoPath);
    }
    addStem(videoTitle);
    if (stems.isEmpty) return null;

    final searchDirs = <(Directory, SubtitleDetectionSource)>[];
    if (isLocalFile) {
      final parent = File(videoPath).parent;
      if (await parent.exists()) {
        searchDirs.add((parent, SubtitleDetectionSource.sidecarFolder));
      }
    }
    searchDirs.add((
      await StorageService.subtitlesDir,
      SubtitleDetectionSource.subtitlesFolder,
    ));
    searchDirs.add((
      await StorageService.importedVideoDir,
      SubtitleDetectionSource.sidecarFolder,
    ));

    final seenDirs = <String>{};
    DetectedSubtitle? bestMatch;
    var bestScore = -1;

    final langTokens = preferredLanguageCode == 'ar'
        ? const ['.ar', '_ar', '-ar', 'arabic', 'ara']
        : const ['.en', '_en', '-en', 'english', 'eng'];

    for (final (dir, source) in searchDirs) {
      if (!seenDirs.add(dir.path)) continue;
      if (!await dir.exists()) continue;

      List<FileSystemEntity> entities;
      try {
        entities = await dir.list(followLinks: false).toList();
      } catch (_) {
        continue;
      }

      for (final entity in entities) {
        if (entity is! File) continue;
        if (!isSupportedSubtitlePath(entity.path)) continue;

        final subStem =
            p.basenameWithoutExtension(entity.path).trim().toLowerCase();
        var score = -1;

        for (final stem in stems) {
          if (subStem == stem) {
            score = 100;
            break;
          }
          if (subStem.startsWith('$stem.') ||
              subStem.startsWith('${stem}_') ||
              subStem.startsWith('$stem-') ||
              subStem.startsWith('$stem ')) {
            final matchesLang = langTokens.any((tok) => subStem.contains(tok));
            final candidateScore = matchesLang ? 120 : 80;
            if (candidateScore > score) score = candidateScore;
          }
        }

        if (score > bestScore) {
          bestScore = score;
          bestMatch = DetectedSubtitle(
            path: entity.path,
            displayName: p.basename(entity.path),
            source: source,
          );
        }
      }
    }

    return bestMatch;
  }

  /// Picks a custom subtitle file from iOS Files and copies it into Documents/Subtitles
  /// so it persists across sessions without iOS temporary sandbox expiry.
  static Future<String?> pickAndCopySubtitleFile() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final sourcePath = picked?.files.single.path;
    if (sourcePath == null) return null;

    if (!isSupportedSubtitlePath(sourcePath)) {
      throw const FormatException(
        'Please select a valid subtitle file (.srt, .vtt, .ass, .ssa, or .sub).',
      );
    }

    final destDir = await StorageService.subtitlesDir;
    final ext = p.extension(sourcePath).replaceFirst('.', '').toLowerCase();
    final base = p.basenameWithoutExtension(sourcePath);
    final destPath = await StorageService.uniqueFilePath(destDir, base, ext);
    await File(sourcePath).copy(destPath);
    return destPath;
  }
}
