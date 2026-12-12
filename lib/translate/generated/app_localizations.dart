import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// key: appTitle
  ///
  /// In en, this message translates to:
  /// **'Pic Color'**
  String get appTitle;

  /// key: common.updateAvailable
  ///
  /// In en, this message translates to:
  /// **'A new version ({version}) is available — update from the store'**
  String commonUpdateAvailable(String version);

  /// key: common.retry
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get commonRetry;

  /// key: common.errorTitle
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonErrorTitle;

  /// key: common.linkFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'\'t open this link on your device'**
  String get commonLinkFailed;

  /// key: common.toast.successTitle
  ///
  /// In en, this message translates to:
  /// **'Done successfully'**
  String get commonToastSuccessTitle;

  /// key: common.toast.failureTitle
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonToastFailureTitle;

  /// key: common.toast.infoTitle
  ///
  /// In en, this message translates to:
  /// **'Heads up'**
  String get commonToastInfoTitle;

  /// key: common.time.justNow
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get commonTimeJustNow;

  /// key: common.time.minutesAgo
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String commonTimeMinutesAgo(int count);

  /// key: common.time.hoursAgo
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String commonTimeHoursAgo(int count);

  /// key: common.time.yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonTimeYesterday;

  /// key: common.time.daysAgo
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String commonTimeDaysAgo(int count);

  /// key: errors.server
  ///
  /// In en, this message translates to:
  /// **'A server error occurred, please try again later'**
  String get errorsServer;

  /// key: errors.validation
  ///
  /// In en, this message translates to:
  /// **'The submitted data is invalid'**
  String get errorsValidation;

  /// key: errors.unauthorized
  ///
  /// In en, this message translates to:
  /// **'Your session has expired, please sign in again'**
  String get errorsUnauthorized;

  /// key: errors.forbidden
  ///
  /// In en, this message translates to:
  /// **'You don\'\'t have permission to do this'**
  String get errorsForbidden;

  /// key: errors.noInternet
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorsNoInternet;

  /// key: errors.network
  ///
  /// In en, this message translates to:
  /// **'Couldn\'\'t reach the server'**
  String get errorsNetwork;

  /// key: errors.timeout
  ///
  /// In en, this message translates to:
  /// **'The connection timed out, please try again'**
  String get errorsTimeout;

  /// key: errors.cancelled
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled'**
  String get errorsCancelled;

  /// key: errors.unknown
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred, please try again'**
  String get errorsUnknown;

  /// key: onboarding.title1
  ///
  /// In en, this message translates to:
  /// **'Double your profits and customers'**
  String get onboardingTitle1;

  /// key: onboarding.subtitle1
  ///
  /// In en, this message translates to:
  /// **'Track new cleaning and laundry requests straight from the app and start working with one tap.'**
  String get onboardingSubtitle1;

  /// key: onboarding.title2
  ///
  /// In en, this message translates to:
  /// **'Accept or decline with ease'**
  String get onboardingTitle2;

  /// key: onboarding.subtitle2
  ///
  /// In en, this message translates to:
  /// **'Review each request\'\'s details and decide if it suits you with one tap.'**
  String get onboardingSubtitle2;

  /// key: onboarding.title3
  ///
  /// In en, this message translates to:
  /// **'Track order status'**
  String get onboardingTitle3;

  /// key: onboarding.subtitle3
  ///
  /// In en, this message translates to:
  /// **'Update the order status from start to finish and keep customers in the loop.'**
  String get onboardingSubtitle3;

  /// key: onboarding.next
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// key: onboarding.skip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// key: onboarding.login
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get onboardingLogin;

  /// key: verify.title
  ///
  /// In en, this message translates to:
  /// **'Confirm Sign In'**
  String get verifyTitle;

  /// key: verify.subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code to sign in to your account'**
  String get verifySubtitle;

  /// key: verify.incompleteCode
  ///
  /// In en, this message translates to:
  /// **'Please enter the full code'**
  String get verifyIncompleteCode;

  /// key: verify.invalidCode
  ///
  /// In en, this message translates to:
  /// **'Invalid code, please try again'**
  String get verifyInvalidCode;

  /// key: verify.verify
  ///
  /// In en, this message translates to:
  /// **'Confirm Code'**
  String get verifyVerify;

  /// key: verify.resendPrompt
  ///
  /// In en, this message translates to:
  /// **'Didn\'\'t get the code?'**
  String get verifyResendPrompt;

  /// key: verify.resendCode
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get verifyResendCode;

  /// key: verify.resendIn
  ///
  /// In en, this message translates to:
  /// **'You can resend in {seconds} seconds'**
  String verifyResendIn(int seconds);

  /// key: verify.codeResent
  ///
  /// In en, this message translates to:
  /// **'Code resent successfully'**
  String get verifyCodeResent;

  /// key: verify.resendFailed
  ///
  /// In en, this message translates to:
  /// **'Failed to resend code, please try again'**
  String get verifyResendFailed;

  /// key: verify.successTitle
  ///
  /// In en, this message translates to:
  /// **'Verified Successfully'**
  String get verifySuccessTitle;

  /// key: verify.successSubtitle
  ///
  /// In en, this message translates to:
  /// **'Setting up your account...'**
  String get verifySuccessSubtitle;

  /// key: home.title
  ///
  /// In en, this message translates to:
  /// **'Pic Color'**
  String get homeTitle;

  /// key: form.required
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get formRequired;

  /// key: form.select
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get formSelect;

  /// key: form.selectDate
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get formSelectDate;

  /// key: form.selectLocation
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get formSelectLocation;

  /// key: form.useCurrentLocation
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get formUseCurrentLocation;

  /// key: form.chooseImage
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get formChooseImage;

  /// key: form.chooseFile
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get formChooseFile;

  /// key: form.camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get formCamera;

  /// key: form.gallery
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get formGallery;

  /// key: form.remove
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get formRemove;

  /// key: form.search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get formSearch;

  /// key: form.showPassword
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get formShowPassword;

  /// key: form.hidePassword
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get formHidePassword;

  /// key: form.change
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get formChange;

  /// key: settings.themeLight
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// key: settings.themeDark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// key: settings.themeSystem
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystem;

  /// key: errors.platform
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the device, please try again'**
  String get errorsPlatform;

  /// key: errors.permissionDenied
  ///
  /// In en, this message translates to:
  /// **'Permission was not granted'**
  String get errorsPermissionDenied;

  /// key: errors.notRunning
  ///
  /// In en, this message translates to:
  /// **'The floating bubble is not running'**
  String get errorsNotRunning;

  /// key: errors.captureFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'\'t capture the screen, please try again'**
  String get errorsCaptureFailed;

  /// key: errors.serviceDisabled
  ///
  /// In en, this message translates to:
  /// **'Element inspection is turned off in Accessibility settings'**
  String get errorsServiceDisabled;

  /// key: permissions.title
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pic Color'**
  String get permissionsTitle;

  /// key: overlay_bubble.title
  ///
  /// In en, this message translates to:
  /// **'Bubble'**
  String get overlayBubbleTitle;

  /// key: inspector.title
  ///
  /// In en, this message translates to:
  /// **'Frozen screen'**
  String get inspectorTitle;

  /// key: home.bubbleRunning
  ///
  /// In en, this message translates to:
  /// **'The bubble is on'**
  String get homeBubbleRunning;

  /// key: home.bubbleStopped
  ///
  /// In en, this message translates to:
  /// **'The bubble is off'**
  String get homeBubbleStopped;

  /// key: home.bubbleStarting
  ///
  /// In en, this message translates to:
  /// **'Starting the bubble…'**
  String get homeBubbleStarting;

  /// key: home.bubbleHint
  ///
  /// In en, this message translates to:
  /// **'Tap it in any app to read its colors'**
  String get homeBubbleHint;

  /// key: home.bubbleReady
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get homeBubbleReady;

  /// key: home.recentTitle
  ///
  /// In en, this message translates to:
  /// **'Latest colors'**
  String get homeRecentTitle;

  /// key: home.recentEmpty
  ///
  /// In en, this message translates to:
  /// **'Colors you pick will show up here'**
  String get homeRecentEmpty;

  /// key: home.missingPermission
  ///
  /// In en, this message translates to:
  /// **'A required permission is off'**
  String get homeMissingPermission;

  /// key: overlay_bubble.blockedTitle
  ///
  /// In en, this message translates to:
  /// **'This screen came out black'**
  String get overlayBubbleBlockedTitle;

  /// key: overlay_bubble.blockedMessage
  ///
  /// In en, this message translates to:
  /// **'Either this app blocks screen capture (banks, streaming), or only one app was shared when you allowed capture. Stop and start the bubble, then choose the entire screen.'**
  String get overlayBubbleBlockedMessage;

  /// key: overlay_bubble.consentTitle
  ///
  /// In en, this message translates to:
  /// **'Screen capture is needed'**
  String get overlayBubbleConsentTitle;

  /// key: overlay_bubble.consentMessage
  ///
  /// In en, this message translates to:
  /// **'Pic Color reads colors from one still picture of your screen. Nothing leaves your phone.'**
  String get overlayBubbleConsentMessage;

  /// key: overlay_bubble.failedTitle
  ///
  /// In en, this message translates to:
  /// **'Couldn\'\'t read the screen'**
  String get overlayBubbleFailedTitle;

  /// key: overlay_bubble.tryAgain
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get overlayBubbleTryAgain;

  /// key: overlay_bubble.close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get overlayBubbleClose;

  /// key: inspector.frozen
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get inspectorFrozen;

  /// key: inspector.captureAgain
  ///
  /// In en, this message translates to:
  /// **'Capture again'**
  String get inspectorCaptureAgain;

  /// key: inspector.close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get inspectorClose;

  /// key: inspector.modePicker
  ///
  /// In en, this message translates to:
  /// **'Picker'**
  String get inspectorModePicker;

  /// key: inspector.modePalette
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get inspectorModePalette;

  /// key: inspector.modePins
  ///
  /// In en, this message translates to:
  /// **'Pins'**
  String get inspectorModePins;

  /// key: permissions.subtitle
  ///
  /// In en, this message translates to:
  /// **'A few permissions let the bubble work over any app and read its colors.'**
  String get permissionsSubtitle;

  /// key: permissions.overlayTitle
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get permissionsOverlayTitle;

  /// key: permissions.overlayReason
  ///
  /// In en, this message translates to:
  /// **'So the bubble can float over any app'**
  String get permissionsOverlayReason;

  /// key: permissions.notificationsTitle
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionsNotificationsTitle;

  /// key: permissions.notificationsReason
  ///
  /// In en, this message translates to:
  /// **'The ongoing notification keeps the bubble running'**
  String get permissionsNotificationsReason;

  /// key: permissions.usageTitle
  ///
  /// In en, this message translates to:
  /// **'App name (optional)'**
  String get permissionsUsageTitle;

  /// key: permissions.usageReason
  ///
  /// In en, this message translates to:
  /// **'So we know which app each color came from'**
  String get permissionsUsageReason;

  /// key: permissions.captureNote
  ///
  /// In en, this message translates to:
  /// **'Screen capture is asked the first time you tap the bubble in each session.'**
  String get permissionsCaptureNote;

  /// key: permissions.privacy
  ///
  /// In en, this message translates to:
  /// **'Everything is processed on your phone. No picture ever leaves it.'**
  String get permissionsPrivacy;

  /// key: permissions.allow
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permissionsAllow;

  /// key: permissions.start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get permissionsStart;

  /// key: permissions.startHint
  ///
  /// In en, this message translates to:
  /// **'Allow the required permissions to continue'**
  String get permissionsStartHint;

  /// key: permissions.granted
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permissionsGranted;

  /// key: permissions.loadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not read the permissions. Try again.'**
  String get permissionsLoadFailed;

  /// key: picker.copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get pickerCopy;

  /// key: picker.copied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get pickerCopied;

  /// key: picker.formatHint
  ///
  /// In en, this message translates to:
  /// **'Tap the value to change the format'**
  String get pickerFormatHint;

  /// key: picker.contrast
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get pickerContrast;

  /// key: picker.onWhite
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get pickerOnWhite;

  /// key: picker.onBlack
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get pickerOnBlack;

  /// key: picker.nudgeUp
  ///
  /// In en, this message translates to:
  /// **'One pixel up'**
  String get pickerNudgeUp;

  /// key: picker.nudgeDown
  ///
  /// In en, this message translates to:
  /// **'One pixel down'**
  String get pickerNudgeDown;

  /// key: picker.nudgeLeft
  ///
  /// In en, this message translates to:
  /// **'One pixel left'**
  String get pickerNudgeLeft;

  /// key: picker.nudgeRight
  ///
  /// In en, this message translates to:
  /// **'One pixel right'**
  String get pickerNudgeRight;

  /// key: picker.position
  ///
  /// In en, this message translates to:
  /// **'Pixel {x}, {y}'**
  String pickerPosition(int x, int y);

  /// key: picker.save
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get pickerSave;

  /// key: picker.saved
  ///
  /// In en, this message translates to:
  /// **'Saved to library'**
  String get pickerSaved;

  /// key: nav.home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// key: nav.library
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// key: nav.settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// key: home.viewAll
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// key: library.title
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// key: library.all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryAll;

  /// key: library.favorites
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get libraryFavorites;

  /// key: library.palettes
  ///
  /// In en, this message translates to:
  /// **'Palettes'**
  String get libraryPalettes;

  /// key: library.history
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get libraryHistory;

  /// key: library.searchHint
  ///
  /// In en, this message translates to:
  /// **'Search by code, app or note'**
  String get librarySearchHint;

  /// key: library.search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get librarySearch;

  /// key: library.groupByApp
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get libraryGroupByApp;

  /// key: library.groupByDate
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get libraryGroupByDate;

  /// key: library.unknownApp
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get libraryUnknownApp;

  /// key: library.emptyTitle
  ///
  /// In en, this message translates to:
  /// **'No saved colors yet'**
  String get libraryEmptyTitle;

  /// key: library.emptyMessage
  ///
  /// In en, this message translates to:
  /// **'Tap the bubble over any app and save a color from the inspector.'**
  String get libraryEmptyMessage;

  /// key: library.searchEmpty
  ///
  /// In en, this message translates to:
  /// **'No colors match this search'**
  String get librarySearchEmpty;

  /// key: library.favoritesEmpty
  ///
  /// In en, this message translates to:
  /// **'No favorite colors yet'**
  String get libraryFavoritesEmpty;

  /// key: library.historyEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'History is empty'**
  String get libraryHistoryEmptyTitle;

  /// key: library.historyEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Your last 50 picked colors show here, saved or not.'**
  String get libraryHistoryEmptyMessage;

  /// key: library.palettesEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No saved palettes yet'**
  String get libraryPalettesEmptyTitle;

  /// key: library.palettesEmptyMessage
  ///
  /// In en, this message translates to:
  /// **'Open palette mode in the inspector to save all the screen colors at once.'**
  String get libraryPalettesEmptyMessage;

  /// key: library.copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get libraryCopy;

  /// key: library.copied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get libraryCopied;

  /// key: library.share
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get libraryShare;

  /// key: library.editNote
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get libraryEditNote;

  /// key: library.noteHint
  ///
  /// In en, this message translates to:
  /// **'Write a note'**
  String get libraryNoteHint;

  /// key: library.saveNote
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get librarySaveNote;

  /// key: library.cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get libraryCancel;

  /// key: library.delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDelete;

  /// key: library.deleted
  ///
  /// In en, this message translates to:
  /// **'Color deleted'**
  String get libraryDeleted;

  /// key: library.undo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get libraryUndo;

  /// key: library.favorite
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get libraryFavorite;

  /// key: library.unfavorite
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get libraryUnfavorite;

  /// key: library.saveFromHistory
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get librarySaveFromHistory;

  /// key: library.savedFromHistory
  ///
  /// In en, this message translates to:
  /// **'Saved to library'**
  String get librarySavedFromHistory;

  /// key: library.actionFailed
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get libraryActionFailed;

  /// key: palette.title
  ///
  /// In en, this message translates to:
  /// **'Screen palette'**
  String get paletteTitle;

  /// key: palette.count
  ///
  /// In en, this message translates to:
  /// **'{count} colors'**
  String paletteCount(int count);

  /// key: palette.save
  ///
  /// In en, this message translates to:
  /// **'Save palette'**
  String get paletteSave;

  /// key: palette.saved
  ///
  /// In en, this message translates to:
  /// **'Palette saved'**
  String get paletteSaved;

  /// key: palette.loading
  ///
  /// In en, this message translates to:
  /// **'Finding the screen colors'**
  String get paletteLoading;

  /// key: palette.failed
  ///
  /// In en, this message translates to:
  /// **'Could not find the colors. Capture again.'**
  String get paletteFailed;

  /// key: palette.saveSwatch
  ///
  /// In en, this message translates to:
  /// **'Save this color'**
  String get paletteSaveSwatch;

  /// key: palette.swatchSaved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get paletteSwatchSaved;

  /// key: library.paletteSubtitle
  ///
  /// In en, this message translates to:
  /// **'{app}, {count} colors'**
  String libraryPaletteSubtitle(String app, int count);

  /// key: library.paletteDeleted
  ///
  /// In en, this message translates to:
  /// **'Palette deleted'**
  String get libraryPaletteDeleted;

  /// key: settings.title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// key: settings.formatSection
  ///
  /// In en, this message translates to:
  /// **'Copy format'**
  String get settingsFormatSection;

  /// key: settings.bubbleSection
  ///
  /// In en, this message translates to:
  /// **'Bubble'**
  String get settingsBubbleSection;

  /// key: settings.bubbleSize
  ///
  /// In en, this message translates to:
  /// **'Bubble size'**
  String get settingsBubbleSize;

  /// key: settings.bubbleSmall
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsBubbleSmall;

  /// key: settings.bubbleMedium
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get settingsBubbleMedium;

  /// key: settings.bubbleLarge
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsBubbleLarge;

  /// key: settings.haptics
  ///
  /// In en, this message translates to:
  /// **'Light haptics'**
  String get settingsHaptics;

  /// key: settings.hapticsHint
  ///
  /// In en, this message translates to:
  /// **'A small buzz when you save or copy'**
  String get settingsHapticsHint;

  /// key: settings.reopenLastMode
  ///
  /// In en, this message translates to:
  /// **'Reopen the last mode'**
  String get settingsReopenLastMode;

  /// key: settings.reopenLastModeHint
  ///
  /// In en, this message translates to:
  /// **'The inspector opens on the mode you used last'**
  String get settingsReopenLastModeHint;

  /// key: settings.paletteSection
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get settingsPaletteSection;

  /// key: settings.paletteSize
  ///
  /// In en, this message translates to:
  /// **'Palette colors'**
  String get settingsPaletteSize;

  /// key: settings.paletteSizeValue
  ///
  /// In en, this message translates to:
  /// **'{count} colors'**
  String settingsPaletteSizeValue(int count);

  /// key: settings.languageSection
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// key: settings.privacySection
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacySection;

  /// key: settings.clearHistory
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get settingsClearHistory;

  /// key: settings.clearHistoryHint
  ///
  /// In en, this message translates to:
  /// **'The last 50 picks; saved colors stay'**
  String get settingsClearHistoryHint;

  /// key: settings.historyCleared
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get settingsHistoryCleared;

  /// key: settings.aboutSection
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// key: settings.version
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// key: settings.privacyNote
  ///
  /// In en, this message translates to:
  /// **'Everything is processed on your phone, and no image ever leaves it.'**
  String get settingsPrivacyNote;

  /// key: settings.saveFailed
  ///
  /// In en, this message translates to:
  /// **'Could not save this setting. Try again.'**
  String get settingsSaveFailed;

  /// key: palette.showAll
  ///
  /// In en, this message translates to:
  /// **'All colors'**
  String get paletteShowAll;

  /// key: palette.showTop
  ///
  /// In en, this message translates to:
  /// **'Top {count}'**
  String paletteShowTop(int count);

  /// key: pins.loading
  ///
  /// In en, this message translates to:
  /// **'Placing the pins'**
  String get pinsLoading;

  /// key: pins.failed
  ///
  /// In en, this message translates to:
  /// **'Could not find the colors. Capture again.'**
  String get pinsFailed;

  /// key: pins.empty
  ///
  /// In en, this message translates to:
  /// **'No clear colors to pin'**
  String get pinsEmpty;

  /// key: pins.hint
  ///
  /// In en, this message translates to:
  /// **'Tap a pin to light up its color, long press to copy it'**
  String get pinsHint;

  /// key: pin.copied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get pinCopied;

  /// key: highlight.threshold
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get highlightThreshold;

  /// key: highlight.lit
  ///
  /// In en, this message translates to:
  /// **'{percent} of the screen lit'**
  String highlightLit(String percent);

  /// key: highlight.off
  ///
  /// In en, this message translates to:
  /// **'Turn off the highlight'**
  String get highlightOff;

  /// key: highlight.loading
  ///
  /// In en, this message translates to:
  /// **'Lighting up the color'**
  String get highlightLoading;

  /// key: palette.highlight
  ///
  /// In en, this message translates to:
  /// **'Light up this color on the screen'**
  String get paletteHighlight;

  /// key: contrast.open
  ///
  /// In en, this message translates to:
  /// **'Check contrast'**
  String get contrastOpen;

  /// key: contrast.title
  ///
  /// In en, this message translates to:
  /// **'Contrast check'**
  String get contrastTitle;

  /// key: contrast.text
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get contrastText;

  /// key: contrast.background
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get contrastBackground;

  /// key: contrast.backgroundHint
  ///
  /// In en, this message translates to:
  /// **'Move the eyedropper onto the background'**
  String get contrastBackgroundHint;

  /// key: contrast.aaNormal
  ///
  /// In en, this message translates to:
  /// **'AA normal text'**
  String get contrastAaNormal;

  /// key: contrast.aaLarge
  ///
  /// In en, this message translates to:
  /// **'AA large text'**
  String get contrastAaLarge;

  /// key: contrast.aaaNormal
  ///
  /// In en, this message translates to:
  /// **'AAA normal text'**
  String get contrastAaaNormal;

  /// key: contrast.aaaLarge
  ///
  /// In en, this message translates to:
  /// **'AAA large text'**
  String get contrastAaaLarge;

  /// key: contrast.ui
  ///
  /// In en, this message translates to:
  /// **'UI components'**
  String get contrastUi;

  /// key: contrast.pass
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get contrastPass;

  /// key: contrast.fail
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get contrastFail;

  /// key: contrast.preview
  ///
  /// In en, this message translates to:
  /// **'Sample text in these colors'**
  String get contrastPreview;

  /// key: contrast.suggestion
  ///
  /// In en, this message translates to:
  /// **'Nearest text color that passes AA'**
  String get contrastSuggestion;

  /// key: contrast.noSuggestion
  ///
  /// In en, this message translates to:
  /// **'No shade of this color passes on this background'**
  String get contrastNoSuggestion;

  /// key: contrast.useCurrent
  ///
  /// In en, this message translates to:
  /// **'Use the color under the eyedropper as text'**
  String get contrastUseCurrent;

  /// key: contrast.close
  ///
  /// In en, this message translates to:
  /// **'Close the check'**
  String get contrastClose;

  /// key: details.title
  ///
  /// In en, this message translates to:
  /// **'Color details'**
  String get detailsTitle;

  /// key: details.open
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsOpen;

  /// key: details.formats
  ///
  /// In en, this message translates to:
  /// **'Formats'**
  String get detailsFormats;

  /// key: details.names
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get detailsNames;

  /// key: details.described
  ///
  /// In en, this message translates to:
  /// **'{tone} {hue}'**
  String detailsDescribed(String hue, String tone);

  /// key: details.cssName
  ///
  /// In en, this message translates to:
  /// **'CSS name'**
  String get detailsCssName;

  /// key: details.material
  ///
  /// In en, this message translates to:
  /// **'Nearest Material color'**
  String get detailsMaterial;

  /// key: details.tailwind
  ///
  /// In en, this message translates to:
  /// **'Nearest Tailwind color'**
  String get detailsTailwind;

  /// key: details.shades
  ///
  /// In en, this message translates to:
  /// **'Shades'**
  String get detailsShades;

  /// key: details.harmonies
  ///
  /// In en, this message translates to:
  /// **'Matching colors'**
  String get detailsHarmonies;

  /// key: details.complementary
  ///
  /// In en, this message translates to:
  /// **'Complementary'**
  String get detailsComplementary;

  /// key: details.triadic
  ///
  /// In en, this message translates to:
  /// **'Triadic'**
  String get detailsTriadic;

  /// key: details.analogous
  ///
  /// In en, this message translates to:
  /// **'Analogous'**
  String get detailsAnalogous;

  /// key: details.compare
  ///
  /// In en, this message translates to:
  /// **'Compare with another color'**
  String get detailsCompare;

  /// key: details.compareHint
  ///
  /// In en, this message translates to:
  /// **'Type a HEX code or pick a saved color'**
  String get detailsCompareHint;

  /// key: details.compareInvalid
  ///
  /// In en, this message translates to:
  /// **'That code is not valid'**
  String get detailsCompareInvalid;

  /// key: details.same
  ///
  /// In en, this message translates to:
  /// **'Same to the eye'**
  String get detailsSame;

  /// key: details.close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get detailsClose;

  /// key: details.different
  ///
  /// In en, this message translates to:
  /// **'Different'**
  String get detailsDifferent;

  /// key: details.deltaE
  ///
  /// In en, this message translates to:
  /// **'ΔE {value}'**
  String detailsDeltaE(String value);

  /// key: details.seed
  ///
  /// In en, this message translates to:
  /// **'Material 3 theme from it'**
  String get detailsSeed;

  /// key: details.seedLight
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get detailsSeedLight;

  /// key: details.seedDark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get detailsSeedDark;

  /// key: details.seedExport
  ///
  /// In en, this message translates to:
  /// **'Export the theme'**
  String get detailsSeedExport;

  /// key: details.copied
  ///
  /// In en, this message translates to:
  /// **'Copied: {value}'**
  String detailsCopied(String value);

  /// key: details.tapToCopy
  ///
  /// In en, this message translates to:
  /// **'Tap any color or code to copy it'**
  String get detailsTapToCopy;

  /// key: color.hueRed
  ///
  /// In en, this message translates to:
  /// **'red'**
  String get colorHueRed;

  /// key: color.hueOrange
  ///
  /// In en, this message translates to:
  /// **'orange'**
  String get colorHueOrange;

  /// key: color.hueYellow
  ///
  /// In en, this message translates to:
  /// **'yellow'**
  String get colorHueYellow;

  /// key: color.hueLime
  ///
  /// In en, this message translates to:
  /// **'lime'**
  String get colorHueLime;

  /// key: color.hueGreen
  ///
  /// In en, this message translates to:
  /// **'green'**
  String get colorHueGreen;

  /// key: color.hueTeal
  ///
  /// In en, this message translates to:
  /// **'teal'**
  String get colorHueTeal;

  /// key: color.hueCyan
  ///
  /// In en, this message translates to:
  /// **'cyan'**
  String get colorHueCyan;

  /// key: color.hueBlue
  ///
  /// In en, this message translates to:
  /// **'blue'**
  String get colorHueBlue;

  /// key: color.hueIndigo
  ///
  /// In en, this message translates to:
  /// **'indigo'**
  String get colorHueIndigo;

  /// key: color.huePurple
  ///
  /// In en, this message translates to:
  /// **'purple'**
  String get colorHuePurple;

  /// key: color.huePink
  ///
  /// In en, this message translates to:
  /// **'pink'**
  String get colorHuePink;

  /// key: color.hueBrown
  ///
  /// In en, this message translates to:
  /// **'brown'**
  String get colorHueBrown;

  /// key: color.hueGray
  ///
  /// In en, this message translates to:
  /// **'gray'**
  String get colorHueGray;

  /// key: color.hueBlack
  ///
  /// In en, this message translates to:
  /// **'black'**
  String get colorHueBlack;

  /// key: color.hueWhite
  ///
  /// In en, this message translates to:
  /// **'white'**
  String get colorHueWhite;

  /// key: color.toneLight
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get colorToneLight;

  /// key: color.toneDark
  ///
  /// In en, this message translates to:
  /// **'dark'**
  String get colorToneDark;

  /// key: color.tonePale
  ///
  /// In en, this message translates to:
  /// **'muted'**
  String get colorTonePale;

  /// key: color.toneDeep
  ///
  /// In en, this message translates to:
  /// **'deep'**
  String get colorToneDeep;

  /// key: export.title
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// key: export.open
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportOpen;

  /// key: export.roles
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get exportRoles;

  /// key: export.rolesHint
  ///
  /// In en, this message translates to:
  /// **'Tap a color to change its role'**
  String get exportRolesHint;

  /// key: export.noRole
  ///
  /// In en, this message translates to:
  /// **'No role'**
  String get exportNoRole;

  /// key: export.format
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormat;

  /// key: export.image
  ///
  /// In en, this message translates to:
  /// **'PNG image'**
  String get exportImage;

  /// key: export.copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get exportCopy;

  /// key: export.share
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportShare;

  /// key: export.copied
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get exportCopied;

  /// key: export.failed
  ///
  /// In en, this message translates to:
  /// **'Could not export, try again'**
  String get exportFailed;

  /// key: export.missing
  ///
  /// In en, this message translates to:
  /// **'This palette no longer exists'**
  String get exportMissing;

  /// key: export.seedName
  ///
  /// In en, this message translates to:
  /// **'Theme from {value}'**
  String exportSeedName(String value);

  /// key: collections.title
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collectionsTitle;

  /// key: collections.empty
  ///
  /// In en, this message translates to:
  /// **'No collections yet'**
  String get collectionsEmpty;

  /// key: collections.emptyHint
  ///
  /// In en, this message translates to:
  /// **'Create one, then add colors from the library'**
  String get collectionsEmptyHint;

  /// key: collections.new
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get collectionsNew;

  /// key: collections.name
  ///
  /// In en, this message translates to:
  /// **'Collection name'**
  String get collectionsName;

  /// key: collections.rename
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get collectionsRename;

  /// key: collections.delete
  ///
  /// In en, this message translates to:
  /// **'Delete collection'**
  String get collectionsDelete;

  /// key: collections.deleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? The colors stay in the library.'**
  String collectionsDeleteConfirm(String name);

  /// key: collections.count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 color} other{{count} colors}}'**
  String collectionsCount(int count);

  /// key: collections.save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get collectionsSave;

  /// key: collections.cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get collectionsCancel;

  /// key: collections.create
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get collectionsCreate;

  /// key: collections.dragHint
  ///
  /// In en, this message translates to:
  /// **'Drag a collection to reorder'**
  String get collectionsDragHint;

  /// key: collections.colorsEmpty
  ///
  /// In en, this message translates to:
  /// **'This collection is empty'**
  String get collectionsColorsEmpty;

  /// key: collections.colorsEmptyHint
  ///
  /// In en, this message translates to:
  /// **'In the library, tap a color and choose Add to collection'**
  String get collectionsColorsEmptyHint;

  /// key: collections.remove
  ///
  /// In en, this message translates to:
  /// **'Remove from collection'**
  String get collectionsRemove;

  /// key: collections.addTo
  ///
  /// In en, this message translates to:
  /// **'Add to collection'**
  String get collectionsAddTo;

  /// key: collections.pickerTitle
  ///
  /// In en, this message translates to:
  /// **'Choose collections'**
  String get collectionsPickerTitle;

  /// key: collections.saved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get collectionsSaved;

  /// key: collections.failed
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, try again'**
  String get collectionsFailed;

  /// key: inspector.modeTools
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get inspectorModeTools;

  /// key: tools.gradient
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get toolsGradient;

  /// key: tools.ruler
  ///
  /// In en, this message translates to:
  /// **'Ruler'**
  String get toolsRuler;

  /// key: tools.grid
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get toolsGrid;

  /// key: tools.gradientHint
  ///
  /// In en, this message translates to:
  /// **'Drag a line across the gradient, end to end'**
  String get toolsGradientHint;

  /// key: tools.gradientSolid
  ///
  /// In en, this message translates to:
  /// **'This is one color, not a gradient'**
  String get toolsGradientSolid;

  /// key: tools.working
  ///
  /// In en, this message translates to:
  /// **'Working...'**
  String get toolsWorking;

  /// key: tools.copyFlutter
  ///
  /// In en, this message translates to:
  /// **'Copy Flutter'**
  String get toolsCopyFlutter;

  /// key: tools.copyCss
  ///
  /// In en, this message translates to:
  /// **'Copy CSS'**
  String get toolsCopyCss;

  /// key: tools.copied
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get toolsCopied;

  /// key: tools.rulerHint
  ///
  /// In en, this message translates to:
  /// **'Tap two elements to measure between them, or drag a free line'**
  String get toolsRulerHint;

  /// key: tools.element
  ///
  /// In en, this message translates to:
  /// **'Element {index}: {size}'**
  String toolsElement(String index, String size);

  /// key: tools.gap
  ///
  /// In en, this message translates to:
  /// **'Gap: horizontal {horizontal} · vertical {vertical}'**
  String toolsGap(String horizontal, String vertical);

  /// key: tools.line
  ///
  /// In en, this message translates to:
  /// **'Line: {length} ({dx} across · {dy} down)'**
  String toolsLine(String length, String dx, String dy);

  /// key: tools.gridSize
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get toolsGridSize;

  /// key: tools.gridOpacity
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get toolsGridOpacity;

  /// key: tools.vision
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get toolsVision;

  /// key: tools.visionHint
  ///
  /// In en, this message translates to:
  /// **'Tap any color to see it before and after'**
  String get toolsVisionHint;

  /// key: tools.visionProbe
  ///
  /// In en, this message translates to:
  /// **'{before} → {after}'**
  String toolsVisionProbe(String before, String after);

  /// key: vision.protanopia
  ///
  /// In en, this message translates to:
  /// **'Protanopia'**
  String get visionProtanopia;

  /// key: vision.deuteranopia
  ///
  /// In en, this message translates to:
  /// **'Deuteranopia'**
  String get visionDeuteranopia;

  /// key: vision.tritanopia
  ///
  /// In en, this message translates to:
  /// **'Tritanopia'**
  String get visionTritanopia;

  /// key: vision.achromatopsia
  ///
  /// In en, this message translates to:
  /// **'Achromatopsia'**
  String get visionAchromatopsia;

  /// key: export.dark
  ///
  /// In en, this message translates to:
  /// **'Dark version'**
  String get exportDark;

  /// key: export.darkHint
  ///
  /// In en, this message translates to:
  /// **'Same hues, flipped tones, all pass AA'**
  String get exportDarkHint;

  /// key: export.mood
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get exportMood;

  /// key: mood.warm
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get moodWarm;

  /// key: mood.cool
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get moodCool;

  /// key: mood.neutral
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get moodNeutral;

  /// key: mood.calm
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// key: mood.vivid
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get moodVivid;

  /// key: mood.light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get moodLight;

  /// key: mood.dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get moodDark;

  /// key: mood.balanced
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get moodBalanced;

  /// key: home.galleryTitle
  ///
  /// In en, this message translates to:
  /// **'From a photo or the camera'**
  String get homeGalleryTitle;

  /// key: home.galleryHint
  ///
  /// In en, this message translates to:
  /// **'Open a gallery photo or point the camera, then use the eyedropper, palette and tools on it'**
  String get homeGalleryHint;

  /// key: home.galleryOpen
  ///
  /// In en, this message translates to:
  /// **'Open a photo'**
  String get homeGalleryOpen;

  /// key: home.galleryFailed
  ///
  /// In en, this message translates to:
  /// **'Could not open that photo'**
  String get homeGalleryFailed;

  /// key: source.gallery
  ///
  /// In en, this message translates to:
  /// **'Gallery photo'**
  String get sourceGallery;

  /// key: library.pinWidget
  ///
  /// In en, this message translates to:
  /// **'Pin to the widget'**
  String get libraryPinWidget;

  /// key: library.unpinWidget
  ///
  /// In en, this message translates to:
  /// **'Unpin from the widget'**
  String get libraryUnpinWidget;

  /// key: library.pinned
  ///
  /// In en, this message translates to:
  /// **'Pinned to the widget'**
  String get libraryPinned;

  /// key: diff.title
  ///
  /// In en, this message translates to:
  /// **'Compare versions'**
  String get diffTitle;

  /// key: diff.open
  ///
  /// In en, this message translates to:
  /// **'Compare with another version'**
  String get diffOpen;

  /// key: diff.empty
  ///
  /// In en, this message translates to:
  /// **'No other palette from the same app'**
  String get diffEmpty;

  /// key: diff.emptyHint
  ///
  /// In en, this message translates to:
  /// **'After the app updates, save a palette from it again and compare'**
  String get diffEmptyHint;

  /// key: diff.against
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get diffAgainst;

  /// key: diff.noVersion
  ///
  /// In en, this message translates to:
  /// **'No version'**
  String get diffNoVersion;

  /// key: diff.summary
  ///
  /// In en, this message translates to:
  /// **'{changed} changed · {added} new · {removed} removed · {same} unchanged'**
  String diffSummary(int changed, int added, int removed, int same);

  /// key: diff.changed
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get diffChanged;

  /// key: diff.added
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get diffAdded;

  /// key: diff.removed
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get diffRemoved;

  /// key: diff.same
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get diffSame;

  /// key: diff.missing
  ///
  /// In en, this message translates to:
  /// **'This palette was deleted'**
  String get diffMissing;

  /// key: settings.shake
  ///
  /// In en, this message translates to:
  /// **'Shake to capture'**
  String get settingsShake;

  /// key: settings.shakeHint
  ///
  /// In en, this message translates to:
  /// **'Shake the phone while the bubble is on instead of tapping it'**
  String get settingsShakeHint;

  /// key: settings.speak
  ///
  /// In en, this message translates to:
  /// **'Speak the color name'**
  String get settingsSpeak;

  /// key: settings.speakHint
  ///
  /// In en, this message translates to:
  /// **'The eyedropper says the color name when you lift your finger'**
  String get settingsSpeakHint;

  /// key: settings.speakNoVoice
  ///
  /// In en, this message translates to:
  /// **'No offline voice for this language on the device. Download one in text-to-speech settings'**
  String get settingsSpeakNoVoice;

  /// key: settings.speakGetVoice
  ///
  /// In en, this message translates to:
  /// **'Get a voice'**
  String get settingsSpeakGetVoice;

  /// key: common.listSeparator
  ///
  /// In en, this message translates to:
  /// **', '**
  String get commonListSeparator;

  /// key: source.camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get sourceCamera;

  /// key: home.cameraOpen
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get homeCameraOpen;

  /// key: camera.title
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraTitle;

  /// key: camera.freeze
  ///
  /// In en, this message translates to:
  /// **'Freeze the frame'**
  String get cameraFreeze;

  /// key: camera.hint
  ///
  /// In en, this message translates to:
  /// **'Aim the circle at a color, then tap to freeze the frame and open it in the inspector'**
  String get cameraHint;

  /// key: camera.denied
  ///
  /// In en, this message translates to:
  /// **'The app needs the camera permission to read its colors'**
  String get cameraDenied;

  /// key: camera.unavailable
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera'**
  String get cameraUnavailable;

  /// key: camera.openSettings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get cameraOpenSettings;

  /// key: camera.retry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get cameraRetry;

  /// key: camera.freezeFailed
  ///
  /// In en, this message translates to:
  /// **'Could not freeze the frame, try again'**
  String get cameraFreezeFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
