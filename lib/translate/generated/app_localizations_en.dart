// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pic Color';

  @override
  String commonUpdateAvailable(String version) {
    return 'A new version ($version) is available — update from the store';
  }

  @override
  String get commonRetry => 'Try Again';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonLinkFailed => 'Couldn\'t open this link on your device';

  @override
  String get commonToastSuccessTitle => 'Done successfully';

  @override
  String get commonToastFailureTitle => 'Something went wrong';

  @override
  String get commonToastInfoTitle => 'Heads up';

  @override
  String get commonTimeJustNow => 'Just now';

  @override
  String commonTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String commonTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeYesterday => 'Yesterday';

  @override
  String commonTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get errorsServer => 'A server error occurred, please try again later';

  @override
  String get errorsValidation => 'The submitted data is invalid';

  @override
  String get errorsUnauthorized =>
      'Your session has expired, please sign in again';

  @override
  String get errorsForbidden => 'You don\'t have permission to do this';

  @override
  String get errorsNoInternet => 'No internet connection';

  @override
  String get errorsNetwork => 'Couldn\'t reach the server';

  @override
  String get errorsTimeout => 'The connection timed out, please try again';

  @override
  String get errorsCancelled => 'The request was cancelled';

  @override
  String get errorsUnknown => 'An unexpected error occurred, please try again';

  @override
  String get onboardingTitle1 => 'Double your profits and customers';

  @override
  String get onboardingSubtitle1 =>
      'Track new cleaning and laundry requests straight from the app and start working with one tap.';

  @override
  String get onboardingTitle2 => 'Accept or decline with ease';

  @override
  String get onboardingSubtitle2 =>
      'Review each request\'s details and decide if it suits you with one tap.';

  @override
  String get onboardingTitle3 => 'Track order status';

  @override
  String get onboardingSubtitle3 =>
      'Update the order status from start to finish and keep customers in the loop.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingLogin => 'Sign In';

  @override
  String get verifyTitle => 'Confirm Sign In';

  @override
  String get verifySubtitle =>
      'Enter the 6-digit verification code to sign in to your account';

  @override
  String get verifyIncompleteCode => 'Please enter the full code';

  @override
  String get verifyInvalidCode => 'Invalid code, please try again';

  @override
  String get verifyVerify => 'Confirm Code';

  @override
  String get verifyResendPrompt => 'Didn\'t get the code?';

  @override
  String get verifyResendCode => 'Resend';

  @override
  String verifyResendIn(int seconds) {
    return 'You can resend in $seconds seconds';
  }

  @override
  String get verifyCodeResent => 'Code resent successfully';

  @override
  String get verifyResendFailed => 'Failed to resend code, please try again';

  @override
  String get verifySuccessTitle => 'Verified Successfully';

  @override
  String get verifySuccessSubtitle => 'Setting up your account...';

  @override
  String get homeTitle => 'Pic Color';

  @override
  String get formRequired => 'This field is required';

  @override
  String get formSelect => 'Select';

  @override
  String get formSelectDate => 'Select date';

  @override
  String get formSelectLocation => 'Select location';

  @override
  String get formUseCurrentLocation => 'Use my current location';

  @override
  String get formChooseImage => 'Choose image';

  @override
  String get formChooseFile => 'Choose file';

  @override
  String get formCamera => 'Camera';

  @override
  String get formGallery => 'Gallery';

  @override
  String get formRemove => 'Remove';

  @override
  String get formSearch => 'Search';

  @override
  String get formShowPassword => 'Show password';

  @override
  String get formHidePassword => 'Hide password';

  @override
  String get formChange => 'Change';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get errorsPlatform =>
      'Something went wrong on the device, please try again';

  @override
  String get errorsPermissionDenied => 'Permission was not granted';

  @override
  String get errorsNotRunning => 'The floating bubble is not running';

  @override
  String get errorsCaptureFailed =>
      'Couldn\'t capture the screen, please try again';

  @override
  String get errorsServiceDisabled =>
      'Element inspection is turned off in Accessibility settings';

  @override
  String get permissionsTitle => 'Welcome to Pic Color';

  @override
  String get overlayBubbleTitle => 'Bubble';

  @override
  String get inspectorTitle => 'Frozen screen';

  @override
  String get homeBubbleRunning => 'The bubble is on';

  @override
  String get homeBubbleStopped => 'The bubble is off';

  @override
  String get homeBubbleStarting => 'Starting the bubble…';

  @override
  String get homeBubbleHint => 'Tap it in any app to read its colors';

  @override
  String get homeBubbleReady => 'Ready';

  @override
  String get homeRecentTitle => 'Latest colors';

  @override
  String get homeRecentEmpty => 'Colors you pick will show up here';

  @override
  String get homeMissingPermission => 'A required permission is off';

  @override
  String get overlayBubbleBlockedTitle => 'This screen came out black';

  @override
  String get overlayBubbleBlockedMessage =>
      'Either this app blocks screen capture (banks, streaming), or only one app was shared when you allowed capture. Stop and start the bubble, then choose the entire screen.';

  @override
  String get overlayBubbleConsentTitle => 'Screen capture is needed';

  @override
  String get overlayBubbleConsentMessage =>
      'Pic Color reads colors from one still picture of your screen. Nothing leaves your phone.';

  @override
  String get overlayBubbleFailedTitle => 'Couldn\'t read the screen';

  @override
  String get overlayBubbleTryAgain => 'Try again';

  @override
  String get overlayBubbleClose => 'Close';

  @override
  String get inspectorFrozen => 'Frozen';

  @override
  String get inspectorCaptureAgain => 'Capture again';

  @override
  String get inspectorClose => 'Close';

  @override
  String get inspectorModePicker => 'Picker';

  @override
  String get inspectorModePalette => 'Palette';

  @override
  String get inspectorModePins => 'Pins';

  @override
  String get permissionsSubtitle =>
      'A few permissions let the bubble work over any app and read its colors.';

  @override
  String get permissionsOverlayTitle => 'Display over other apps';

  @override
  String get permissionsOverlayReason => 'So the bubble can float over any app';

  @override
  String get permissionsNotificationsTitle => 'Notifications';

  @override
  String get permissionsNotificationsReason =>
      'The ongoing notification keeps the bubble running';

  @override
  String get permissionsUsageTitle => 'App name (optional)';

  @override
  String get permissionsUsageReason =>
      'So we know which app each color came from';

  @override
  String get permissionsCaptureNote =>
      'Screen capture is asked the first time you tap the bubble in each session.';

  @override
  String get permissionsPrivacy =>
      'Everything is processed on your phone. No picture ever leaves it.';

  @override
  String get permissionsAllow => 'Allow';

  @override
  String get permissionsStart => 'Start';

  @override
  String get permissionsStartHint =>
      'Allow the required permissions to continue';

  @override
  String get permissionsGranted => 'Allowed';

  @override
  String get permissionsLoadFailed =>
      'Could not read the permissions. Try again.';

  @override
  String get pickerCopy => 'Copy';

  @override
  String get pickerCopied => 'Copied';

  @override
  String get pickerFormatHint => 'Tap the value to change the format';

  @override
  String get pickerContrast => 'Contrast';

  @override
  String get pickerOnWhite => 'White';

  @override
  String get pickerOnBlack => 'Black';

  @override
  String get pickerNudgeUp => 'One pixel up';

  @override
  String get pickerNudgeDown => 'One pixel down';

  @override
  String get pickerNudgeLeft => 'One pixel left';

  @override
  String get pickerNudgeRight => 'One pixel right';

  @override
  String pickerPosition(int x, int y) {
    return 'Pixel $x, $y';
  }

  @override
  String get pickerSave => 'Save to library';

  @override
  String get pickerSaved => 'Saved to library';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeViewAll => 'View all';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryAll => 'All';

  @override
  String get libraryFavorites => 'Favorites';

  @override
  String get libraryPalettes => 'Palettes';

  @override
  String get libraryHistory => 'History';

  @override
  String get librarySearchHint => 'Search by code, app or note';

  @override
  String get librarySearch => 'Search';

  @override
  String get libraryGroupByApp => 'By app';

  @override
  String get libraryGroupByDate => 'By date';

  @override
  String get libraryUnknownApp => 'Unknown';

  @override
  String get libraryEmptyTitle => 'No saved colors yet';

  @override
  String get libraryEmptyMessage =>
      'Tap the bubble over any app and save a color from the inspector.';

  @override
  String get librarySearchEmpty => 'No colors match this search';

  @override
  String get libraryFavoritesEmpty => 'No favorite colors yet';

  @override
  String get libraryHistoryEmptyTitle => 'History is empty';

  @override
  String get libraryHistoryEmptyMessage =>
      'Your last 50 picked colors show here, saved or not.';

  @override
  String get libraryPalettesEmptyTitle => 'No saved palettes yet';

  @override
  String get libraryPalettesEmptyMessage =>
      'Open palette mode in the inspector to save all the screen colors at once.';

  @override
  String get libraryCopy => 'Copy';

  @override
  String get libraryCopied => 'Copied';

  @override
  String get libraryShare => 'Share';

  @override
  String get libraryEditNote => 'Edit note';

  @override
  String get libraryNoteHint => 'Write a note';

  @override
  String get librarySaveNote => 'Save';

  @override
  String get libraryCancel => 'Cancel';

  @override
  String get libraryDelete => 'Delete';

  @override
  String get libraryDeleted => 'Color deleted';

  @override
  String get libraryUndo => 'Undo';

  @override
  String get libraryFavorite => 'Add to favorites';

  @override
  String get libraryUnfavorite => 'Remove from favorites';

  @override
  String get librarySaveFromHistory => 'Save to library';

  @override
  String get librarySavedFromHistory => 'Saved to library';

  @override
  String get libraryActionFailed => 'That did not work. Try again.';

  @override
  String get paletteTitle => 'Screen palette';

  @override
  String paletteCount(int count) {
    return '$count colors';
  }

  @override
  String get paletteSave => 'Save palette';

  @override
  String get paletteSaved => 'Palette saved';

  @override
  String get paletteLoading => 'Finding the screen colors';

  @override
  String get paletteFailed => 'Could not find the colors. Capture again.';

  @override
  String get paletteSaveSwatch => 'Save this color';

  @override
  String get paletteSwatchSaved => 'Saved';

  @override
  String libraryPaletteSubtitle(String app, int count) {
    return '$app, $count colors';
  }

  @override
  String get libraryPaletteDeleted => 'Palette deleted';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsFormatSection => 'Copy format';

  @override
  String get settingsBubbleSection => 'Bubble';

  @override
  String get settingsBubbleSize => 'Bubble size';

  @override
  String get settingsBubbleSmall => 'Small';

  @override
  String get settingsBubbleMedium => 'Medium';

  @override
  String get settingsBubbleLarge => 'Large';

  @override
  String get settingsHaptics => 'Light haptics';

  @override
  String get settingsHapticsHint => 'A small buzz when you save or copy';

  @override
  String get settingsReopenLastMode => 'Reopen the last mode';

  @override
  String get settingsReopenLastModeHint =>
      'The inspector opens on the mode you used last';

  @override
  String get settingsPaletteSection => 'Palette';

  @override
  String get settingsPaletteSize => 'Palette colors';

  @override
  String settingsPaletteSizeValue(int count) {
    return '$count colors';
  }

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsClearHistory => 'Clear history';

  @override
  String get settingsClearHistoryHint => 'The last 50 picks; saved colors stay';

  @override
  String get settingsHistoryCleared => 'History cleared';

  @override
  String get settingsAboutSection => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsPrivacyNote =>
      'Everything is processed on your phone, and no image ever leaves it.';

  @override
  String get settingsSaveFailed => 'Could not save this setting. Try again.';

  @override
  String get paletteShowAll => 'All colors';

  @override
  String paletteShowTop(int count) {
    return 'Top $count';
  }

  @override
  String get pinsLoading => 'Placing the pins';

  @override
  String get pinsFailed => 'Could not find the colors. Capture again.';

  @override
  String get pinsEmpty => 'No clear colors to pin';

  @override
  String get pinsHint =>
      'Tap a pin to light up its color, long press to copy it';

  @override
  String get pinCopied => 'Copied';

  @override
  String get highlightThreshold => 'Sensitivity';

  @override
  String highlightLit(String percent) {
    return '$percent of the screen lit';
  }

  @override
  String get highlightOff => 'Turn off the highlight';

  @override
  String get highlightLoading => 'Lighting up the color';

  @override
  String get paletteHighlight => 'Light up this color on the screen';

  @override
  String get contrastOpen => 'Check contrast';

  @override
  String get contrastTitle => 'Contrast check';

  @override
  String get contrastText => 'Text';

  @override
  String get contrastBackground => 'Background';

  @override
  String get contrastBackgroundHint =>
      'Move the eyedropper onto the background';

  @override
  String get contrastAaNormal => 'AA normal text';

  @override
  String get contrastAaLarge => 'AA large text';

  @override
  String get contrastAaaNormal => 'AAA normal text';

  @override
  String get contrastAaaLarge => 'AAA large text';

  @override
  String get contrastUi => 'UI components';

  @override
  String get contrastPass => 'Pass';

  @override
  String get contrastFail => 'Fail';

  @override
  String get contrastPreview => 'Sample text in these colors';

  @override
  String get contrastSuggestion => 'Nearest text color that passes AA';

  @override
  String get contrastNoSuggestion =>
      'No shade of this color passes on this background';

  @override
  String get contrastUseCurrent => 'Use the color under the eyedropper as text';

  @override
  String get contrastClose => 'Close the check';

  @override
  String get detailsTitle => 'Color details';

  @override
  String get detailsOpen => 'Details';

  @override
  String get detailsFormats => 'Formats';

  @override
  String get detailsNames => 'Name';

  @override
  String detailsDescribed(String hue, String tone) {
    return '$tone $hue';
  }

  @override
  String get detailsCssName => 'CSS name';

  @override
  String get detailsMaterial => 'Nearest Material color';

  @override
  String get detailsTailwind => 'Nearest Tailwind color';

  @override
  String get detailsShades => 'Shades';

  @override
  String get detailsHarmonies => 'Matching colors';

  @override
  String get detailsComplementary => 'Complementary';

  @override
  String get detailsTriadic => 'Triadic';

  @override
  String get detailsAnalogous => 'Analogous';

  @override
  String get detailsCompare => 'Compare with another color';

  @override
  String get detailsCompareHint => 'Type a HEX code or pick a saved color';

  @override
  String get detailsCompareInvalid => 'That code is not valid';

  @override
  String get detailsSame => 'Same to the eye';

  @override
  String get detailsClose => 'Close';

  @override
  String get detailsDifferent => 'Different';

  @override
  String detailsDeltaE(String value) {
    return 'ΔE $value';
  }

  @override
  String get detailsSeed => 'Material 3 theme from it';

  @override
  String get detailsSeedLight => 'Light';

  @override
  String get detailsSeedDark => 'Dark';

  @override
  String get detailsSeedExport => 'Export the theme';

  @override
  String detailsCopied(String value) {
    return 'Copied: $value';
  }

  @override
  String get detailsTapToCopy => 'Tap any color or code to copy it';

  @override
  String get colorHueRed => 'red';

  @override
  String get colorHueOrange => 'orange';

  @override
  String get colorHueYellow => 'yellow';

  @override
  String get colorHueLime => 'lime';

  @override
  String get colorHueGreen => 'green';

  @override
  String get colorHueTeal => 'teal';

  @override
  String get colorHueCyan => 'cyan';

  @override
  String get colorHueBlue => 'blue';

  @override
  String get colorHueIndigo => 'indigo';

  @override
  String get colorHuePurple => 'purple';

  @override
  String get colorHuePink => 'pink';

  @override
  String get colorHueBrown => 'brown';

  @override
  String get colorHueGray => 'gray';

  @override
  String get colorHueBlack => 'black';

  @override
  String get colorHueWhite => 'white';

  @override
  String get colorToneLight => 'light';

  @override
  String get colorToneDark => 'dark';

  @override
  String get colorTonePale => 'muted';

  @override
  String get colorToneDeep => 'deep';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportOpen => 'Export';

  @override
  String get exportRoles => 'Roles';

  @override
  String get exportRolesHint => 'Tap a color to change its role';

  @override
  String get exportNoRole => 'No role';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportImage => 'PNG image';

  @override
  String get exportCopy => 'Copy';

  @override
  String get exportShare => 'Share';

  @override
  String get exportCopied => 'Code copied';

  @override
  String get exportFailed => 'Could not export, try again';

  @override
  String get exportMissing => 'This palette no longer exists';

  @override
  String exportSeedName(String value) {
    return 'Theme from $value';
  }

  @override
  String get collectionsTitle => 'Collections';

  @override
  String get collectionsEmpty => 'No collections yet';

  @override
  String get collectionsEmptyHint =>
      'Create one, then add colors from the library';

  @override
  String get collectionsNew => 'New collection';

  @override
  String get collectionsName => 'Collection name';

  @override
  String get collectionsRename => 'Rename';

  @override
  String get collectionsDelete => 'Delete collection';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'Delete $name? The colors stay in the library.';
  }

  @override
  String collectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count colors',
      one: '1 color',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get collectionsSave => 'Save';

  @override
  String get collectionsCancel => 'Cancel';

  @override
  String get collectionsCreate => 'Create';

  @override
  String get collectionsDragHint => 'Drag a collection to reorder';

  @override
  String get collectionsColorsEmpty => 'This collection is empty';

  @override
  String get collectionsColorsEmptyHint =>
      'In the library, tap a color and choose Add to collection';

  @override
  String get collectionsRemove => 'Remove from collection';

  @override
  String get collectionsAddTo => 'Add to collection';

  @override
  String get collectionsPickerTitle => 'Choose collections';

  @override
  String get collectionsSaved => 'Saved';

  @override
  String get collectionsFailed => 'Something went wrong, try again';

  @override
  String get inspectorModeTools => 'Tools';

  @override
  String get toolsGradient => 'Gradient';

  @override
  String get toolsRuler => 'Ruler';

  @override
  String get toolsGrid => 'Grid';

  @override
  String get toolsGradientHint => 'Drag a line across the gradient, end to end';

  @override
  String get toolsGradientSolid => 'This is one color, not a gradient';

  @override
  String get toolsWorking => 'Working...';

  @override
  String get toolsCopyFlutter => 'Copy Flutter';

  @override
  String get toolsCopyCss => 'Copy CSS';

  @override
  String get toolsCopied => 'Code copied';

  @override
  String get toolsRulerHint =>
      'Tap two elements to measure between them, or drag a free line';

  @override
  String toolsElement(String index, String size) {
    return 'Element $index: $size';
  }

  @override
  String toolsGap(String horizontal, String vertical) {
    return 'Gap: horizontal $horizontal · vertical $vertical';
  }

  @override
  String toolsLine(String length, String dx, String dy) {
    return 'Line: $length ($dx across · $dy down)';
  }

  @override
  String get toolsGridSize => 'Size';

  @override
  String get toolsGridOpacity => 'Opacity';

  @override
  String get toolsVision => 'Vision';

  @override
  String get toolsVisionHint => 'Tap any color to see it before and after';

  @override
  String toolsVisionProbe(String before, String after) {
    return '$before → $after';
  }

  @override
  String get visionProtanopia => 'Protanopia';

  @override
  String get visionDeuteranopia => 'Deuteranopia';

  @override
  String get visionTritanopia => 'Tritanopia';

  @override
  String get visionAchromatopsia => 'Achromatopsia';

  @override
  String get exportDark => 'Dark version';

  @override
  String get exportDarkHint => 'Same hues, flipped tones, all pass AA';

  @override
  String get exportMood => 'Mood';

  @override
  String get moodWarm => 'Warm';

  @override
  String get moodCool => 'Cool';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodVivid => 'Vivid';

  @override
  String get moodLight => 'Light';

  @override
  String get moodDark => 'Dark';

  @override
  String get moodBalanced => 'Balanced';

  @override
  String get homeGalleryTitle => 'From a photo or the camera';

  @override
  String get homeGalleryHint =>
      'Open a gallery photo or point the camera, then use the eyedropper, palette and tools on it';

  @override
  String get homeGalleryOpen => 'Open a photo';

  @override
  String get homeGalleryFailed => 'Could not open that photo';

  @override
  String get sourceGallery => 'Gallery photo';

  @override
  String get libraryPinWidget => 'Pin to the widget';

  @override
  String get libraryUnpinWidget => 'Unpin from the widget';

  @override
  String get libraryPinned => 'Pinned to the widget';

  @override
  String get diffTitle => 'Compare versions';

  @override
  String get diffOpen => 'Compare with another version';

  @override
  String get diffEmpty => 'No other palette from the same app';

  @override
  String get diffEmptyHint =>
      'After the app updates, save a palette from it again and compare';

  @override
  String get diffAgainst => 'Compare with';

  @override
  String get diffNoVersion => 'No version';

  @override
  String diffSummary(int changed, int added, int removed, int same) {
    return '$changed changed · $added new · $removed removed · $same unchanged';
  }

  @override
  String get diffChanged => 'Changed';

  @override
  String get diffAdded => 'New';

  @override
  String get diffRemoved => 'Removed';

  @override
  String get diffSame => 'Unchanged';

  @override
  String get diffMissing => 'This palette was deleted';

  @override
  String get settingsShake => 'Shake to capture';

  @override
  String get settingsShakeHint =>
      'Shake the phone while the bubble is on instead of tapping it';

  @override
  String get settingsSpeak => 'Speak the color name';

  @override
  String get settingsSpeakHint =>
      'The eyedropper says the color name when you lift your finger';

  @override
  String get settingsSpeakNoVoice =>
      'No offline voice for this language on the device. Download one in text-to-speech settings';

  @override
  String get settingsSpeakGetVoice => 'Get a voice';

  @override
  String get commonListSeparator => ', ';

  @override
  String get sourceCamera => 'Camera';

  @override
  String get homeCameraOpen => 'Camera';

  @override
  String get cameraTitle => 'Camera';

  @override
  String get cameraFreeze => 'Freeze the frame';

  @override
  String get cameraHint =>
      'Aim the circle at a color, then tap to freeze the frame and open it in the inspector';

  @override
  String get cameraDenied =>
      'The app needs the camera permission to read its colors';

  @override
  String get cameraUnavailable => 'Could not open the camera';

  @override
  String get cameraOpenSettings => 'Open settings';

  @override
  String get cameraRetry => 'Try again';

  @override
  String get cameraFreezeFailed => 'Could not freeze the frame, try again';
}
