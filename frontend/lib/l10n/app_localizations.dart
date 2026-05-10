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
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Taabat'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back to Taabat'**
  String get welcomeBack;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your Taabat account'**
  String get createAccount;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back to Taabat'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@email.com'**
  String get emailHint;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterEmail;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @validEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validEmail;

  /// No description provided for @emailAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'Email is already used, try another email'**
  String get emailAlreadyUsed;

  /// No description provided for @failedSigningUp.
  ///
  /// In en, this message translates to:
  /// **'Failed to Sign Up'**
  String get failedSigningUp;

  /// No description provided for @failedSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Failed to Sign In'**
  String get failedSigningIn;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @passwordsNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsNotMatch;

  /// No description provided for @password8Chars.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get password8Chars;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @reEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get reEnterPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recover your Taabat account'**
  String get forgotPasswordSubtitle;

  /// No description provided for @resetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get resetYourPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @checkInboxReset.
  ///
  /// In en, this message translates to:
  /// **'Check your email inbox and open the reset link.'**
  String get checkInboxReset;

  /// No description provided for @enterEmailToReceive.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a password reset link.'**
  String get enterEmailToReceive;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new secure password'**
  String get resetPasswordSubtitle;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get setNewPassword;

  /// No description provided for @enterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter and confirm your new password below.'**
  String get enterConfirmPassword;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password Requirements'**
  String get passwordRequirements;

  /// No description provided for @atLeast8Chars.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get atLeast8Chars;

  /// No description provided for @uppercaseRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least one uppercase letter'**
  String get uppercaseRequirement;

  /// No description provided for @lowercaseRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least one lowercase letter'**
  String get lowercaseRequirement;

  /// No description provided for @numberRequirement.
  ///
  /// In en, this message translates to:
  /// **'At least one number'**
  String get numberRequirement;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get enterName;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select your role'**
  String get selectRole;

  /// No description provided for @selectRoleError.
  ///
  /// In en, this message translates to:
  /// **'Please select a role'**
  String get selectRoleError;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @shopper.
  ///
  /// In en, this message translates to:
  /// **'Shopper'**
  String get shopper;

  /// No description provided for @shareLocation.
  ///
  /// In en, this message translates to:
  /// **'Share my GPS location to show nearby farms and services.'**
  String get shareLocation;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Location saved'**
  String get locationSaved;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirm;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @personalData.
  ///
  /// In en, this message translates to:
  /// **'Personal Data'**
  String get personalData;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Manage Permissions'**
  String get permissions;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @addFarm.
  ///
  /// In en, this message translates to:
  /// **'Add Farm'**
  String get addFarm;

  /// No description provided for @farmAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Farm added Successfully'**
  String get farmAddedSuccess;

  /// No description provided for @editFarm.
  ///
  /// In en, this message translates to:
  /// **'Edit Farm'**
  String get editFarm;

  /// No description provided for @saveFarm.
  ///
  /// In en, this message translates to:
  /// **'Save Farm'**
  String get saveFarm;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm Name'**
  String get farmName;

  /// No description provided for @farmNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Farm name is required'**
  String get farmNameRequired;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location description (City, Area, Street) *'**
  String get location;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required'**
  String get locationRequired;

  /// No description provided for @locationRequiredDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable location access to discover the farms.'**
  String get locationRequiredDesc;

  /// No description provided for @openPermissions.
  ///
  /// In en, this message translates to:
  /// **'Open Permissions Settings'**
  String get openPermissions;

  /// No description provided for @selectFruits.
  ///
  /// In en, this message translates to:
  /// **'Select Fruits'**
  String get selectFruits;

  /// No description provided for @visibleToShoppers.
  ///
  /// In en, this message translates to:
  /// **'Visible to shoppers'**
  String get visibleToShoppers;

  /// No description provided for @disableArchiveFarm.
  ///
  /// In en, this message translates to:
  /// **'Disable to archive the farm'**
  String get disableArchiveFarm;

  /// No description provided for @selectAtLeastOneFruit.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one fruit'**
  String get selectAtLeastOneFruit;

  /// No description provided for @noFarmsYet.
  ///
  /// In en, this message translates to:
  /// **'No farms to manage yet'**
  String get noFarmsYet;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get deleteFailed;

  /// No description provided for @failedLoadingFarms.
  ///
  /// In en, this message translates to:
  /// **'Failed to load Farms'**
  String get failedLoadingFarms;

  /// No description provided for @farmLocationGps.
  ///
  /// In en, this message translates to:
  /// **'Farm Location (GPS) *'**
  String get farmLocationGps;

  /// No description provided for @getting.
  ///
  /// In en, this message translates to:
  /// **'Getting...'**
  String get getting;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on Map'**
  String get pickOnMap;

  /// No description provided for @noLocationSelected.
  ///
  /// In en, this message translates to:
  /// **'No location selected'**
  String get noLocationSelected;

  /// No description provided for @farmGpsSet.
  ///
  /// In en, this message translates to:
  /// **'Farm GPS set'**
  String get farmGpsSet;

  /// No description provided for @noGpsSelected.
  ///
  /// In en, this message translates to:
  /// **'No GPS selected yet'**
  String get noGpsSelected;

  /// No description provided for @pleaseSetFarmGps.
  ///
  /// In en, this message translates to:
  /// **'Please set farm GPS (Current location or Pick on map)'**
  String get pleaseSetFarmGps;

  /// No description provided for @couldNotGetLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not get current location'**
  String get couldNotGetLocation;

  /// No description provided for @shareMyGPSLocation.
  ///
  /// In en, this message translates to:
  /// **'Share my GPS location to show nearby farms and services.'**
  String get shareMyGPSLocation;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get locationPermissionDenied;

  /// No description provided for @pleaseEnableLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enable location permission to continue'**
  String get pleaseEnableLocation;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed:'**
  String get registrationFailed;

  /// No description provided for @gps.
  ///
  /// In en, this message translates to:
  /// **'GPS:'**
  String get gps;

  /// No description provided for @pickFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick Farm Location'**
  String get pickFarmLocation;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @unableLoadingWeather.
  ///
  /// In en, this message translates to:
  /// **'Unable to load weather right now.'**
  String get unableLoadingWeather;

  /// No description provided for @basedOnYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Based on your location'**
  String get basedOnYourLocation;

  /// No description provided for @farmWeather.
  ///
  /// In en, this message translates to:
  /// **'Farm weather'**
  String get farmWeather;

  /// No description provided for @sunny.
  ///
  /// In en, this message translates to:
  /// **'Sunny'**
  String get sunny;

  /// No description provided for @clearSky.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get clearSky;

  /// No description provided for @partlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get partlyCloudy;

  /// No description provided for @cloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get cloudy;

  /// No description provided for @overcast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get overcast;

  /// No description provided for @mist.
  ///
  /// In en, this message translates to:
  /// **'Mist'**
  String get mist;

  /// No description provided for @lightRainPossible.
  ///
  /// In en, this message translates to:
  /// **'Light rain possible'**
  String get lightRainPossible;

  /// No description provided for @lightRain.
  ///
  /// In en, this message translates to:
  /// **'Light rain'**
  String get lightRain;

  /// No description provided for @moderateRain.
  ///
  /// In en, this message translates to:
  /// **'Moderate rain'**
  String get moderateRain;

  /// No description provided for @heavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get heavyRain;

  /// No description provided for @thunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get thunderstorm;

  /// No description provided for @sandstorm.
  ///
  /// In en, this message translates to:
  /// **'Sandstorm'**
  String get sandstorm;

  /// No description provided for @uvIndex.
  ///
  /// In en, this message translates to:
  /// **'UV'**
  String get uvIndex;

  /// No description provided for @moderate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get moderate;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @rain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get rain;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @noFruitAdded.
  ///
  /// In en, this message translates to:
  /// **'No fruits added'**
  String get noFruitAdded;

  /// No description provided for @manageFarm.
  ///
  /// In en, this message translates to:
  /// **'Manage Farm'**
  String get manageFarm;

  /// No description provided for @manageFarmDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage all your farms from here'**
  String get manageFarmDesc;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View Ripeness History'**
  String get viewHistory;

  /// No description provided for @viewHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'View ripeness and reminderss history'**
  String get viewHistoryDesc;

  /// No description provided for @sampleLocation.
  ///
  /// In en, this message translates to:
  /// **'Your City'**
  String get sampleLocation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose Avatar'**
  String get chooseAvatar;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get nameTooShort;

  /// No description provided for @newPasswordOptional.
  ///
  /// In en, this message translates to:
  /// **'New Password (optional)'**
  String get newPasswordOptional;

  /// No description provided for @cameraAccess.
  ///
  /// In en, this message translates to:
  /// **'Camera Access'**
  String get cameraAccess;

  /// No description provided for @locationSharing.
  ///
  /// In en, this message translates to:
  /// **'Location Sharing'**
  String get locationSharing;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated Successfully'**
  String get profileUpdatedSuccess;

  /// No description provided for @exploreFarms.
  ///
  /// In en, this message translates to:
  /// **'Explore Farms'**
  String get exploreFarms;

  /// No description provided for @noFarmsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No farms available yet'**
  String get noFarmsAvailable;

  /// No description provided for @unnamedFarm.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Farm'**
  String get unnamedFarm;

  /// No description provided for @noLocation.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get noLocation;

  /// No description provided for @classifyFruit.
  ///
  /// In en, this message translates to:
  /// **'Classify Fruit'**
  String get classifyFruit;

  /// No description provided for @classifyDescription.
  ///
  /// In en, this message translates to:
  /// **'Identify fruit type using AI & Camera'**
  String get classifyDescription;

  /// No description provided for @classifyFruitDesc.
  ///
  /// In en, this message translates to:
  /// **'Identify fruit type using AI-powered camera'**
  String get classifyFruitDesc;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @unknownFarm.
  ///
  /// In en, this message translates to:
  /// **'Unknown Farm'**
  String get unknownFarm;

  /// No description provided for @unknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown location'**
  String get unknownLocation;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @farmComparison.
  ///
  /// In en, this message translates to:
  /// **'Farm Comparison'**
  String get farmComparison;

  /// No description provided for @compareBasedLocation.
  ///
  /// In en, this message translates to:
  /// **'Based on your location'**
  String get compareBasedLocation;

  /// No description provided for @compareFarmsDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare farms based on selected factors'**
  String get compareFarmsDescription;

  /// No description provided for @cropCount.
  ///
  /// In en, this message translates to:
  /// **'Crop Count'**
  String get cropCount;

  /// No description provided for @freshness.
  ///
  /// In en, this message translates to:
  /// **'Freshness'**
  String get freshness;

  /// No description provided for @fruitAvailability.
  ///
  /// In en, this message translates to:
  /// **'Fruit Availability'**
  String get fruitAvailability;

  /// No description provided for @selectedFarms.
  ///
  /// In en, this message translates to:
  /// **'Selected Farms'**
  String get selectedFarms;

  /// No description provided for @statisticsFilter.
  ///
  /// In en, this message translates to:
  /// **'Statistics Filter'**
  String get statisticsFilter;

  /// No description provided for @apple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get apple;

  /// No description provided for @banana.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get banana;

  /// No description provided for @orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get orange;

  /// No description provided for @kiwi.
  ///
  /// In en, this message translates to:
  /// **'Kiwi'**
  String get kiwi;

  /// No description provided for @grapes.
  ///
  /// In en, this message translates to:
  /// **'Grapes'**
  String get grapes;

  /// No description provided for @strawberry.
  ///
  /// In en, this message translates to:
  /// **'Strawberry'**
  String get strawberry;

  /// No description provided for @lemon.
  ///
  /// In en, this message translates to:
  /// **'Lemon'**
  String get lemon;

  /// No description provided for @majdoolDates.
  ///
  /// In en, this message translates to:
  /// **'Majdool Dates'**
  String get majdoolDates;

  /// No description provided for @asilDates.
  ///
  /// In en, this message translates to:
  /// **'Asil Dates'**
  String get asilDates;

  /// No description provided for @sukaryDates.
  ///
  /// In en, this message translates to:
  /// **'Sukary Dates'**
  String get sukaryDates;

  /// No description provided for @nutritionInformation.
  ///
  /// In en, this message translates to:
  /// **'Nutrition information · 100 g'**
  String get nutritionInformation;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @energyDescription.
  ///
  /// In en, this message translates to:
  /// **'Approximate energy in 100 g of {fruit}.'**
  String energyDescription(Object fruit);

  /// No description provided for @dailyIntake.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of a 2000 kcal daily intake'**
  String dailyIntake(Object percent);

  /// No description provided for @macronutrients.
  ///
  /// In en, this message translates to:
  /// **'Macronutrients'**
  String get macronutrients;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @totalFat.
  ///
  /// In en, this message translates to:
  /// **'Total Fat'**
  String get totalFat;

  /// No description provided for @carbsDescription.
  ///
  /// In en, this message translates to:
  /// **'Main energy source'**
  String get carbsDescription;

  /// No description provided for @proteinDescription.
  ///
  /// In en, this message translates to:
  /// **'Supports muscles'**
  String get proteinDescription;

  /// No description provided for @fatDescription.
  ///
  /// In en, this message translates to:
  /// **'Overall fat amount'**
  String get fatDescription;

  /// No description provided for @fiberSugar.
  ///
  /// In en, this message translates to:
  /// **'Fiber & Sugar'**
  String get fiberSugar;

  /// No description provided for @fiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get fiber;

  /// No description provided for @sugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get sugar;

  /// No description provided for @fiberDescription.
  ///
  /// In en, this message translates to:
  /// **'Helps digestion & satiety.'**
  String get fiberDescription;

  /// No description provided for @sugarDescription.
  ///
  /// In en, this message translates to:
  /// **'Natural sugar content.'**
  String get sugarDescription;

  /// No description provided for @micronutrients.
  ///
  /// In en, this message translates to:
  /// **'Micronutrients'**
  String get micronutrients;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @calcium.
  ///
  /// In en, this message translates to:
  /// **'Calcium'**
  String get calcium;

  /// No description provided for @iron.
  ///
  /// In en, this message translates to:
  /// **'Iron'**
  String get iron;

  /// No description provided for @nutritionDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'* All values are approximate and based on a 100 g portion.'**
  String get nutritionDisclaimer;

  /// No description provided for @noNutritionData.
  ///
  /// In en, this message translates to:
  /// **'No nutrition data found for {fruit}'**
  String noNutritionData(Object fruit);

  /// No description provided for @loadingError.
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get loadingError;

  /// No description provided for @gram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gram;

  /// No description provided for @milligram.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get milligram;

  /// No description provided for @kilocalorie.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get kilocalorie;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get percent;

  /// No description provided for @millimeter.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get millimeter;

  /// No description provided for @kiloMeterPerHour.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get kiloMeterPerHour;

  /// No description provided for @kiloMeter.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get kiloMeter;

  /// No description provided for @kiloGram.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kiloGram;

  /// No description provided for @noCameraFound.
  ///
  /// In en, this message translates to:
  /// **'No camera available on this device'**
  String get noCameraFound;

  /// No description provided for @errorAccessingCamera.
  ///
  /// In en, this message translates to:
  /// **'Error accessing camera:'**
  String get errorAccessingCamera;

  /// No description provided for @errorWhileScanning.
  ///
  /// In en, this message translates to:
  /// **'Error while scanning'**
  String get errorWhileScanning;

  /// No description provided for @errorWhileUploading.
  ///
  /// In en, this message translates to:
  /// **'Error while uploading'**
  String get errorWhileUploading;

  /// No description provided for @fruitCondition.
  ///
  /// In en, this message translates to:
  /// **'Fruit Condition'**
  String get fruitCondition;

  /// No description provided for @fruitStructureIsStable.
  ///
  /// In en, this message translates to:
  /// **'Fruit structure is stable'**
  String get fruitStructureIsStable;

  /// No description provided for @unableDetectingFruitClearly.
  ///
  /// In en, this message translates to:
  /// **'Unable to detect fruit clearly, try again'**
  String get unableDetectingFruitClearly;

  /// No description provided for @seeDetailInformation.
  ///
  /// In en, this message translates to:
  /// **'See detailed Information'**
  String get seeDetailInformation;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @placeFruitInsideFrame.
  ///
  /// In en, this message translates to:
  /// **'Place the fruit inside the frame.'**
  String get placeFruitInsideFrame;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied'**
  String get cameraPermissionDenied;

  /// No description provided for @farmStats.
  ///
  /// In en, this message translates to:
  /// **'Farm Statistics'**
  String get farmStats;

  /// No description provided for @farmStatsDesc.
  ///
  /// In en, this message translates to:
  /// **'Farm performance indicators'**
  String get farmStatsDesc;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get mapView;

  /// No description provided for @backToFarm.
  ///
  /// In en, this message translates to:
  /// **'Back to Farm'**
  String get backToFarm;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get reviews;

  /// No description provided for @founded.
  ///
  /// In en, this message translates to:
  /// **'Founded'**
  String get founded;

  /// No description provided for @loadingMap.
  ///
  /// In en, this message translates to:
  /// **'Loading map...'**
  String get loadingMap;

  /// No description provided for @cropTypes.
  ///
  /// In en, this message translates to:
  /// **'Crop Types'**
  String get cropTypes;

  /// No description provided for @varietyCropsGrown.
  ///
  /// In en, this message translates to:
  /// **'Variety of crops grown'**
  String get varietyCropsGrown;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @farmAge.
  ///
  /// In en, this message translates to:
  /// **'Farm Age'**
  String get farmAge;

  /// No description provided for @veryFresh.
  ///
  /// In en, this message translates to:
  /// **'Very Fresh'**
  String get veryFresh;

  /// No description provided for @fresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get fresh;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @acceptable.
  ///
  /// In en, this message translates to:
  /// **'Acceptable'**
  String get acceptable;

  /// No description provided for @old.
  ///
  /// In en, this message translates to:
  /// **'Old'**
  String get old;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @harvestDate.
  ///
  /// In en, this message translates to:
  /// **'Harvest Date'**
  String get harvestDate;

  /// No description provided for @cropsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Available Crops Quantity (kg)'**
  String get cropsQuantity;

  /// No description provided for @highestQuantity.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get highestQuantity;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @availableCrops.
  ///
  /// In en, this message translates to:
  /// **'Available Crops'**
  String get availableCrops;

  /// No description provided for @availableCropsDesc.
  ///
  /// In en, this message translates to:
  /// **'Details of fresh crops'**
  String get availableCropsDesc;

  /// No description provided for @noFarm.
  ///
  /// In en, this message translates to:
  /// **'No Farm'**
  String get noFarm;

  /// No description provided for @noFarmDesc.
  ///
  /// In en, this message translates to:
  /// **'No farm data found'**
  String get noFarmDesc;

  /// No description provided for @availableCropsLabel.
  ///
  /// In en, this message translates to:
  /// **'Available Crops'**
  String get availableCropsLabel;

  /// No description provided for @annualProduction.
  ///
  /// In en, this message translates to:
  /// **'Annual Production'**
  String get annualProduction;

  /// No description provided for @noCrops.
  ///
  /// In en, this message translates to:
  /// **'No crops available now'**
  String get noCrops;

  /// No description provided for @types.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get types;

  /// No description provided for @availableSaleNow.
  ///
  /// In en, this message translates to:
  /// **'Available for sale now'**
  String get availableSaleNow;

  /// No description provided for @totalProduction.
  ///
  /// In en, this message translates to:
  /// **'Total production this season'**
  String get totalProduction;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @fromFoundingUntilNow.
  ///
  /// In en, this message translates to:
  /// **'From founding until now'**
  String get fromFoundingUntilNow;

  /// No description provided for @cropsDetails.
  ///
  /// In en, this message translates to:
  /// **'Crops Details'**
  String get cropsDetails;

  /// No description provided for @cropName.
  ///
  /// In en, this message translates to:
  /// **'Crop Name'**
  String get cropName;

  /// No description provided for @editCrop.
  ///
  /// In en, this message translates to:
  /// **'Edit Crop'**
  String get editCrop;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get noData;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @enableFarmToAddDetails.
  ///
  /// In en, this message translates to:
  /// **'Enable farm visibility to add more details'**
  String get enableFarmToAddDetails;

  /// No description provided for @enterDateManually.
  ///
  /// In en, this message translates to:
  /// **'Enter the date manually.'**
  String get enterDateManually;

  /// No description provided for @saveCrop.
  ///
  /// In en, this message translates to:
  /// **'Save Crop'**
  String get saveCrop;

  /// No description provided for @cropSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Crop saved successfully'**
  String get cropSavedSuccess;

  /// No description provided for @cropNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Crop name is required'**
  String get cropNameRequired;

  /// No description provided for @quantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Quantity is required'**
  String get quantityRequired;

  /// No description provided for @harvestDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Harvest date is required'**
  String get harvestDateRequired;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @organicFarming.
  ///
  /// In en, this message translates to:
  /// **'Organic farming'**
  String get organicFarming;

  /// No description provided for @dripIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Drip irrigation'**
  String get dripIrrigation;

  /// No description provided for @naturalDrying.
  ///
  /// In en, this message translates to:
  /// **'Natural drying'**
  String get naturalDrying;

  /// No description provided for @officiallyApproved.
  ///
  /// In en, this message translates to:
  /// **'Officially approved'**
  String get officiallyApproved;

  /// No description provided for @hormoneFree.
  ///
  /// In en, this message translates to:
  /// **'Hormone-free'**
  String get hormoneFree;

  /// No description provided for @cropTracking.
  ///
  /// In en, this message translates to:
  /// **'Crop tracking'**
  String get cropTracking;

  /// No description provided for @continuousMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Continuous monitoring'**
  String get continuousMonitoring;

  /// No description provided for @sustainableAgriculture.
  ///
  /// In en, this message translates to:
  /// **'Sustainable agriculture'**
  String get sustainableAgriculture;

  /// No description provided for @setReminder.
  ///
  /// In en, this message translates to:
  /// **'Set a Reminder'**
  String get setReminder;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @saveReminder.
  ///
  /// In en, this message translates to:
  /// **'Save Reminder'**
  String get saveReminder;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select reminder date'**
  String get selectDate;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noReminders;

  /// No description provided for @selectedDate.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedDate;

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved successfully'**
  String get reminderSaved;

  /// No description provided for @selectFarm.
  ///
  /// In en, this message translates to:
  /// **'Select a Farm'**
  String get selectFarm;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'away'**
  String get left;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hours;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get days;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minutes;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @muharram.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get muharram;

  /// No description provided for @safar.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get safar;

  /// No description provided for @rabiAlAwwal.
  ///
  /// In en, this message translates to:
  /// **'Rabi\' Al-Awwal'**
  String get rabiAlAwwal;

  /// No description provided for @jumadaAlAwwal.
  ///
  /// In en, this message translates to:
  /// **'Jumada Al-Awwal'**
  String get jumadaAlAwwal;

  /// No description provided for @jumadaAlAkhir.
  ///
  /// In en, this message translates to:
  /// **'Jumada Al-Akhir'**
  String get jumadaAlAkhir;

  /// No description provided for @rajab.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get rajab;

  /// No description provided for @shaban.
  ///
  /// In en, this message translates to:
  /// **'Sha\'ban'**
  String get shaban;

  /// No description provided for @ramadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadan;

  /// No description provided for @shawwal.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get shawwal;

  /// No description provided for @dhuAlQidah.
  ///
  /// In en, this message translates to:
  /// **'Dhu Al-Qi\'dah'**
  String get dhuAlQidah;

  /// No description provided for @dhuAlHijjah.
  ///
  /// In en, this message translates to:
  /// **'Dhu Al-Hijjah'**
  String get dhuAlHijjah;

  /// No description provided for @rabiAlAkhir.
  ///
  /// In en, this message translates to:
  /// **'Rabi Al-Akhir'**
  String get rabiAlAkhir;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @notifying.
  ///
  /// In en, this message translates to:
  /// **'Time to check your crop'**
  String get notifying;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select a Time'**
  String get selectTime;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmToDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm to Delete'**
  String get confirmToDelete;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes available'**
  String get noNotes;

  /// No description provided for @imageRequired.
  ///
  /// In en, this message translates to:
  /// **'Image is required'**
  String get imageRequired;

  /// No description provided for @addCrop.
  ///
  /// In en, this message translates to:
  /// **'Add Crop'**
  String get addCrop;

  /// No description provided for @fillCropData.
  ///
  /// In en, this message translates to:
  /// **'Please fill crop data'**
  String get fillCropData;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @ripenessNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ripeness not available'**
  String get ripenessNotAvailable;

  /// No description provided for @estimationNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Estimation not available'**
  String get estimationNotAvailable;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining'**
  String daysRemaining(Object days);

  /// No description provided for @noReminderNeeded.
  ///
  /// In en, this message translates to:
  /// **'No reminder needed. Fruit is already {status}.'**
  String noReminderNeeded(Object status);

  /// No description provided for @noReminderWithoutEstimation.
  ///
  /// In en, this message translates to:
  /// **'No reminder can be created without ripeness estimation.'**
  String get noReminderWithoutEstimation;

  /// No description provided for @reminderSetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Reminder set successfully'**
  String get reminderSetSuccess;

  /// No description provided for @reminderSetFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to set reminder'**
  String get reminderSetFailed;

  /// No description provided for @selectBloomDate.
  ///
  /// In en, this message translates to:
  /// **'Optional: select bloom/fruit set date'**
  String get selectBloomDate;

  /// No description provided for @reminderMessageWithDays.
  ///
  /// In en, this message translates to:
  /// **'Reminder for {fruit}: {days} days remaining until ripeness.'**
  String reminderMessageWithDays(Object fruit, Object days);

  /// No description provided for @reminderMessageSimple.
  ///
  /// In en, this message translates to:
  /// **'Reminder for {fruit} ripeness follow-up.'**
  String reminderMessageSimple(Object fruit);

  /// No description provided for @bloomDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Bloom/Fruit set date: {date}'**
  String bloomDateLabel(Object date);

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {value}%'**
  String confidence(Object value);

  /// No description provided for @ripenessReminders.
  ///
  /// In en, this message translates to:
  /// **'Ripeness Reminders'**
  String get ripenessReminders;

  /// No description provided for @failedLoadReminders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reminders'**
  String get failedLoadReminders;

  /// No description provided for @noRemindersYet.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noRemindersYet;

  /// No description provided for @ripenessReminder.
  ///
  /// In en, this message translates to:
  /// **'Ripeness Reminder'**
  String get ripenessReminder;

  /// No description provided for @viewReminders.
  ///
  /// In en, this message translates to:
  /// **'View Reminders'**
  String get viewReminders;

  /// No description provided for @fillReminderData.
  ///
  /// In en, this message translates to:
  /// **'Please fill the Reminder info'**
  String get fillReminderData;

  /// No description provided for @farmImage.
  ///
  /// In en, this message translates to:
  /// **'Farm Image'**
  String get farmImage;

  /// No description provided for @farmStatistics.
  ///
  /// In en, this message translates to:
  /// **'Farm Statistics'**
  String get farmStatistics;

  /// No description provided for @compareFarmsByCropTypes.
  ///
  /// In en, this message translates to:
  /// **'Compare farms by the number of available crop types.'**
  String get compareFarmsByCropTypes;

  /// No description provided for @compareFarmsByFreshness.
  ///
  /// In en, this message translates to:
  /// **'Compare farms by freshness score based on ripeness analysis.'**
  String get compareFarmsByFreshness;

  /// No description provided for @selectFruitCompareQuantity.
  ///
  /// In en, this message translates to:
  /// **'Select a fruit to compare its quantity across farms.'**
  String get selectFruitCompareQuantity;

  /// No description provided for @compareFruitQuantity.
  ///
  /// In en, this message translates to:
  /// **'Compare farms by the quantity of {fruit}.'**
  String compareFruitQuantity(Object fruit);

  /// No description provided for @cropsLabel.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get cropsLabel;

  /// No description provided for @selectFruit.
  ///
  /// In en, this message translates to:
  /// **'Select fruit'**
  String get selectFruit;

  /// No description provided for @pleaseSelectAtLeast2Farms.
  ///
  /// In en, this message translates to:
  /// **'Please select at least 2 farms to compare.'**
  String get pleaseSelectAtLeast2Farms;

  /// No description provided for @select2To5Farms.
  ///
  /// In en, this message translates to:
  /// **'Select 2 to 5 farms'**
  String get select2To5Farms;

  /// No description provided for @compareUpTo5Farms.
  ///
  /// In en, this message translates to:
  /// **'You can compare up to 5 farms only'**
  String get compareUpTo5Farms;

  /// No description provided for @useNearest4.
  ///
  /// In en, this message translates to:
  /// **'Use nearest 4'**
  String get useNearest4;

  /// No description provided for @defaultSelection.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultSelection;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/5 selected'**
  String selectedCount(Object count);

  /// No description provided for @selectAtLeast2FarmsComparison.
  ///
  /// In en, this message translates to:
  /// **'Select at least 2 farms for comparison.'**
  String get selectAtLeast2FarmsComparison;

  /// No description provided for @searchFarms.
  ///
  /// In en, this message translates to:
  /// **'Search farms...'**
  String get searchFarms;

  /// No description provided for @sortByDistance.
  ///
  /// In en, this message translates to:
  /// **'Sort by distance'**
  String get sortByDistance;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @nearestFirst.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get nearestFirst;

  /// No description provided for @farthestFirst.
  ///
  /// In en, this message translates to:
  /// **'Farthest first'**
  String get farthestFirst;

  /// No description provided for @filterByAvailableFruits.
  ///
  /// In en, this message translates to:
  /// **'Filter by available fruits'**
  String get filterByAvailableFruits;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noFarmsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No farms match your filters'**
  String get noFarmsMatchFilters;

  /// No description provided for @unknownFarmName.
  ///
  /// In en, this message translates to:
  /// **'Unknown Farm'**
  String get unknownFarmName;

  /// No description provided for @cropsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} crops'**
  String cropsCount(Object count);

  /// No description provided for @floweringDate.
  ///
  /// In en, this message translates to:
  /// **'Flowering Date'**
  String get floweringDate;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @mandatory.
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get mandatory;

  /// No description provided for @selectFarmRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a farm'**
  String get selectFarmRequired;

  /// No description provided for @floweringDateHint.
  ///
  /// In en, this message translates to:
  /// **'Select flowering date'**
  String get floweringDateHint;

  /// No description provided for @floweringDateInfo.
  ///
  /// In en, this message translates to:
  /// **'Flowering date helps improve ripeness prediction accuracy.'**
  String get floweringDateInfo;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
