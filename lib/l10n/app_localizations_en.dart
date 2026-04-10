// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FixIt';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get langSystem => 'System default';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'Arabic';

  @override
  String get splashServiceReachable => 'Service reachable';

  @override
  String get splashOfflineDemo => 'Offline / demo mode';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingSlide1Title => 'Find experts near you.';

  @override
  String get onboardingSlide1Subtitle =>
      'Book trusted technicians for plumbing, electrical, and more.';

  @override
  String get onboardingSlide2Title => 'Track your technician in real-time.';

  @override
  String get onboardingSlide2Subtitle =>
      'Watch progress on the map from dispatch to arrival.';

  @override
  String get onboardingSlide3Title => 'Secure payments and verified reviews.';

  @override
  String get onboardingSlide3Subtitle =>
      'Transparent pricing and community ratings you can trust.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in with phone or email';

  @override
  String get phoneOrEmail => 'Phone or email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get signIn => 'Sign in';

  @override
  String get newHere => 'New here?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get createAccount => 'Create account';

  @override
  String get createAccountTitle => 'Create account';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get iAmA => 'I am a';

  @override
  String get roleClient => 'Client';

  @override
  String get roleTechnician => 'Technician';

  @override
  String get specialization => 'Specialization';

  @override
  String get register => 'Register';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get resetViaEmailOrPhone => 'Reset via email or phone';

  @override
  String get emailLabel => 'Email';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get sendCode => 'Send code';

  @override
  String get forgotPhoneDevNote =>
      'OTP is logged on the server console (dev). Add /api/auth/reset-password-phone to complete this flow.';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordOpenFromEmail =>
      'Open this screen from the email reset link flow.';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get passwordUpdated => 'Password updated. Sign in.';

  @override
  String get sixDigitCode => '6-digit code';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsNoMatch => 'Passwords do not match';

  @override
  String get updatePassword => 'Update password';

  @override
  String emailColon(String email) {
    return 'Email: $email';
  }

  @override
  String get verifyTitle => 'Verify';

  @override
  String get enterSixDigit => 'Enter the 6-digit code';

  @override
  String sentTo(String phone) {
    return 'Sent to $phone';
  }

  @override
  String get resendRequested => 'Resend requested (wire your SMS provider).';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(String seconds) {
    return 'Resend in 0:$seconds';
  }

  @override
  String get resendReady => 'You can resend now';

  @override
  String get enterAllDigits => 'Enter all 6 digits';

  @override
  String get verifyContinue => 'Verify & continue';

  @override
  String get clientHomeTitle => 'FixIt';

  @override
  String get activeBookings => 'Active bookings';

  @override
  String get searchHint => 'Search services or technicians';

  @override
  String get categories => 'Categories';

  @override
  String get featuredTechnicians => 'Featured technicians';

  @override
  String get seeAll => 'See all';

  @override
  String get noTechniciansYet => 'No technicians yet.';

  @override
  String get categoryPlumbing => 'Plumbing';

  @override
  String get categoryElectrical => 'Electrical';

  @override
  String get categoryCarpentry => 'Carpentry';

  @override
  String get categoryHvac => 'HVAC';

  @override
  String get categoryPainting => 'Painting';

  @override
  String get categoryCleaning => 'Cleaning';

  @override
  String get techniciansTitle => 'Technicians';

  @override
  String maxDistanceKm(int km) {
    return 'Max distance: $km km';
  }

  @override
  String minRating(String value) {
    return 'Minimum rating: $value';
  }

  @override
  String get sortDistance => 'Distance';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortPrice => 'Price';

  @override
  String get noTechniciansFilters => 'No technicians match your filters.';

  @override
  String get serviceRequestTitle => 'Service request';

  @override
  String get requestSubmitted => 'Request submitted';

  @override
  String get jobLocation => 'Job location';

  @override
  String get tapMapHint => 'Tap the map to set the job site.';

  @override
  String get category => 'Category';

  @override
  String get describeProblem => 'Describe the problem';

  @override
  String get addPhotoOptional => 'Add photo (optional)';

  @override
  String imagesAttached(int count) {
    return '$count image(s) attached';
  }

  @override
  String get submitRequest => 'Submit request';

  @override
  String get pickLocationFirst => 'Pick a location on the map.';

  @override
  String get locationError => 'Location error';

  @override
  String get enableLocation =>
      'Please enable location services and grant permissions to find nearby technicians.';

  @override
  String get liveTrackingTitle => 'Live tracking';

  @override
  String get markerYourHome => 'Your location';

  @override
  String get markerTechnician => 'Technician';

  @override
  String get connectedLive => 'Connected to live updates';

  @override
  String get connecting => 'Connecting…';

  @override
  String get waitingTechGps =>
      'Waiting for technician GPS (Socket `location-changed`)…';

  @override
  String get jobRequestsTitle => 'Job requests';

  @override
  String get newJobPing => 'New job ping — incoming request';

  @override
  String get incoming => 'Incoming';

  @override
  String get active => 'Active';

  @override
  String get noActiveJobs => 'No active jobs. Accept a request to start.';

  @override
  String get accept => 'Accept';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get dailyRevenue => 'Daily revenue';

  @override
  String get weeklyRevenue => 'Weekly revenue';

  @override
  String get earningsDemoNote => 'Demo data — connect /api/earnings when ready';

  @override
  String get activeTaskTitle => 'Active task';

  @override
  String statusLabel(String status) {
    return 'Status: $status';
  }

  @override
  String get directionsToClient => 'Directions to client';

  @override
  String get onTheWayGps => 'On the way (share GPS)';

  @override
  String get startWork => 'Start work';

  @override
  String get finishWork => 'Finish work';

  @override
  String get broadcastingGps =>
      'Broadcasting location every 5s via Socket `update-live-location`.';

  @override
  String get bookingNotFound => 'Booking not found';

  @override
  String get book => 'Book';

  @override
  String perHour(String price) {
    return '$price/hr';
  }

  @override
  String kmShort(String distance) {
    return '$distance km';
  }

  @override
  String hoursShort(String hours) {
    return '$hours hrs';
  }

  @override
  String get appStartFailed => 'FixIt failed to start.';

  @override
  String get specPlumber => 'Plumber';

  @override
  String get specElectrician => 'Electrician';

  @override
  String get specCarpenter => 'Carpenter';

  @override
  String get specHvacTech => 'HVAC';

  @override
  String get specPainter => 'Painter';

  @override
  String get specGeneral => 'General';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get onlineStatus => 'Online status';

  @override
  String get isOnline => 'Is online';

  @override
  String get bio => 'Bio';

  @override
  String get bioHint => 'Tell us about yourself...';

  @override
  String get uploadPhoto => 'Upload photo';

  @override
  String get reviews => 'Reviews';

  @override
  String get noReviews => 'No reviews yet';

  @override
  String get writeAReview => 'Write a review';

  @override
  String get rating => 'Rating';

  @override
  String get comment => 'Comment';

  @override
  String get submit => 'Submit';

  @override
  String get reviewSuccess => 'Review submitted successfully';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to log out?';

  @override
  String get logoutConfirmation => 'Are you sure you want to log out?';

  @override
  String get acceptJobConfirmation =>
      'Are you sure you want to accept this job and start working?';

  @override
  String get cancelJobConfirmation =>
      'Are you sure you want to cancel this job?';

  @override
  String get cancelBookingConfirmation =>
      'Are you sure you want to cancel this booking? This action cannot be undone.';

  @override
  String get cancelTaskConfirmation =>
      'Are you sure you want to cancel this task?';

  @override
  String get yesCancel => 'Yes, Cancel';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get technicianProfile => 'Technician Profile';

  @override
  String get jobMap => 'Job Map';

  @override
  String get refreshJobs => 'Refresh Jobs';

  @override
  String get close => 'Close';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get refreshingJobs => 'Refreshing jobs...';

  @override
  String get openTask => 'Open Task';

  @override
  String get acceptJob => 'Accept Job';

  @override
  String get selectCategory => 'Select a category';

  @override
  String get categoryRequired => 'Category is required';

  @override
  String totalEstimate(String price) {
    return 'Total Estimate: \$$price';
  }

  @override
  String get useCurrent => 'Use Current';

  @override
  String get description => 'Description';

  @override
  String get location => 'Location';

  @override
  String get acceptAndStartJob => 'Accept and Start Job';

  @override
  String get noAvailableJobs => 'No available jobs in your area';

  @override
  String kmAway(String distance) {
    return '$distance km away';
  }

  @override
  String get findExpertToday => 'Find your expert today';

  @override
  String get searchRadius => 'Search Radius';

  @override
  String searchRadiusDescription(int radius) {
    return 'Find technicians within $radius km of your location';
  }

  @override
  String get done => 'Done';

  @override
  String get hideExperts => 'Hide Experts';

  @override
  String get showExperts => 'Show Experts';

  @override
  String get myLocation => 'My Location';

  @override
  String get requestService => 'Request Service';

  @override
  String get techOffline => 'Technician is offline and cannot be booked.';

  @override
  String get techWorking => 'Technician is currently working on another task.';

  @override
  String get bookingCancelled => 'Booking Cancelled';

  @override
  String get techConfirmed => 'Technician Confirmed! Tech is now on the way.';

  @override
  String waitingForTech(String name) {
    return 'Waiting for $name...';
  }

  @override
  String searchingForService(String service) {
    return 'Searching for $service...';
  }

  @override
  String get workInProgress => 'Work in progress';

  @override
  String get serviceCompleted => 'Service Completed';

  @override
  String get pricePerHourLabel => 'Price / hr';

  @override
  String get estDuration => 'Est. Duration';

  @override
  String get totalEst => 'Total Est.';

  @override
  String get assignedTechnician => 'Assigned Technician';

  @override
  String get verified => 'Verified';

  @override
  String scheduledFor(String date) {
    return 'Scheduled for $date';
  }

  @override
  String bookingStatusAccepted(String service) {
    return '$service Found';
  }

  @override
  String bookingStatusOnWay(String service) {
    return '$service is on the way';
  }

  @override
  String get liveTracking => 'Live Tracking';

  @override
  String get pending => 'Pending';

  @override
  String get available => 'Available';

  @override
  String get onTheWay => 'On the way';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatNoMessages => 'No messages yet';

  @override
  String get chatTypeMessage => 'Type a message...';

  @override
  String chatBookingId(String id) {
    return 'Chat for Booking: $id';
  }

  @override
  String get chatComingSoon => 'Real-time chat implementation coming soon.';

  @override
  String get chatSent => 'Sent';

  @override
  String get chatDelivered => 'Delivered';

  @override
  String get chatRead => 'Read';

  @override
  String get price => 'Price';

  @override
  String get hours => 'Hours';

  @override
  String priceAmount(String price) {
    return '\$$price';
  }

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get sun => 'Sun';

  @override
  String weekShort(String number) {
    return 'W$number';
  }

  @override
  String get invalidPrice => 'Please enter a valid price';

  @override
  String get invalidHours => 'Please enter valid hours';

  @override
  String get rateService => 'Rate Service';

  @override
  String get howWasService => 'How was the service?';

  @override
  String get reviewCommentHint => 'Write your experience here...';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get reviewSubmitted => 'Review submitted! Thank you.';

  @override
  String get skip => 'Skip';

  @override
  String get start => 'Start';

  @override
  String get statusWaitingConfirmation => 'Waiting Confirmation';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusOnWay => 'On the Way';

  @override
  String get statusArrived => 'Arrived';

  @override
  String get atDestination => 'At Destination';

  @override
  String get arrivedAtClient => 'ARRIVED AT CLIENT';

  @override
  String get statusStarted => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get cash => 'Cash';

  @override
  String get card => 'Card';

  @override
  String get wallet => 'Wallet';

  @override
  String get paymentStatus => 'Payment Status';

  @override
  String get payNow => 'Pay Now';

  @override
  String get paymentSuccess => 'Payment successful!';

  @override
  String get paymentFailed => 'Payment failed. Please try again.';

  @override
  String get confirmPayment => 'Confirm Payment';

  @override
  String get externalMaps => 'External Maps';

  @override
  String get addProofImages => 'Add Proof Images';

  @override
  String get newProofImages => 'New Proof Images';

  @override
  String get drivingToClient => 'DRIVING TO CLIENT';

  @override
  String get calculatingRoute => 'Calculating route...';

  @override
  String get waitClientConfirmation =>
      'Please wait for the client to confirm the price and duration before starting.';

  @override
  String minutesShort(String minutes) {
    return '$minutes min';
  }

  @override
  String get clientDefault => 'Client';

  @override
  String get expertDefault => 'Expert';

  @override
  String errorMsg(Object error) {
    return 'Error: $error';
  }

  @override
  String get bookingNoLongerActive => 'Booking No Longer Active';

  @override
  String get bookingCancelledByClient =>
      'The client has cancelled this booking.';

  @override
  String get bookingMovedBackToPending =>
      'This booking has been moved back to pending state.';

  @override
  String get proofImages => 'Proof Images';
}
