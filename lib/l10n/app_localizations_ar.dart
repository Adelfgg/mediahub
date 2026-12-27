// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ميديا هب';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get ok => 'موافق';

  @override
  String get save => 'حفظ';

  @override
  String get done => 'تم';

  @override
  String get delete => 'حذف';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get share => 'مشاركة';

  @override
  String get play => 'تشغيل';

  @override
  String get info => 'معلومات';

  @override
  String get add => 'إضافة';

  @override
  String get search => 'بحث';

  @override
  String get all => 'الكل';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ إلى الحافظة';

  @override
  String get close => 'إغلاق';

  @override
  String get refresh => 'تحديث';

  @override
  String get clear => 'مسح';

  @override
  String get select => 'تحديد';

  @override
  String selectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get permissionBlockedHint => 'تم رفض الوصول. فعّله من إعدادات iOS.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get allowAccess => 'السماح بالوصول';

  @override
  String importedAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count ملف',
      many: 'تم استيراد $count ملفًا',
      few: 'تم استيراد $count ملفات',
      two: 'تم استيراد ملفين',
      one: 'تم استيراد ملف واحد',
      zero: 'لم يتم استيراد أي ملف',
    );
    return '$_temp0';
  }

  @override
  String importedVideosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count فيديو',
      many: 'تم استيراد $count فيديو',
      few: 'تم استيراد $count فيديوهات',
      two: 'تم استيراد فيديوهين',
      one: 'تم استيراد فيديو واحد',
      zero: 'لم يتم استيراد أي فيديو',
    );
    return '$_temp0';
  }

  @override
  String get unsupportedFile => 'نوع ملف غير مدعوم';

  @override
  String get importFailed => 'فشل الاستيراد';

  @override
  String get importFromFiles => 'استيراد من الملفات';

  @override
  String get confirmDeleteTitle => 'حذف العنصر؟';

  @override
  String confirmDeleteBody(String name) {
    return 'سيتم حذف \"$name\" نهائيًا من ميديا هب.';
  }

  @override
  String get navVideos => 'الفيديو';

  @override
  String get navAudio => 'الصوت';

  @override
  String get navStreams => 'البث';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get photosPermissionTitle => 'الوصول إلى الفيديوهات';

  @override
  String get photosPermissionMessage =>
      'يحتاج ميديا هب إلى إذن الوصول إلى الصور لعرض وتشغيل وتحويل الفيديوهات الموجودة على جهازك.';

  @override
  String get limitedAccessBanner => 'يتم عرض الفيديوهات المحددة فقط.';

  @override
  String get changeSelection => 'تغيير التحديد';

  @override
  String get allVideos => 'كل الفيديوهات';

  @override
  String get importedVideos => 'المستوردة';

  @override
  String get noVideosTitle => 'لا توجد فيديوهات';

  @override
  String get noVideosMessage =>
      'ستظهر هنا فيديوهات مكتبة الصور أو المستوردة من تطبيق الملفات.';

  @override
  String get sortDate => 'التاريخ';

  @override
  String get sortName => 'الاسم';

  @override
  String get sortSize => 'الحجم';

  @override
  String get sortDuration => 'المدة';

  @override
  String get convertToAudio => 'تحويل إلى صوت';

  @override
  String batchConvert(int count) {
    return 'تحويل ($count)';
  }

  @override
  String get icloudDownloadTitle => 'جارٍ التنزيل من iCloud';

  @override
  String get icloudBadge => 'iCloud';

  @override
  String get videoResolution => 'الدقة';

  @override
  String get videoSource => 'المصدر';

  @override
  String get videoSourcePhotos => 'مكتبة الصور';

  @override
  String get videoSourceImported => 'ملف مستورد';

  @override
  String get videoSize => 'حجم الملف';

  @override
  String get videoDate => 'التاريخ';

  @override
  String get videoDuration => 'المدة';

  @override
  String get videoAvailability => 'الموقع';

  @override
  String get availableLocally => 'على هذا الـ iPhone';

  @override
  String get availableInCloud => 'مخزّن في iCloud';

  @override
  String get failedToLoadVideo => 'تعذّر تنزيل أو فتح هذا الفيديو.';

  @override
  String get converterTitle => 'تحويل إلى صوت';

  @override
  String convertingBatch(int count) {
    return 'تم تحديد $count فيديوهات';
  }

  @override
  String get outputFormat => 'الصيغة';

  @override
  String get engineNative => 'AVAsset الأصلي (سريع)';

  @override
  String get engineFfmpeg => 'FFmpeg صوتي';

  @override
  String get copyStreamLabel => 'نسخ مسار AAC الأصلي (فوري)';

  @override
  String get copyStreamHint =>
      'بدون إعادة ترميز عندما يكون الفيديو بصيغة AAC بالفعل.';

  @override
  String sourceCodecDetected(String codec) {
    return 'ترميز الصوت المكتشف: $codec';
  }

  @override
  String get bitrate => 'معدل البت';

  @override
  String get sampleRate => 'معدل العينات';

  @override
  String get trimSection => 'قص (اختياري)';

  @override
  String get trimStart => 'البداية';

  @override
  String get trimEnd => 'النهاية';

  @override
  String get outputFileName => 'اسم الملف الناتج';

  @override
  String get preserveMetadata => 'الاحتفاظ بالبيانات والغلاف';

  @override
  String get startConversion => 'بدء التحويل';

  @override
  String addToQueue(int count) {
    return 'إضافة $count إلى قائمة الانتظار';
  }

  @override
  String get conversionQueue => 'قائمة التحويل';

  @override
  String get activeAndQueued => 'النشطة وفي الانتظار';

  @override
  String get conversionHistory => 'السجل';

  @override
  String get clearFinished => 'مسح المكتملة';

  @override
  String get noConversionsTitle => 'لا توجد تحويلات بعد';

  @override
  String get noConversionsMessage =>
      'اضغط مطولًا على أي فيديو واختر \"تحويل إلى صوت\".';

  @override
  String get savedInFilesHint =>
      'يُحفظ في: الملفات ← على iPhone ← MediaHub ← Converted';

  @override
  String get statusQueued => 'في الانتظار';

  @override
  String get statusDownloading => 'جارٍ التنزيل من iCloud…';

  @override
  String get statusConverting => 'جارٍ التحويل…';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusFailed => 'فشل';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get openInAudio => 'تشغيل';

  @override
  String get tabMyAudio => 'ملفاتي الصوتية';

  @override
  String get tabMusicLibrary => 'الموسيقى';

  @override
  String get tabPlaylists => 'قوائم التشغيل';

  @override
  String get sourceConverted => 'محوّل';

  @override
  String get sourceImported => 'مستورد';

  @override
  String get noAudioTitle => 'لا توجد ملفات صوتية بعد';

  @override
  String get noAudioMessage =>
      'حوّل فيديو أو استورد ملفات صوتية من تطبيق الملفات.';

  @override
  String get musicPermissionTitle => 'الوصول إلى مكتبة الموسيقى';

  @override
  String get musicPermissionMessage =>
      'يمكن لميديا هب تصفح وتشغيل الأغاني المحمّلة الخالية من DRM من مكتبة الموسيقى.';

  @override
  String get musicSongs => 'الأغاني';

  @override
  String get musicAlbums => 'الألبومات';

  @override
  String get musicArtists => 'الفنانون';

  @override
  String get musicPlaylists => 'قوائم التشغيل';

  @override
  String get unavailableTrack => 'غير متاح';

  @override
  String get unavailableDrmReason =>
      'هذا المقطع محمي بنظام DRM أو مخزّن في سحابة Apple Music ولا يمكن تشغيله أو تحويله.';

  @override
  String get noMusicFound => 'لم يتم العثور على موسيقى على هذا الجهاز.';

  @override
  String get newPlaylist => 'قائمة تشغيل جديدة';

  @override
  String get playlistName => 'اسم القائمة';

  @override
  String get noPlaylistsTitle => 'لا توجد قوائم تشغيل';

  @override
  String get noPlaylistsMessage =>
      'أنشئ قائمة تشغيل لتجميع ملفاتك الصوتية وأغاني المكتبة.';

  @override
  String get addTracks => 'إضافة مقاطع';

  @override
  String get playAll => 'تشغيل الكل';

  @override
  String get shuffle => 'عشوائي';

  @override
  String get repeatOff => 'إيقاف التكرار';

  @override
  String get repeatAll => 'تكرار الكل';

  @override
  String get repeatOne => 'تكرار المقطع';

  @override
  String get sleepTimer => 'مؤقت النوم';

  @override
  String get sleepTimerOff => 'إيقاف';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get sleepTimerEndOfTrack => 'نهاية المقطع الحالي';

  @override
  String sleepTimerRemaining(String time) {
    return 'إيقاف بعد $time';
  }

  @override
  String get queue => 'التالي';

  @override
  String get nowPlaying => 'قيد التشغيل';

  @override
  String get playbackSpeed => 'السرعة';

  @override
  String get addToPlaylist => 'إضافة إلى قائمة';

  @override
  String get playNext => 'تشغيل التالي';

  @override
  String addedToPlaylist(String name) {
    return 'تمت الإضافة إلى $name';
  }

  @override
  String get addedToQueue => 'تمت الإضافة إلى قائمة التشغيل';

  @override
  String get emptyPlaylist => 'هذه القائمة فارغة. اضغط + لإضافة مقاطع.';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقطع',
      many: '$count مقطعًا',
      few: '$count مقاطع',
      two: 'مقطعان',
      one: 'مقطع واحد',
      zero: 'لا توجد مقاطع',
    );
    return '$_temp0';
  }

  @override
  String get renameTitle => 'إعادة تسمية';

  @override
  String get newName => 'الاسم الجديد';

  @override
  String get openUrlTitle => 'فتح رابط';

  @override
  String get openUrlSubtitle => 'HLS و TS و MP4 و MKV والمزيد';

  @override
  String get addM3uTitle => 'إضافة قائمة M3U';

  @override
  String get addM3uSubtitle => 'من رابط أو ملف محلي';

  @override
  String get addXtreamTitle => 'Xtream Codes';

  @override
  String get addXtreamSubtitle => 'قنوات مباشرة وأفلام ومسلسلات';

  @override
  String get favorites => 'المفضلة';

  @override
  String get recentlyWatched => 'شاهدتها مؤخرًا';

  @override
  String get m3uPlaylists => 'قوائم M3U';

  @override
  String get xtreamAccounts => 'حسابات Xtream';

  @override
  String get urlHistory => 'السجل';

  @override
  String get streamUrl => 'رابط البث';

  @override
  String get streamTitleOptional => 'العنوان (اختياري)';

  @override
  String get customHeaders => 'ترويسات HTTP مخصصة';

  @override
  String get userAgent => 'User-Agent';

  @override
  String get referrer => 'Referer';

  @override
  String get addHeader => 'إضافة ترويسة';

  @override
  String get liveStreamToggle => 'بث مباشر (إعادة اتصال تلقائية)';

  @override
  String get playStream => 'تشغيل البث';

  @override
  String get invalidUrl => 'أدخل رابط http/https صالحًا';

  @override
  String get playlistFromUrl => 'من رابط';

  @override
  String get playlistFromFile => 'استيراد ملف .m3u';

  @override
  String get playlistUrl => 'رابط القائمة';

  @override
  String get parsingPlaylist => 'جارٍ تحليل القائمة…';

  @override
  String channelsCount(int count) {
    return '$count قناة';
  }

  @override
  String get allGroups => 'كل المجموعات';

  @override
  String get chooseGroup => 'اختيار مجموعة';

  @override
  String get noChannelsFound => 'لا توجد قنوات تطابق البحث.';

  @override
  String playlistUpdated(int count) {
    return 'تم تحديث القائمة ($count قناة)';
  }

  @override
  String get serverUrl => 'رابط السيرفر (http://host:port)';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get accountLabel => 'اسم الحساب (اختياري)';

  @override
  String accountStatus(String status) {
    return 'الحالة: $status';
  }

  @override
  String expiresOn(String date) {
    return 'ينتهي: $date';
  }

  @override
  String get noExpiry => 'بلا تاريخ انتهاء';

  @override
  String get liveTv => 'البث المباشر';

  @override
  String get movies => 'الأفلام';

  @override
  String get series => 'المسلسلات';

  @override
  String seasonLabel(String number) {
    return 'الموسم $number';
  }

  @override
  String get episodes => 'الحلقات';

  @override
  String get cast => 'الطاقم';

  @override
  String get director => 'المخرج';

  @override
  String get genre => 'التصنيف';

  @override
  String get rating => 'التقييم';

  @override
  String get noStreamsYetTitle => 'أضف أول بث لك';

  @override
  String get noStreamsYetMessage =>
      'افتح رابطًا مباشرًا أو استورد قائمة M3U أو سجّل الدخول إلى سيرفر Xtream Codes.';

  @override
  String get loginFailed =>
      'تعذّر تسجيل الدخول. تحقق من رابط السيرفر والبيانات.';

  @override
  String get liveBadge => 'مباشر';

  @override
  String get buffering => 'جارٍ التحميل…';

  @override
  String reconnecting(int attempt, int max) {
    return 'إعادة الاتصال ($attempt/$max)…';
  }

  @override
  String get streamError => 'خطأ في التشغيل';

  @override
  String get reconnect => 'إعادة الاتصال';

  @override
  String get pip => 'صورة داخل صورة';

  @override
  String get pipUnsupportedFormat =>
      'ميزة PiP الأصلية على iOS تتطلب AVPlayer (صيغ HLS .m3u8 أو MP4 أو MOV). هذه الصيغة تعمل عبر libmpv.';

  @override
  String get audioTracks => 'المسارات الصوتية';

  @override
  String get subtitleTracks => 'الترجمة';

  @override
  String get subtitlesOff => 'إيقاف';

  @override
  String get loadExternalSubtitle => 'تحميل ترجمة خارجية .srt / .vtt';

  @override
  String get aspectRatio => 'نسبة العرض';

  @override
  String get fitContain => 'ملاءمة';

  @override
  String get fitCover => 'ملء (تكبير)';

  @override
  String get fitFill => 'تمديد';

  @override
  String get rotationLocked => 'تم قفل التدوير';

  @override
  String get rotationUnlocked => 'تم إلغاء قفل التدوير';

  @override
  String get brightness => 'السطوع';

  @override
  String get volume => 'الصوت';

  @override
  String get noTracksAvailable => 'لا توجد مسارات متاحة حاليًا.';

  @override
  String get appearanceSection => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'النظام';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'النظام';

  @override
  String get hapticFeedback => 'الاهتزاز التفاعلي';

  @override
  String get converterDefaultsSection => 'إعدادات المحوّل الافتراضية';

  @override
  String get defaultFormat => 'الصيغة الافتراضية';

  @override
  String get defaultBitrate => 'معدل البت الافتراضي';

  @override
  String get defaultSampleRate => 'معدل العينات الافتراضي';

  @override
  String get copyStreamDefault => 'تفضيل نسخ AAC مباشرة';

  @override
  String get playerDefaultsSection => 'إعدادات المشغّل الافتراضية';

  @override
  String get defaultSpeed => 'سرعة التشغيل الافتراضية';

  @override
  String get hardwareDecoder => 'فك التشفير بالعتاد';

  @override
  String get hardwareDecoderHint =>
      'يستخدم VideoToolbox لتشغيل أكثر سلاسة واستهلاك بطارية أقل.';

  @override
  String get autoReconnectLive => 'إعادة اتصال البث المباشر تلقائيًا';

  @override
  String get xtreamLiveFormat => 'صيغة بث Xtream المباشر';

  @override
  String get storageSection => 'التخزين';

  @override
  String get storageConverted => 'الصوتيات المحوّلة';

  @override
  String get storageImportedAudio => 'الصوتيات المستوردة';

  @override
  String get storageImportedVideos => 'الفيديوهات المستوردة';

  @override
  String get storageCache => 'الملفات المؤقتة وصور الكاش';

  @override
  String get storageTotal => 'الإجمالي المستخدم';

  @override
  String get clearCache => 'مسح الكاش';

  @override
  String get clearCacheHint =>
      'يحذف الملفات المؤقتة والصور المخزّنة دون حذف ملفاتك.';

  @override
  String get cacheCleared => 'تم مسح الكاش';

  @override
  String get aboutSection => 'حول التطبيق';

  @override
  String get viewLogs => 'عرض السجلات';

  @override
  String get noLogsYet => 'لا توجد سجلات بعد.';

  @override
  String get iosLimitations => 'قيود نظام iOS';

  @override
  String get limitationDrm =>
      'الأغاني المحمية بـ DRM من Apple Music والمقاطع السحابية لا يمكن تشغيلها أو تحويلها داخل تطبيقات الطرف الثالث.';

  @override
  String get limitationSandbox =>
      'يمنع iOS التطبيقات من فحص المجلدات العشوائية. استخدم مكتبة الصور أو الموسيقى أو الاستيراد من الملفات أو \"فتح في ميديا هب\".';

  @override
  String get limitationPip =>
      'ميزة صورة داخل صورة (PiP) الأصلية تعمل عبر AVPlayer (MP4/MOV/HLS .m3u8). روابط .ts و .mkv تعمل عبر libmpv بدون PiP.';

  @override
  String get limitationSideload =>
      'باستخدام حساب Apple مجاني، تنتهي صلاحية التطبيق كل 7 أيام ويجب إعادة توقيعه عبر Sideloadly أو AltStore (بحد أقصى 3 تطبيقات).';

  @override
  String get limitationIcloud =>
      'فيديوهات iCloud في مكتبة الصور يجب تنزيلها أولًا قبل التشغيل أو التحويل.';
}
