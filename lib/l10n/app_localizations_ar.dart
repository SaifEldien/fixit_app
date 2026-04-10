// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'فيكس إت';

  @override
  String get settings => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get langSystem => 'افتراضي الجهاز';

  @override
  String get langEnglish => 'الإنجليزية';

  @override
  String get langArabic => 'العربية';

  @override
  String get splashServiceReachable => 'الخدمة متاحة';

  @override
  String get splashOfflineDemo => 'وضع غير متصل / تجريبي';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ';

  @override
  String get onboardingSlide1Title => 'اعثر على خبراء بالقرب منك.';

  @override
  String get onboardingSlide1Subtitle =>
      'احجز فنيين موثوقين للسباكة والكهرباء وغيرها.';

  @override
  String get onboardingSlide2Title => 'تتبع الفني في الوقت الفعلي.';

  @override
  String get onboardingSlide2Subtitle =>
      'شاهد التقدم على الخريطة من الإرسال حتى الوصول.';

  @override
  String get onboardingSlide3Title => 'مدفوعات آمنة وتقييمات موثقة.';

  @override
  String get onboardingSlide3Subtitle =>
      'أسعار شفافة وتقييمات مجتمعية يمكنك الوثوق بها.';

  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get signInSubtitle => 'سجّل الدخول بالهاتف أو البريد';

  @override
  String get phoneOrEmail => 'الهاتف أو البريد';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get newHere => 'جديد هنا؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get createAccountTitle => 'إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone => 'الهاتف';

  @override
  String get iAmA => 'أنا';

  @override
  String get roleClient => 'عميل';

  @override
  String get roleTechnician => 'فني';

  @override
  String get specialization => 'التخصص';

  @override
  String get register => 'تسجيل';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get resetViaEmailOrPhone => 'إعادة التعيين عبر البريد أو الهاتف';

  @override
  String get emailLabel => 'البريد';

  @override
  String get phoneLabel => 'الهاتف';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get forgotPhoneDevNote =>
      'رمز OTP مسجّل في سجل الخادم (تطوير). أضف /api/auth/reset-password-phone لإكمال التدفق.';

  @override
  String get resetPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordOpenFromEmail =>
      'افتح هذه الشاشة من رابط إعادة التعيين في البريد.';

  @override
  String get newPasswordTitle => 'كلمة مرور جديدة';

  @override
  String get passwordUpdated => 'تم تحديث كلمة المرور. سجّل الدخول.';

  @override
  String get sixDigitCode => 'رمز مكوّن من 6 أرقام';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordsNoMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String emailColon(String email) {
    return 'البريد: $email';
  }

  @override
  String get verifyTitle => 'تحقق';

  @override
  String get enterSixDigit => 'أدخل الرمز المكوّن من 6 أرقام';

  @override
  String sentTo(String phone) {
    return 'أُرسل إلى $phone';
  }

  @override
  String get resendRequested => 'تم طلب إعادة الإرسال (اربط مزود الرسائل).';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendIn(String seconds) {
    return 'إعادة الإرسال خلال 0:$seconds';
  }

  @override
  String get resendReady => 'يمكنك إعادة الإرسال الآن';

  @override
  String get enterAllDigits => 'أدخل الـ 6 أرقام';

  @override
  String get verifyContinue => 'تحقق ومتابعة';

  @override
  String get clientHomeTitle => 'صلحها لى';

  @override
  String get activeBookings => 'الحجوزات النشطة';

  @override
  String get searchHint => 'ابحث عن خدمات أو فنيين';

  @override
  String get categories => 'الفئات';

  @override
  String get featuredTechnicians => 'فنيون مميزون';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get noTechniciansYet => 'لا يوجد فنيون بعد.';

  @override
  String get categoryPlumbing => 'سباكة';

  @override
  String get categoryElectrical => 'كهرباء';

  @override
  String get categoryCarpentry => 'نجارة';

  @override
  String get categoryHvac => 'تكييف';

  @override
  String get categoryPainting => 'دهان';

  @override
  String get categoryCleaning => 'تنظيف';

  @override
  String get techniciansTitle => 'الفنيون';

  @override
  String maxDistanceKm(int km) {
    return 'أقصى مسافة: $km كم';
  }

  @override
  String minRating(String value) {
    return 'أقل تقييم: $value';
  }

  @override
  String get sortDistance => 'المسافة';

  @override
  String get sortRating => 'التقييم';

  @override
  String get sortPrice => 'السعر';

  @override
  String get noTechniciansFilters => 'لا يوجد فنيون يطابقون عوامل التصفية.';

  @override
  String get serviceRequestTitle => 'طلب خدمة';

  @override
  String get requestSubmitted => 'تم إرسال الطلب';

  @override
  String get jobLocation => 'موقع العمل';

  @override
  String get tapMapHint => 'اضغط على الخريطة لتحديد موقع العمل.';

  @override
  String get category => 'الفئة';

  @override
  String get describeProblem => 'صف المشكلة';

  @override
  String get addPhotoOptional => 'إضافة صورة (اختياري)';

  @override
  String imagesAttached(int count) {
    return 'تم إرفاق $count صورة';
  }

  @override
  String get submitRequest => 'إرسال الطلب';

  @override
  String get pickLocationFirst => 'اختر موقعًا على الخريطة.';

  @override
  String get locationError => 'خطأ في الموقع';

  @override
  String get enableLocation =>
      'يرجى تفعيل خدمات الموقع ومنح الأذونات للعثور على فنيين قريبين.';

  @override
  String get liveTrackingTitle => 'تتبع مباشر';

  @override
  String get markerYourHome => 'موقعك';

  @override
  String get markerTechnician => 'الفني';

  @override
  String get connectedLive => 'متصل بالتحديثات المباشرة';

  @override
  String get connecting => 'جارٍ الاتصال…';

  @override
  String get waitingTechGps =>
      'بانتظار موقع الفني (Socket `location-changed`)…';

  @override
  String get jobRequestsTitle => 'طلبات العمل';

  @override
  String get newJobPing => 'تنبيه عمل جديد — طلب وارد';

  @override
  String get incoming => 'وارد';

  @override
  String get active => 'نشط';

  @override
  String get noActiveJobs => 'لا توجد مهام نشطة. اقبل طلبًا للبدء.';

  @override
  String get accept => 'قبول';

  @override
  String get earningsTitle => 'الأرباح';

  @override
  String get dailyRevenue => 'الإيراد اليومي';

  @override
  String get weeklyRevenue => 'الإيراد الأسبوعي';

  @override
  String get earningsDemoNote =>
      'بيانات تجريبية — اربط /api/earnings عند الجاهزية';

  @override
  String get activeTaskTitle => 'مهمة نشطة';

  @override
  String statusLabel(String status) {
    return 'الحالة: $status';
  }

  @override
  String get directionsToClient => 'الاتجاهات إلى العميل';

  @override
  String get onTheWayGps => 'في الطريق (مشاركة الموقع)';

  @override
  String get startWork => 'بدء العمل';

  @override
  String get finishWork => 'إنهاء العمل';

  @override
  String get broadcastingGps =>
      'بث الموقع كل 5 ث عبر Socket `update-live-location`.';

  @override
  String get bookingNotFound => 'الحجز غير موجود';

  @override
  String get book => 'احجز';

  @override
  String perHour(String price) {
    return '$price/ساعة';
  }

  @override
  String kmShort(String distance) {
    return '$distance كم';
  }

  @override
  String hoursShort(String hours) {
    return '$hours ساعة';
  }

  @override
  String get appStartFailed => 'تعذّر تشغيل فيكس إت.';

  @override
  String get specPlumber => 'سبّاك';

  @override
  String get specElectrician => 'كهربائي';

  @override
  String get specCarpenter => 'نجّار';

  @override
  String get specHvacTech => 'تكييف';

  @override
  String get specPainter => 'دهّان';

  @override
  String get specGeneral => 'عام';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get onlineStatus => 'حالة الاتصال';

  @override
  String get isOnline => 'متصل الآن';

  @override
  String get bio => 'نبذة شخصية';

  @override
  String get bioHint => 'أخبرنا عن نفسك...';

  @override
  String get uploadPhoto => 'تحميل صورة';

  @override
  String get reviews => 'التقييمات';

  @override
  String get noReviews => 'لا توجد تقييمات بعد';

  @override
  String get writeAReview => 'كتابة تقييم';

  @override
  String get rating => 'التقييم';

  @override
  String get comment => 'تعليق';

  @override
  String get submit => 'إرسال';

  @override
  String get reviewSuccess => 'تم إرسال التقييم بنجاح';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get logoutConfirmation => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get acceptJobConfirmation =>
      'هل أنت متأكد من قبول هذه المهمة والبدء في العمل؟';

  @override
  String get cancelJobConfirmation => 'هل أنت متأكد من إلغاء هذه المهمة؟';

  @override
  String get cancelBookingConfirmation =>
      'هل أنت متأكد من إلغاء هذا الحجز؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cancelTaskConfirmation => 'هل أنت متأكد من إلغاء هذه المهمة؟';

  @override
  String get yesCancel => 'نعم، إلغاء';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get technicianProfile => 'ملف الفني';

  @override
  String get jobMap => 'خريطة العمل';

  @override
  String get refreshJobs => 'تحديث المهام';

  @override
  String get close => 'إغلاق';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get refreshingJobs => 'جارٍ تحديث المهام...';

  @override
  String get openTask => 'فتح المهمة';

  @override
  String get acceptJob => 'قبول المهمة';

  @override
  String get selectCategory => 'اختر فئة';

  @override
  String get categoryRequired => 'الفئة مطلوبة';

  @override
  String totalEstimate(String price) {
    return 'الإجمالي التقديري: $price\$';
  }

  @override
  String get useCurrent => 'استخدام الموقع الحالي';

  @override
  String get description => 'الوصف';

  @override
  String get location => 'الموقع';

  @override
  String get acceptAndStartJob => 'قبول وبدء المهمة';

  @override
  String get noAvailableJobs => 'لا توجد مهام متاحة في منطقتك';

  @override
  String kmAway(String distance) {
    return 'على بعد $distance كم';
  }

  @override
  String get findExpertToday => 'ابحث عن خبيرك اليوم';

  @override
  String get searchRadius => 'نطاق البحث';

  @override
  String searchRadiusDescription(int radius) {
    return 'ابحث عن فنيين ضمن $radius كم من موقعك';
  }

  @override
  String get done => 'تم';

  @override
  String get hideExperts => 'إخفاء الخبراء';

  @override
  String get showExperts => 'إظهار الخبراء';

  @override
  String get myLocation => 'موقعي';

  @override
  String get requestService => 'طلب خدمة';

  @override
  String get techOffline => 'الفني غير متصل حالياً ولا يمكن حجزه.';

  @override
  String get techWorking => 'الفني مشغول حالياً في مهمة أخرى.';

  @override
  String get bookingCancelled => 'تم إلغاء الحجز';

  @override
  String get techConfirmed => 'تم تأكيد الفني! الفني في الطريق الآن.';

  @override
  String waitingForTech(String name) {
    return 'بانتظار $name...';
  }

  @override
  String searchingForService(String service) {
    return 'جارٍ البحث عن $service...';
  }

  @override
  String get workInProgress => 'العمل جارٍ';

  @override
  String get serviceCompleted => 'اكتملت الخدمة';

  @override
  String get pricePerHourLabel => 'السعر / ساعة';

  @override
  String get estDuration => 'المدة التقديرية';

  @override
  String get totalEst => 'الإجمالي التقديري';

  @override
  String get assignedTechnician => 'الفني المعين';

  @override
  String get verified => 'موثق';

  @override
  String scheduledFor(String date) {
    return 'مجدول في $date';
  }

  @override
  String bookingStatusAccepted(String service) {
    return 'تم العثور على $service';
  }

  @override
  String bookingStatusOnWay(String service) {
    return '$service في الطريق';
  }

  @override
  String get liveTracking => 'تتبع مباشر';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get available => 'متاح';

  @override
  String get onTheWay => 'في الطريق';

  @override
  String get chatTitle => 'المحادثة';

  @override
  String get chatNoMessages => 'لا توجد رسائل بعد';

  @override
  String get chatTypeMessage => 'اكتب رسالة...';

  @override
  String chatBookingId(String id) {
    return 'محادثة الحجز: $id';
  }

  @override
  String get chatComingSoon => 'سيتم تفعيل المحادثة المباشرة قريباً.';

  @override
  String get chatSent => 'تم الإرسال';

  @override
  String get chatDelivered => 'تم التسليم';

  @override
  String get chatRead => 'تمت القراءة';

  @override
  String get price => 'السعر';

  @override
  String get hours => 'الساعات';

  @override
  String priceAmount(String price) {
    return '$price\$';
  }

  @override
  String get mon => 'إثنين';

  @override
  String get tue => 'ثلاثاء';

  @override
  String get wed => 'أربعاء';

  @override
  String get thu => 'خميس';

  @override
  String get fri => 'جمعة';

  @override
  String get sat => 'سبت';

  @override
  String get sun => 'أحد';

  @override
  String weekShort(String number) {
    return 'أ$number';
  }

  @override
  String get invalidPrice => 'يرجى إدخال سعر صحيح';

  @override
  String get invalidHours => 'يرجى إدخال عدد ساعات صحيح';

  @override
  String get rateService => 'تقييم الخدمة';

  @override
  String get howWasService => 'كيف كانت الخدمة؟';

  @override
  String get reviewCommentHint => 'اكتب تجربتك هنا...';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get reviewSubmitted => 'تم إرسال التقييم! شكراً لك.';

  @override
  String get skip => 'تخطي';

  @override
  String get start => 'بدء';

  @override
  String get statusWaitingConfirmation => 'بانتظار التأكيد';

  @override
  String get statusConfirmed => 'مؤكد';

  @override
  String get statusOnWay => 'في الطريق';

  @override
  String get statusArrived => 'وصل الفني';

  @override
  String get atDestination => 'في الوجهة';

  @override
  String get arrivedAtClient => 'وصل إلى العميل';

  @override
  String get statusStarted => 'قيد التنفيذ';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get cash => 'نقداً';

  @override
  String get card => 'بطاقة';

  @override
  String get wallet => 'المحفظة';

  @override
  String get paymentStatus => 'حالة الدفع';

  @override
  String get payNow => 'ادفع الآن';

  @override
  String get paymentSuccess => 'تم الدفع بنجاح!';

  @override
  String get paymentFailed => 'فشل الدفع. يرجى المحاولة مرة أخرى.';

  @override
  String get confirmPayment => 'تأكيد الدفع';

  @override
  String get externalMaps => 'خرائط خارجية';

  @override
  String get addProofImages => 'إضافة صور إثبات';

  @override
  String get newProofImages => 'صور إثبات جديدة';

  @override
  String get drivingToClient => 'جارٍ القيادة إلى العميل';

  @override
  String get calculatingRoute => 'جارٍ حساب المسار...';

  @override
  String get waitClientConfirmation =>
      'يرجى الانتظار حتى يؤكد العميل السعر والمدة قبل البدء.';

  @override
  String minutesShort(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get clientDefault => 'العميل';

  @override
  String get expertDefault => 'الخبير';

  @override
  String errorMsg(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get bookingNoLongerActive => 'الحجز لم يعد نشطاً';

  @override
  String get bookingCancelledByClient => 'قام العميل بإلغاء هذا الحجز.';

  @override
  String get bookingMovedBackToPending =>
      'تمت إعادة هذا الحجز إلى حالة الانتظار.';

  @override
  String get proofImages => 'صور الإثبات';
}
