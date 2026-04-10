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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FixIt'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get langSystem;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get langArabic;

  /// No description provided for @splashServiceReachable.
  ///
  /// In en, this message translates to:
  /// **'Service reachable'**
  String get splashServiceReachable;

  /// No description provided for @splashOfflineDemo.
  ///
  /// In en, this message translates to:
  /// **'Offline / demo mode'**
  String get splashOfflineDemo;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Find experts near you.'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Book trusted technicians for plumbing, electrical, and more.'**
  String get onboardingSlide1Subtitle;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Track your technician in real-time.'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch progress on the map from dispatch to arrival.'**
  String get onboardingSlide2Subtitle;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Secure payments and verified reviews.'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Transparent pricing and community ratings you can trust.'**
  String get onboardingSlide3Subtitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone or email'**
  String get signInSubtitle;

  /// No description provided for @phoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone or email'**
  String get phoneOrEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newHere;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountTitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @iAmA.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get iAmA;

  /// No description provided for @roleClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// No description provided for @roleTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get roleTechnician;

  /// No description provided for @specialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get specialization;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @resetViaEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Reset via email or phone'**
  String get resetViaEmailOrPhone;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @forgotPhoneDevNote.
  ///
  /// In en, this message translates to:
  /// **'OTP is logged on the server console (dev). Add /api/auth/reset-password-phone to complete this flow.'**
  String get forgotPhoneDevNote;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordOpenFromEmail.
  ///
  /// In en, this message translates to:
  /// **'Open this screen from the email reset link flow.'**
  String get resetPasswordOpenFromEmail;

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordTitle;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in.'**
  String get passwordUpdated;

  /// No description provided for @sixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get sixDigitCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsNoMatch;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @emailColon.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}'**
  String emailColon(String email);

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyTitle;

  /// No description provided for @enterSixDigit.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get enterSixDigit;

  /// No description provided for @sentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {phone}'**
  String sentTo(String phone);

  /// No description provided for @resendRequested.
  ///
  /// In en, this message translates to:
  /// **'Resend requested (wire your SMS provider).'**
  String get resendRequested;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in 0:{seconds}'**
  String resendIn(String seconds);

  /// No description provided for @resendReady.
  ///
  /// In en, this message translates to:
  /// **'You can resend now'**
  String get resendReady;

  /// No description provided for @enterAllDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter all 6 digits'**
  String get enterAllDigits;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & continue'**
  String get verifyContinue;

  /// No description provided for @clientHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'FixIt'**
  String get clientHomeTitle;

  /// No description provided for @activeBookings.
  ///
  /// In en, this message translates to:
  /// **'Active bookings'**
  String get activeBookings;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search services or technicians'**
  String get searchHint;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @featuredTechnicians.
  ///
  /// In en, this message translates to:
  /// **'Featured technicians'**
  String get featuredTechnicians;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noTechniciansYet.
  ///
  /// In en, this message translates to:
  /// **'No technicians yet.'**
  String get noTechniciansYet;

  /// No description provided for @categoryPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get categoryPlumbing;

  /// No description provided for @categoryElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get categoryElectrical;

  /// No description provided for @categoryCarpentry.
  ///
  /// In en, this message translates to:
  /// **'Carpentry'**
  String get categoryCarpentry;

  /// No description provided for @categoryHvac.
  ///
  /// In en, this message translates to:
  /// **'HVAC'**
  String get categoryHvac;

  /// No description provided for @categoryPainting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get categoryPainting;

  /// No description provided for @categoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get categoryCleaning;

  /// No description provided for @techniciansTitle.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get techniciansTitle;

  /// No description provided for @maxDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'Max distance: {km} km'**
  String maxDistanceKm(int km);

  /// No description provided for @minRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating: {value}'**
  String minRating(String value);

  /// No description provided for @sortDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get sortDistance;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sortPrice;

  /// No description provided for @noTechniciansFilters.
  ///
  /// In en, this message translates to:
  /// **'No technicians match your filters.'**
  String get noTechniciansFilters;

  /// No description provided for @serviceRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Service request'**
  String get serviceRequestTitle;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get requestSubmitted;

  /// No description provided for @jobLocation.
  ///
  /// In en, this message translates to:
  /// **'Job location'**
  String get jobLocation;

  /// No description provided for @tapMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set the job site.'**
  String get tapMapHint;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @describeProblem.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get describeProblem;

  /// No description provided for @addPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Add photo (optional)'**
  String get addPhotoOptional;

  /// No description provided for @imagesAttached.
  ///
  /// In en, this message translates to:
  /// **'{count} image(s) attached'**
  String imagesAttached(int count);

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get submitRequest;

  /// No description provided for @pickLocationFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a location on the map.'**
  String get pickLocationFirst;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'Location error'**
  String get locationError;

  /// No description provided for @enableLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services and grant permissions to find nearby technicians.'**
  String get enableLocation;

  /// No description provided for @liveTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get liveTrackingTitle;

  /// No description provided for @markerYourHome.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get markerYourHome;

  /// No description provided for @markerTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get markerTechnician;

  /// No description provided for @connectedLive.
  ///
  /// In en, this message translates to:
  /// **'Connected to live updates'**
  String get connectedLive;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @waitingTechGps.
  ///
  /// In en, this message translates to:
  /// **'Waiting for technician GPS (Socket `location-changed`)…'**
  String get waitingTechGps;

  /// No description provided for @jobRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Job requests'**
  String get jobRequestsTitle;

  /// No description provided for @newJobPing.
  ///
  /// In en, this message translates to:
  /// **'New job ping — incoming request'**
  String get newJobPing;

  /// No description provided for @incoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incoming;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @noActiveJobs.
  ///
  /// In en, this message translates to:
  /// **'No active jobs. Accept a request to start.'**
  String get noActiveJobs;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// No description provided for @dailyRevenue.
  ///
  /// In en, this message translates to:
  /// **'Daily revenue'**
  String get dailyRevenue;

  /// No description provided for @weeklyRevenue.
  ///
  /// In en, this message translates to:
  /// **'Weekly revenue'**
  String get weeklyRevenue;

  /// No description provided for @earningsDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Demo data — connect /api/earnings when ready'**
  String get earningsDemoNote;

  /// No description provided for @activeTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Active task'**
  String get activeTaskTitle;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusLabel(String status);

  /// No description provided for @directionsToClient.
  ///
  /// In en, this message translates to:
  /// **'Directions to client'**
  String get directionsToClient;

  /// No description provided for @onTheWayGps.
  ///
  /// In en, this message translates to:
  /// **'On the way (share GPS)'**
  String get onTheWayGps;

  /// No description provided for @startWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get startWork;

  /// No description provided for @finishWork.
  ///
  /// In en, this message translates to:
  /// **'Finish work'**
  String get finishWork;

  /// No description provided for @broadcastingGps.
  ///
  /// In en, this message translates to:
  /// **'Broadcasting location every 5s via Socket `update-live-location`.'**
  String get broadcastingGps;

  /// No description provided for @bookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Booking not found'**
  String get bookingNotFound;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @perHour.
  ///
  /// In en, this message translates to:
  /// **'{price}/hr'**
  String perHour(String price);

  /// No description provided for @kmShort.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String kmShort(String distance);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} hrs'**
  String hoursShort(String hours);

  /// No description provided for @appStartFailed.
  ///
  /// In en, this message translates to:
  /// **'FixIt failed to start.'**
  String get appStartFailed;

  /// No description provided for @specPlumber.
  ///
  /// In en, this message translates to:
  /// **'Plumber'**
  String get specPlumber;

  /// No description provided for @specElectrician.
  ///
  /// In en, this message translates to:
  /// **'Electrician'**
  String get specElectrician;

  /// No description provided for @specCarpenter.
  ///
  /// In en, this message translates to:
  /// **'Carpenter'**
  String get specCarpenter;

  /// No description provided for @specHvacTech.
  ///
  /// In en, this message translates to:
  /// **'HVAC'**
  String get specHvacTech;

  /// No description provided for @specPainter.
  ///
  /// In en, this message translates to:
  /// **'Painter'**
  String get specPainter;

  /// No description provided for @specGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get specGeneral;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online status'**
  String get onlineStatus;

  /// No description provided for @isOnline.
  ///
  /// In en, this message translates to:
  /// **'Is online'**
  String get isOnline;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @bioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself...'**
  String get bioHint;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get uploadPhoto;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @writeAReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeAReview;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @reviewSuccess.
  ///
  /// In en, this message translates to:
  /// **'Review submitted successfully'**
  String get reviewSuccess;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirm;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmation;

  /// No description provided for @acceptJobConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to accept this job and start working?'**
  String get acceptJobConfirmation;

  /// No description provided for @cancelJobConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this job?'**
  String get cancelJobConfirmation;

  /// No description provided for @cancelBookingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this booking? This action cannot be undone.'**
  String get cancelBookingConfirmation;

  /// No description provided for @cancelTaskConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this task?'**
  String get cancelTaskConfirmation;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get yesCancel;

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

  /// No description provided for @technicianProfile.
  ///
  /// In en, this message translates to:
  /// **'Technician Profile'**
  String get technicianProfile;

  /// No description provided for @jobMap.
  ///
  /// In en, this message translates to:
  /// **'Job Map'**
  String get jobMap;

  /// No description provided for @refreshJobs.
  ///
  /// In en, this message translates to:
  /// **'Refresh Jobs'**
  String get refreshJobs;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @refreshingJobs.
  ///
  /// In en, this message translates to:
  /// **'Refreshing jobs...'**
  String get refreshingJobs;

  /// No description provided for @openTask.
  ///
  /// In en, this message translates to:
  /// **'Open Task'**
  String get openTask;

  /// No description provided for @acceptJob.
  ///
  /// In en, this message translates to:
  /// **'Accept Job'**
  String get acceptJob;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select a category'**
  String get selectCategory;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Category is required'**
  String get categoryRequired;

  /// No description provided for @totalEstimate.
  ///
  /// In en, this message translates to:
  /// **'Total Estimate: \${price}'**
  String totalEstimate(String price);

  /// No description provided for @useCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use Current'**
  String get useCurrent;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @acceptAndStartJob.
  ///
  /// In en, this message translates to:
  /// **'Accept and Start Job'**
  String get acceptAndStartJob;

  /// No description provided for @noAvailableJobs.
  ///
  /// In en, this message translates to:
  /// **'No available jobs in your area'**
  String get noAvailableJobs;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String kmAway(String distance);

  /// No description provided for @findExpertToday.
  ///
  /// In en, this message translates to:
  /// **'Find your expert today'**
  String get findExpertToday;

  /// No description provided for @searchRadius.
  ///
  /// In en, this message translates to:
  /// **'Search Radius'**
  String get searchRadius;

  /// No description provided for @searchRadiusDescription.
  ///
  /// In en, this message translates to:
  /// **'Find technicians within {radius} km of your location'**
  String searchRadiusDescription(int radius);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @hideExperts.
  ///
  /// In en, this message translates to:
  /// **'Hide Experts'**
  String get hideExperts;

  /// No description provided for @showExperts.
  ///
  /// In en, this message translates to:
  /// **'Show Experts'**
  String get showExperts;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My Location'**
  String get myLocation;

  /// No description provided for @requestService.
  ///
  /// In en, this message translates to:
  /// **'Request Service'**
  String get requestService;

  /// No description provided for @techOffline.
  ///
  /// In en, this message translates to:
  /// **'Technician is offline and cannot be booked.'**
  String get techOffline;

  /// No description provided for @techWorking.
  ///
  /// In en, this message translates to:
  /// **'Technician is currently working on another task.'**
  String get techWorking;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking Cancelled'**
  String get bookingCancelled;

  /// No description provided for @techConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Technician Confirmed! Tech is now on the way.'**
  String get techConfirmed;

  /// No description provided for @waitingForTech.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}...'**
  String waitingForTech(String name);

  /// No description provided for @searchingForService.
  ///
  /// In en, this message translates to:
  /// **'Searching for {service}...'**
  String searchingForService(String service);

  /// No description provided for @workInProgress.
  ///
  /// In en, this message translates to:
  /// **'Work in progress'**
  String get workInProgress;

  /// No description provided for @serviceCompleted.
  ///
  /// In en, this message translates to:
  /// **'Service Completed'**
  String get serviceCompleted;

  /// No description provided for @pricePerHourLabel.
  ///
  /// In en, this message translates to:
  /// **'Price / hr'**
  String get pricePerHourLabel;

  /// No description provided for @estDuration.
  ///
  /// In en, this message translates to:
  /// **'Est. Duration'**
  String get estDuration;

  /// No description provided for @totalEst.
  ///
  /// In en, this message translates to:
  /// **'Total Est.'**
  String get totalEst;

  /// No description provided for @assignedTechnician.
  ///
  /// In en, this message translates to:
  /// **'Assigned Technician'**
  String get assignedTechnician;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @scheduledFor.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for {date}'**
  String scheduledFor(String date);

  /// No description provided for @bookingStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'{service} Found'**
  String bookingStatusAccepted(String service);

  /// No description provided for @bookingStatusOnWay.
  ///
  /// In en, this message translates to:
  /// **'{service} is on the way'**
  String bookingStatusOnWay(String service);

  /// No description provided for @liveTracking.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking'**
  String get liveTracking;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @onTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get onTheWay;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatNoMessages;

  /// No description provided for @chatTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chatTypeMessage;

  /// No description provided for @chatBookingId.
  ///
  /// In en, this message translates to:
  /// **'Chat for Booking: {id}'**
  String chatBookingId(String id);

  /// No description provided for @chatComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Real-time chat implementation coming soon.'**
  String get chatComingSoon;

  /// No description provided for @chatSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatSent;

  /// No description provided for @chatDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get chatDelivered;

  /// No description provided for @chatRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get chatRead;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @priceAmount.
  ///
  /// In en, this message translates to:
  /// **'\${price}'**
  String priceAmount(String price);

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

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @weekShort.
  ///
  /// In en, this message translates to:
  /// **'W{number}'**
  String weekShort(String number);

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid price'**
  String get invalidPrice;

  /// No description provided for @invalidHours.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid hours'**
  String get invalidHours;

  /// No description provided for @rateService.
  ///
  /// In en, this message translates to:
  /// **'Rate Service'**
  String get rateService;

  /// No description provided for @howWasService.
  ///
  /// In en, this message translates to:
  /// **'How was the service?'**
  String get howWasService;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write your experience here...'**
  String get reviewCommentHint;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Review submitted! Thank you.'**
  String get reviewSubmitted;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @statusWaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting Confirmation'**
  String get statusWaitingConfirmation;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusOnWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get statusOnWay;

  /// No description provided for @statusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get statusArrived;

  /// No description provided for @atDestination.
  ///
  /// In en, this message translates to:
  /// **'At Destination'**
  String get atDestination;

  /// No description provided for @arrivedAtClient.
  ///
  /// In en, this message translates to:
  /// **'ARRIVED AT CLIENT'**
  String get arrivedAtClient;

  /// No description provided for @statusStarted.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusStarted;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment successful!'**
  String get paymentSuccess;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed. Please try again.'**
  String get paymentFailed;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmPayment;

  /// No description provided for @externalMaps.
  ///
  /// In en, this message translates to:
  /// **'External Maps'**
  String get externalMaps;

  /// No description provided for @addProofImages.
  ///
  /// In en, this message translates to:
  /// **'Add Proof Images'**
  String get addProofImages;

  /// No description provided for @newProofImages.
  ///
  /// In en, this message translates to:
  /// **'New Proof Images'**
  String get newProofImages;

  /// No description provided for @drivingToClient.
  ///
  /// In en, this message translates to:
  /// **'DRIVING TO CLIENT'**
  String get drivingToClient;

  /// No description provided for @calculatingRoute.
  ///
  /// In en, this message translates to:
  /// **'Calculating route...'**
  String get calculatingRoute;

  /// No description provided for @waitClientConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Please wait for the client to confirm the price and duration before starting.'**
  String get waitClientConfirmation;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(String minutes);

  /// No description provided for @clientDefault.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get clientDefault;

  /// No description provided for @expertDefault.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expertDefault;

  /// No description provided for @errorMsg.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorMsg(Object error);

  /// No description provided for @bookingNoLongerActive.
  ///
  /// In en, this message translates to:
  /// **'Booking No Longer Active'**
  String get bookingNoLongerActive;

  /// No description provided for @bookingCancelledByClient.
  ///
  /// In en, this message translates to:
  /// **'The client has cancelled this booking.'**
  String get bookingCancelledByClient;

  /// No description provided for @bookingMovedBackToPending.
  ///
  /// In en, this message translates to:
  /// **'This booking has been moved back to pending state.'**
  String get bookingMovedBackToPending;

  /// No description provided for @proofImages.
  ///
  /// In en, this message translates to:
  /// **'Proof Images'**
  String get proofImages;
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
