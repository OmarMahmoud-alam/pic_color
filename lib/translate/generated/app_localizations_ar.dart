// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Pic Color';

  @override
  String commonUpdateAvailable(String version) {
    return 'يتوفر إصدار جديد ($version) — حدّث التطبيق من المتجر';
  }

  @override
  String get commonRetry => 'حاول مرة أخرى';

  @override
  String get commonErrorTitle => 'حدث خطأ ما';

  @override
  String get commonLinkFailed => 'تعذر فتح هذا الرابط على جهازك';

  @override
  String get commonToastSuccessTitle => 'تمت العملية بنجاح';

  @override
  String get commonToastFailureTitle => 'حدث خطأ';

  @override
  String get commonToastInfoTitle => 'تنبيه';

  @override
  String get commonTimeJustNow => 'الآن';

  @override
  String commonTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String commonTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeYesterday => 'الأمس';

  @override
  String commonTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String get errorsServer => 'حدث خطأ في الخادم، حاول مرة أخرى لاحقاً';

  @override
  String get errorsValidation => 'البيانات المدخلة غير صحيحة';

  @override
  String get errorsUnauthorized => 'انتهت الجلسة، يرجى تسجيل الدخول مرة أخرى';

  @override
  String get errorsForbidden => 'لا تملك صلاحية القيام بهذا الإجراء';

  @override
  String get errorsNoInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorsNetwork => 'تعذر الاتصال بالخادم';

  @override
  String get errorsTimeout => 'انتهت مهلة الاتصال، حاول مرة أخرى';

  @override
  String get errorsCancelled => 'تم إلغاء الطلب';

  @override
  String get errorsUnknown => 'حدث خطأ غير متوقع، حاول مرة أخرى';

  @override
  String get onboardingTitle1 => 'ضاعف أرباحك وعملائك';

  @override
  String get onboardingSubtitle1 =>
      'تابع طلبات التنظيف والغسيل الجديدة مباشرة من التطبيق وابدأ العمل بضغطة واحدة.';

  @override
  String get onboardingTitle2 => 'اقبل أو ارفض بسهولة';

  @override
  String get onboardingSubtitle2 =>
      'راجع تفاصيل كل طلب وحدد ما إذا كان يناسبك بضغطة واحدة.';

  @override
  String get onboardingTitle3 => 'تابع حالة الطلبات';

  @override
  String get onboardingSubtitle3 =>
      'حدّث حالة الطلب من البداية وحتى اكتمال الخدمة وأبقِ العملاء على اطلاع.';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingLogin => 'تسجيل الدخول';

  @override
  String get verifyTitle => 'تأكيد تسجيل الدخول';

  @override
  String get verifySubtitle =>
      'أدخل رمز التحقق المكون من 6 أرقام لتسجيل الدخول إلى حسابك';

  @override
  String get verifyIncompleteCode => 'يرجى إدخال الرمز كاملاً';

  @override
  String get verifyInvalidCode => 'الرمز غير صحيح، حاول مرة أخرى';

  @override
  String get verifyVerify => 'تأكيد الرمز';

  @override
  String get verifyResendPrompt => 'ما جاك الرمز؟';

  @override
  String get verifyResendCode => 'إعادة الإرسال';

  @override
  String verifyResendIn(int seconds) {
    return 'يمكنك إعادة الإرسال خلال $seconds ثانية';
  }

  @override
  String get verifyCodeResent => 'تم إعادة إرسال الرمز';

  @override
  String get verifyResendFailed => 'فشل إعادة إرسال الرمز، حاول مرة أخرى';

  @override
  String get verifySuccessTitle => 'تم التحقق بنجاح';

  @override
  String get verifySuccessSubtitle => 'جاري تجهيز حسابك...';

  @override
  String get homeTitle => 'Pic Color';

  @override
  String get formRequired => 'هذا الحقل مطلوب';

  @override
  String get formSelect => 'اختر';

  @override
  String get formSelectDate => 'اختر التاريخ';

  @override
  String get formSelectLocation => 'اختر الموقع';

  @override
  String get formUseCurrentLocation => 'استخدام موقعي الحالي';

  @override
  String get formChooseImage => 'اختر صورة';

  @override
  String get formChooseFile => 'اختر ملف';

  @override
  String get formCamera => 'الكاميرا';

  @override
  String get formGallery => 'المعرض';

  @override
  String get formRemove => 'إزالة';

  @override
  String get formSearch => 'بحث';

  @override
  String get formShowPassword => 'إظهار كلمة المرور';

  @override
  String get formHidePassword => 'إخفاء كلمة المرور';

  @override
  String get formChange => 'تغيير';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsThemeSystem => 'حسب النظام';

  @override
  String get errorsPlatform => 'حصلت مشكلة في الموبايل، جرّب تاني';

  @override
  String get errorsPermissionDenied => 'الصلاحية ما اتوافقش عليها';

  @override
  String get errorsNotRunning => 'الفقاعة العائمة مش شغالة';

  @override
  String get errorsCaptureFailed => 'معرفناش نصوّر الشاشة، جرّب تاني';

  @override
  String get errorsServiceDisabled =>
      'فحص العناصر مقفول من إعدادات Accessibility';

  @override
  String get permissionsTitle => 'أهلاً في Pic Color';

  @override
  String get overlayBubbleTitle => 'الفقاعة';

  @override
  String get inspectorTitle => 'الشاشة المتجمّدة';

  @override
  String get homeBubbleRunning => 'الفقاعة شغالة';

  @override
  String get homeBubbleStopped => 'الفقاعة مقفولة';

  @override
  String get homeBubbleStarting => 'الفقاعة بتشتغل…';

  @override
  String get homeBubbleHint => 'دوس عليها من أي تطبيق عشان تقرا ألوانه';

  @override
  String get homeBubbleReady => 'جاهزة';

  @override
  String get homeRecentTitle => 'آخر الألوان';

  @override
  String get homeRecentEmpty => 'الألوان اللي هتختارها هتظهر هنا';

  @override
  String get homeMissingPermission => 'فيه صلاحية مطلوبة اتقفلت';

  @override
  String get overlayBubbleBlockedTitle => 'الشاشة دي طلعت سودا';

  @override
  String get overlayBubbleBlockedMessage =>
      'يا إما التطبيق ده مانع التصوير (زي البنوك والفيديوهات)، يا إما انت اخترت مشاركة تطبيق واحد بس وانت بتوافق على التصوير. اقفل الفقاعة وشغّلها تاني، واختار الشاشة كلها.';

  @override
  String get overlayBubbleConsentTitle => 'محتاجين نصوّر الشاشة';

  @override
  String get overlayBubbleConsentMessage =>
      'Pic Color بيقرا الألوان من صورة واحدة ثابتة للشاشة، ومفيش أي حاجة بتطلع من موبايلك.';

  @override
  String get overlayBubbleFailedTitle => 'معرفناش نقرا الشاشة';

  @override
  String get overlayBubbleTryAgain => 'جرّب تاني';

  @override
  String get overlayBubbleClose => 'اقفل';

  @override
  String get inspectorFrozen => 'متجمّدة';

  @override
  String get inspectorCaptureAgain => 'صوّر تاني';

  @override
  String get inspectorClose => 'اقفل';

  @override
  String get inspectorModePicker => 'قطّارة';

  @override
  String get inspectorModePalette => 'باليتة';

  @override
  String get inspectorModePins => 'دبابيس';

  @override
  String get permissionsSubtitle =>
      'محتاجين كام صلاحية عشان الفقاعة تشتغل فوق أي تطبيق وتقرا ألوانه.';

  @override
  String get permissionsOverlayTitle => 'العرض فوق التطبيقات';

  @override
  String get permissionsOverlayReason => 'عشان الفقاعة تظهر فوق أي تطبيق';

  @override
  String get permissionsNotificationsTitle => 'الإشعارات';

  @override
  String get permissionsNotificationsReason =>
      'الإشعار الدايم بيخلّي الفقاعة شغالة في الخلفية';

  @override
  String get permissionsUsageTitle => 'اسم التطبيق (اختياري)';

  @override
  String get permissionsUsageReason => 'عشان نعرف كل لون جه منين';

  @override
  String get permissionsCaptureNote =>
      'تصوير الشاشة هيتطلب منك أول مرة تدوس على الفقاعة في كل جلسة.';

  @override
  String get permissionsPrivacy =>
      'كل حاجة بتتعالج على موبايلك، ومفيش صور بتطلع برّه.';

  @override
  String get permissionsAllow => 'اسمح';

  @override
  String get permissionsStart => 'ابدأ';

  @override
  String get permissionsStartHint => 'اسمح بالصلاحيات المطلوبة عشان تكمّل';

  @override
  String get permissionsGranted => 'مسموح';

  @override
  String get permissionsLoadFailed => 'مقدرناش نقرا الصلاحيات. جرّب تاني.';

  @override
  String get pickerCopy => 'انسخ';

  @override
  String get pickerCopied => 'اتنسخ';

  @override
  String get pickerFormatHint => 'دوس على القيمة عشان تغيّر الصيغة';

  @override
  String get pickerContrast => 'التباين';

  @override
  String get pickerOnWhite => 'أبيض';

  @override
  String get pickerOnBlack => 'أسود';

  @override
  String get pickerNudgeUp => 'بكسل لفوق';

  @override
  String get pickerNudgeDown => 'بكسل لتحت';

  @override
  String get pickerNudgeLeft => 'بكسل للشمال';

  @override
  String get pickerNudgeRight => 'بكسل لليمين';

  @override
  String pickerPosition(int x, int y) {
    return 'مكان البكسل $x، $y';
  }

  @override
  String get pickerSave => 'احفظ في المكتبة';

  @override
  String get pickerSaved => 'اتحفظ في المكتبة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLibrary => 'المكتبة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeViewAll => 'عرض الكل';

  @override
  String get libraryTitle => 'المكتبة';

  @override
  String get libraryAll => 'الكل';

  @override
  String get libraryFavorites => 'المفضلة';

  @override
  String get libraryPalettes => 'باليتات';

  @override
  String get libraryHistory => 'السجل';

  @override
  String get librarySearchHint => 'دوّر بالكود أو التطبيق أو الملاحظة';

  @override
  String get librarySearch => 'دوّر';

  @override
  String get libraryGroupByApp => 'حسب التطبيق';

  @override
  String get libraryGroupByDate => 'حسب التاريخ';

  @override
  String get libraryUnknownApp => 'غير معروف';

  @override
  String get libraryEmptyTitle => 'لسه مفيش ألوان محفوظة';

  @override
  String get libraryEmptyMessage =>
      'دوس على الفقاعة فوق أي تطبيق، واحفظ اللون من المفتّش.';

  @override
  String get librarySearchEmpty => 'مفيش ألوان بالبحث ده';

  @override
  String get libraryFavoritesEmpty => 'لسه مفيش ألوان في المفضلة';

  @override
  String get libraryHistoryEmptyTitle => 'السجل فاضي';

  @override
  String get libraryHistoryEmptyMessage =>
      'آخر 50 لون اخترتهم هيظهروا هنا، حتى اللي ما اتحفظش.';

  @override
  String get libraryPalettesEmptyTitle => 'لسه مفيش باليتات محفوظة';

  @override
  String get libraryPalettesEmptyMessage =>
      'افتح وضع الباليتة في المفتّش واحفظ ألوان الشاشة كلها مرة واحدة.';

  @override
  String get libraryCopy => 'انسخ';

  @override
  String get libraryCopied => 'اتنسخ';

  @override
  String get libraryShare => 'شارك';

  @override
  String get libraryEditNote => 'عدّل الملاحظة';

  @override
  String get libraryNoteHint => 'اكتب ملاحظة';

  @override
  String get librarySaveNote => 'احفظ';

  @override
  String get libraryCancel => 'إلغاء';

  @override
  String get libraryDelete => 'امسح';

  @override
  String get libraryDeleted => 'اتمسح اللون';

  @override
  String get libraryUndo => 'تراجع';

  @override
  String get libraryFavorite => 'ضيف للمفضلة';

  @override
  String get libraryUnfavorite => 'شيل من المفضلة';

  @override
  String get librarySaveFromHistory => 'احفظ في المكتبة';

  @override
  String get librarySavedFromHistory => 'اتحفظ في المكتبة';

  @override
  String get libraryActionFailed => 'مقدرناش نعمل ده. جرّب تاني.';

  @override
  String get paletteTitle => 'باليتة الشاشة';

  @override
  String paletteCount(int count) {
    return '$count ألوان';
  }

  @override
  String get paletteSave => 'احفظ الباليتة';

  @override
  String get paletteSaved => 'اتحفظت الباليتة';

  @override
  String get paletteLoading => 'بنطلّع ألوان الشاشة';

  @override
  String get paletteFailed => 'مقدرناش نطلّع الألوان. صوّر تاني.';

  @override
  String get paletteSaveSwatch => 'احفظ اللون ده';

  @override
  String get paletteSwatchSaved => 'اتحفظ';

  @override
  String libraryPaletteSubtitle(String app, int count) {
    return '$app، $count ألوان';
  }

  @override
  String get libraryPaletteDeleted => 'اتمسحت الباليتة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsFormatSection => 'صيغة النسخ';

  @override
  String get settingsBubbleSection => 'الفقاعة';

  @override
  String get settingsBubbleSize => 'مقاس الفقاعة';

  @override
  String get settingsBubbleSmall => 'صغير';

  @override
  String get settingsBubbleMedium => 'متوسط';

  @override
  String get settingsBubbleLarge => 'كبير';

  @override
  String get settingsHaptics => 'رجّة خفيفة';

  @override
  String get settingsHapticsHint => 'اهتزاز صغير لما تحفظ أو تنسخ';

  @override
  String get settingsReopenLastMode => 'افتح على آخر وضع';

  @override
  String get settingsReopenLastModeHint => 'المفتّش يفتح على آخر وضع استخدمته';

  @override
  String get settingsPaletteSection => 'الباليتة';

  @override
  String get settingsPaletteSize => 'عدد ألوان الباليتة';

  @override
  String settingsPaletteSizeValue(int count) {
    return '$count ألوان';
  }

  @override
  String get settingsLanguageSection => 'اللغة';

  @override
  String get settingsPrivacySection => 'الخصوصية';

  @override
  String get settingsClearHistory => 'امسح السجل';

  @override
  String get settingsClearHistoryHint => 'آخر 50 لون، والمحفوظ مش هيتمسح';

  @override
  String get settingsHistoryCleared => 'اتمسح السجل';

  @override
  String get settingsAboutSection => 'عن التطبيق';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get settingsPrivacyNote =>
      'كل حاجة بتتعالج على موبايلك، ومفيش صور بتطلع برّه.';

  @override
  String get settingsSaveFailed => 'مقدرناش نحفظ الإعداد ده. جرّب تاني.';

  @override
  String get paletteShowAll => 'كل الألوان';

  @override
  String paletteShowTop(int count) {
    return 'أهم $count';
  }

  @override
  String get pinsLoading => 'بنحط الدبابيس على الألوان';

  @override
  String get pinsFailed => 'مقدرناش نحدد الألوان. صوّر تاني.';

  @override
  String get pinsEmpty => 'مفيش ألوان واضحة نحط عليها دبابيس';

  @override
  String get pinsHint => 'دوس على دبوس ينوّر لونه، ودوس مطوّل ينسخه';

  @override
  String get pinCopied => 'اتنسخ';

  @override
  String get highlightThreshold => 'الحساسية';

  @override
  String highlightLit(String percent) {
    return 'منوّر $percent من الشاشة';
  }

  @override
  String get highlightOff => 'اقفل التنوير';

  @override
  String get highlightLoading => 'بننوّر اللون';

  @override
  String get paletteHighlight => 'نوّر اللون ده على الشاشة';

  @override
  String get contrastOpen => 'افحص التباين';

  @override
  String get contrastTitle => 'فحص التباين';

  @override
  String get contrastText => 'النص';

  @override
  String get contrastBackground => 'الخلفية';

  @override
  String get contrastBackgroundHint => 'حرّك القطّارة على الخلفية';

  @override
  String get contrastAaNormal => 'AA نص عادي';

  @override
  String get contrastAaLarge => 'AA نص كبير';

  @override
  String get contrastAaaNormal => 'AAA نص عادي';

  @override
  String get contrastAaaLarge => 'AAA نص كبير';

  @override
  String get contrastUi => 'عناصر الواجهة';

  @override
  String get contrastPass => 'ناجح';

  @override
  String get contrastFail => 'فاشل';

  @override
  String get contrastPreview => 'نص تجريبي بالألوان دي';

  @override
  String get contrastSuggestion => 'أقرب لون للنص ينجح AA';

  @override
  String get contrastNoSuggestion =>
      'مفيش درجة من اللون ده تنجح على الخلفية دي';

  @override
  String get contrastUseCurrent => 'خلّي اللي تحت القطّارة هو النص';

  @override
  String get contrastClose => 'اقفل الفحص';

  @override
  String get detailsTitle => 'تفاصيل اللون';

  @override
  String get detailsOpen => 'تفاصيل';

  @override
  String get detailsFormats => 'الصيغ';

  @override
  String get detailsNames => 'الاسم';

  @override
  String detailsDescribed(String hue, String tone) {
    return '$hue $tone';
  }

  @override
  String get detailsCssName => 'اسم CSS';

  @override
  String get detailsMaterial => 'أقرب لون Material';

  @override
  String get detailsTailwind => 'أقرب لون Tailwind';

  @override
  String get detailsShades => 'الدرجات';

  @override
  String get detailsHarmonies => 'ألوان بتليق عليه';

  @override
  String get detailsComplementary => 'المكمّل';

  @override
  String get detailsTriadic => 'التلاتي';

  @override
  String get detailsAnalogous => 'المتجاور';

  @override
  String get detailsCompare => 'قارن بلون تاني';

  @override
  String get detailsCompareHint => 'اكتب كود HEX أو اختار لون محفوظ';

  @override
  String get detailsCompareInvalid => 'الكود ده مش صح';

  @override
  String get detailsSame => 'نفس اللون للعين';

  @override
  String get detailsClose => 'قريبين';

  @override
  String get detailsDifferent => 'مختلفين';

  @override
  String detailsDeltaE(String value) {
    return 'ΔE $value';
  }

  @override
  String get detailsSeed => 'ثيم Material 3 منه';

  @override
  String get detailsSeedLight => 'فاتح';

  @override
  String get detailsSeedDark => 'غامق';

  @override
  String get detailsSeedExport => 'صدّر الثيم';

  @override
  String detailsCopied(String value) {
    return 'اتنسخ: $value';
  }

  @override
  String get detailsTapToCopy => 'دوس على أي لون أو كود عشان تنسخه';

  @override
  String get colorHueRed => 'أحمر';

  @override
  String get colorHueOrange => 'برتقالي';

  @override
  String get colorHueYellow => 'أصفر';

  @override
  String get colorHueLime => 'أخضر ليموني';

  @override
  String get colorHueGreen => 'أخضر';

  @override
  String get colorHueTeal => 'أخضر مزرق';

  @override
  String get colorHueCyan => 'فيروزي';

  @override
  String get colorHueBlue => 'أزرق';

  @override
  String get colorHueIndigo => 'نيلي';

  @override
  String get colorHuePurple => 'بنفسجي';

  @override
  String get colorHuePink => 'وردي';

  @override
  String get colorHueBrown => 'بني';

  @override
  String get colorHueGray => 'رمادي';

  @override
  String get colorHueBlack => 'أسود';

  @override
  String get colorHueWhite => 'أبيض';

  @override
  String get colorToneLight => 'فاتح';

  @override
  String get colorToneDark => 'غامق';

  @override
  String get colorTonePale => 'باهت';

  @override
  String get colorToneDeep => 'صريح';

  @override
  String get exportTitle => 'تصدير';

  @override
  String get exportOpen => 'صدّر';

  @override
  String get exportRoles => 'الأدوار';

  @override
  String get exportRolesHint => 'دوس على اللون عشان تغيّر دوره';

  @override
  String get exportNoRole => 'من غير دور';

  @override
  String get exportFormat => 'الصيغة';

  @override
  String get exportImage => 'صورة PNG';

  @override
  String get exportCopy => 'انسخ';

  @override
  String get exportShare => 'شارك';

  @override
  String get exportCopied => 'اتنسخ الكود';

  @override
  String get exportFailed => 'معرفناش نصدّر، جرّب تاني';

  @override
  String get exportMissing => 'الباليتة دي مش موجودة';

  @override
  String exportSeedName(String value) {
    return 'ثيم من $value';
  }

  @override
  String get collectionsTitle => 'المجموعات';

  @override
  String get collectionsEmpty => 'لسه معملتش مجموعات';

  @override
  String get collectionsEmptyHint =>
      'اعمل مجموعة، وبعدين ضيف لها ألوان من المكتبة';

  @override
  String get collectionsNew => 'مجموعة جديدة';

  @override
  String get collectionsName => 'اسم المجموعة';

  @override
  String get collectionsRename => 'غيّر الاسم';

  @override
  String get collectionsDelete => 'امسح المجموعة';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'تمسح $name؟ الألوان هتفضل في المكتبة.';
  }

  @override
  String collectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لون',
      many: '$count لون',
      few: '$count ألوان',
      two: 'لونين',
      one: 'لون واحد',
      zero: 'فاضية',
    );
    return '$_temp0';
  }

  @override
  String get collectionsSave => 'احفظ';

  @override
  String get collectionsCancel => 'إلغاء';

  @override
  String get collectionsCreate => 'اعمل';

  @override
  String get collectionsDragHint => 'اسحب أي مجموعة عشان ترتّبهم';

  @override
  String get collectionsColorsEmpty => 'المجموعة دي فاضية';

  @override
  String get collectionsColorsEmptyHint =>
      'من المكتبة، دوس على لون واختار أضف لمجموعة';

  @override
  String get collectionsRemove => 'شيل من المجموعة';

  @override
  String get collectionsAddTo => 'أضف لمجموعة';

  @override
  String get collectionsPickerTitle => 'اختار المجموعات';

  @override
  String get collectionsSaved => 'اتحفظ';

  @override
  String get collectionsFailed => 'حصلت مشكلة، جرّب تاني';

  @override
  String get inspectorModeTools => 'أدوات';

  @override
  String get toolsGradient => 'تدرّج';

  @override
  String get toolsRuler => 'مسطرة';

  @override
  String get toolsGrid => 'شبكة';

  @override
  String get toolsGradientHint => 'اسحب خط على التدرّج من أوله لآخره';

  @override
  String get toolsGradientSolid => 'ده لون واحد، مش تدرّج';

  @override
  String get toolsWorking => 'بنحسب...';

  @override
  String get toolsCopyFlutter => 'انسخ Flutter';

  @override
  String get toolsCopyCss => 'انسخ CSS';

  @override
  String get toolsCopied => 'اتنسخ الكود';

  @override
  String get toolsRulerHint =>
      'دوس على عنصرين تقيس المسافة بينهم، أو اسحب خط حر';

  @override
  String toolsElement(String index, String size) {
    return 'عنصر $index: $size';
  }

  @override
  String toolsGap(String horizontal, String vertical) {
    return 'المسافة: أفقي $horizontal · رأسي $vertical';
  }

  @override
  String toolsLine(String length, String dx, String dy) {
    return 'الخط: $length (أفقي $dx · رأسي $dy)';
  }

  @override
  String get toolsGridSize => 'المقاس';

  @override
  String get toolsGridOpacity => 'الشفافية';

  @override
  String get toolsVision => 'رؤية';

  @override
  String get toolsVisionHint => 'دوس على أي لون تشوفه قبل وبعد';

  @override
  String toolsVisionProbe(String before, String after) {
    return '$before ← $after';
  }

  @override
  String get visionProtanopia => 'بروتان (أحمر)';

  @override
  String get visionDeuteranopia => 'ديوتران (أخضر)';

  @override
  String get visionTritanopia => 'تريتان (أزرق)';

  @override
  String get visionAchromatopsia => 'من غير ألوان';

  @override
  String get exportDark => 'نسخة Dark';

  @override
  String get exportDarkHint => 'نفس الألوان بإضاءة مقلوبة، وكلها بتعدّي AA';

  @override
  String get exportMood => 'المزاج';

  @override
  String get moodWarm => 'دافية';

  @override
  String get moodCool => 'باردة';

  @override
  String get moodNeutral => 'محايدة';

  @override
  String get moodCalm => 'هادية';

  @override
  String get moodVivid => 'صارخة';

  @override
  String get moodLight => 'فاتحة';

  @override
  String get moodDark => 'غامقة';

  @override
  String get moodBalanced => 'متوسطة';

  @override
  String get homeGalleryTitle => 'من صورة أو الكاميرا';

  @override
  String get homeGalleryHint =>
      'افتح صورة من المعرض أو صوّر بالكاميرا، واستخدم القطّارة والباليتة والأدوات عليها';

  @override
  String get homeGalleryOpen => 'افتح صورة';

  @override
  String get homeGalleryFailed => 'ماقدرناش نفتح الصورة دي';

  @override
  String get sourceGallery => 'صورة من المعرض';

  @override
  String get libraryPinWidget => 'ثبّتها على الويدجت';

  @override
  String get libraryUnpinWidget => 'شيلها من الويدجت';

  @override
  String get libraryPinned => 'اتثبّتت على الويدجت';

  @override
  String get diffTitle => 'قارن الإصدارات';

  @override
  String get diffOpen => 'قارن بإصدار تاني';

  @override
  String get diffEmpty => 'مفيش باليتة تانية من نفس التطبيق';

  @override
  String get diffEmptyHint =>
      'بعد ما التطبيق يتحدّث، احفظ باليتة منه تاني وقارن';

  @override
  String get diffAgainst => 'قارن بـ';

  @override
  String get diffNoVersion => 'من غير إصدار';

  @override
  String diffSummary(int changed, int added, int removed, int same) {
    return '$changed اتغيّر · $added جديد · $removed اتشال · $same زي ما هو';
  }

  @override
  String get diffChanged => 'اتغيّر';

  @override
  String get diffAdded => 'جديد';

  @override
  String get diffRemoved => 'اتشال';

  @override
  String get diffSame => 'زي ما هو';

  @override
  String get diffMissing => 'الباليتة دي اتمسحت';

  @override
  String get settingsShake => 'التقاط بالهزّة';

  @override
  String get settingsShakeHint =>
      'هزّ الموبايل والفقاعة شغالة بدل ما تدوس عليها';

  @override
  String get settingsSpeak => 'انطق اسم اللون';

  @override
  String get settingsSpeakHint => 'القطّارة بتقول اسم اللون لما تشيل صباعك';

  @override
  String get settingsSpeakNoVoice =>
      'مفيش صوت أوفلاين للغة دي على الجهاز، نزّله من إعدادات تحويل النص لكلام';

  @override
  String get settingsSpeakGetVoice => 'نزّل صوت';

  @override
  String get commonListSeparator => '، ';

  @override
  String get sourceCamera => 'الكاميرا';

  @override
  String get homeCameraOpen => 'الكاميرا';

  @override
  String get cameraTitle => 'الكاميرا';

  @override
  String get cameraFreeze => 'جمّد الصورة';

  @override
  String get cameraHint =>
      'وجّه الدايرة على اللون، ودوس عشان تجمّد الصورة وتفتحها في المفتّش';

  @override
  String get cameraDenied => 'التطبيق محتاج إذن الكاميرا عشان يقرأ ألوانها';

  @override
  String get cameraUnavailable => 'مقدرناش نفتح الكاميرا';

  @override
  String get cameraOpenSettings => 'افتح الإعدادات';

  @override
  String get cameraRetry => 'جرّب تاني';

  @override
  String get cameraFreezeFailed => 'مقدرناش نجمّد الصورة، جرّب تاني';
}
