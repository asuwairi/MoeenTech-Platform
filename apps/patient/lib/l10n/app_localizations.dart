import 'package:flutter/material.dart';

class AppLocale {
  static final ValueNotifier<Locale> locale = ValueNotifier(const Locale('en'));

  static bool get isArabic => locale.value.languageCode == 'ar';

  static void setLocale(Locale value) {
    locale.value = value;
  }
}

class S {
  S._(this._code);
  final String _code;

  static S of(BuildContext context) {
    return S._(AppLocale.locale.value.languageCode);
  }

  static S get current => S._(AppLocale.locale.value.languageCode);

  String get _lang => _code.startsWith('ar') ? 'ar' : 'en';
  String _t(String key) => _strings[key]?[_lang] ?? _strings[key]?['en'] ?? key;

  String get appName => _t('appName');
  String get patientApp => _t('patientApp');
  String get welcomePatient => _t('welcomePatient');
  String get loginSubtitle => _t('loginSubtitle');
  String get patientIdOrMrn => _t('patientIdOrMrn');
  String get password => _t('password');
  String get login => _t('login');
  String get forgotPassword => _t('forgotPassword');
  String get demoHint => _t('demoHint');
  String get skip => _t('skip');
  String get next => _t('next');
  String get getStarted => _t('getStarted');
  String get onboard1Title => _t('onboard1Title');
  String get onboard1Desc => _t('onboard1Desc');
  String get onboard2Title => _t('onboard2Title');
  String get onboard2Desc => _t('onboard2Desc');
  String get onboard3Title => _t('onboard3Title');
  String get onboard3Desc => _t('onboard3Desc');
  String get invalidLogin => _t('invalidLogin');
  String get enterId => _t('enterId');
  String get enterPassword => _t('enterPassword');

  String get resetTitle => _t('resetTitle');
  String get resetStepPhone => _t('resetStepPhone');
  String get resetStepCode => _t('resetStepCode');
  String get resetStepPassword => _t('resetStepPassword');
  String get hospitalFile => _t('hospitalFile');
  String get phoneNumber => _t('phoneNumber');
  String get sendCode => _t('sendCode');
  String get verificationCode => _t('verificationCode');
  String get verify => _t('verify');
  String get newPassword => _t('newPassword');
  String get confirmPassword => _t('confirmPassword');
  String get savePassword => _t('savePassword');
  String get codeSent => _t('codeSent');
  String get invalidCode => _t('invalidCode');
  String get passwordMismatch => _t('passwordMismatch');
  String get passwordUpdated => _t('passwordUpdated');
  String get patientNotFound => _t('patientNotFound');
  String get phoneMismatch => _t('phoneMismatch');
  String get backToLogin => _t('backToLogin');

  String get home => _t('home');
  String helloName(String name) => _t('helloName').replaceAll('{name}', name);
  String get nextAppointment => _t('nextAppointment');
  String get latestFromDoctor => _t('latestFromDoctor');
  String get shareProgress => _t('shareProgress');
  String get camera => _t('camera');
  String get gallery => _t('gallery');
  String get sendPhoto => _t('sendPhoto');
  String get photoTab => _t('photoTab');
  String get sendPhotoHelp => _t('sendPhotoHelp');
  String get myVisits => _t('myVisits');
  String get me => _t('me');
  String get takePhoto => _t('takePhoto');
  String get chooseFromGallery => _t('chooseFromGallery');
  String get painQuestion => _t('painQuestion');
  String get less => _t('less');
  String get more => _t('more');
  String get sendToDoctor => _t('sendToDoctor');
  String get openVisits => _t('openVisits');
  String get today => _t('today');
  String get tomorrow => _t('tomorrow');
  String get yesterday => _t('yesterday');
  String inDays(String n) => _t('inDays').replaceAll('{n}', n);
  String daysAgo(String n) => _t('daysAgo').replaceAll('{n}', n);
  String get noDoctorMessage => _t('noDoctorMessage');
  String get myHealth => _t('myHealth');
  String get tapLanguage => _t('tapLanguage');
  String get photosISent => _t('photosISent');
  String get viewDetails => _t('viewDetails');
  String get lastReading => _t('lastReading');
  String get therapy => _t('therapy');
  String get settings => _t('settings');
  String get updates => _t('updates');
  String get appointments => _t('appointments');
  String get health => _t('health');
  String get profile => _t('profile');
  String get logout => _t('logout');

  String get doctorUpdates => _t('doctorUpdates');
  String get myUpdates => _t('myUpdates');
  String get addPhotoUpdate => _t('addPhotoUpdate');
  String get noDoctorUpdates => _t('noDoctorUpdates');
  String get noMyUpdates => _t('noMyUpdates');
  String get updateFromDoctor => _t('updateFromDoctor');
  String get updateFromYou => _t('updateFromYou');
  String get photoAdded => _t('photoAdded');
  String get painLevel => _t('painLevel');
  String get noteOptional => _t('noteOptional');
  String get submitUpdate => _t('submitUpdate');
  String get captureAtLeastOne => _t('captureAtLeastOne');
  String get imageN => _t('imageN');
  String get noImageCaptured => _t('noImageCaptured');
  String get uploading => _t('uploading');
  String get imageUploaded => _t('imageUploaded');
  String get capture => _t('capture');
  String get reset => _t('reset');
  String get chooseGallery => _t('chooseGallery');
  String get selectSymptoms => _t('selectSymptoms');
  String get medicationsHint => _t('medicationsHint');
  String get medBothShort => _t('medBothShort');
  String get submitAnalysis => _t('submitAnalysis');
  String get already4Images => _t('already4Images');
  String get cameraError => _t('cameraError');
  String get cameraPermissionDenied => _t('cameraPermissionDenied');
  String symptom(String key) => _t('sym_$key');

  String get upcoming => _t('upcoming');
  String get previous => _t('previous');
  String get noUpcoming => _t('noUpcoming');
  String get noPrevious => _t('noPrevious');
  String get withDoctor => _t('withDoctor');
  String get result => _t('result');
  String get status => _t('status');
  String get scheduled => _t('scheduled');
  String get completed => _t('completed');
  String get cancelled => _t('cancelled');

  String get labResults => _t('labResults');
  String get medications => _t('medications');
  String get mostRecentMeds => _t('mostRecentMeds');
  String get medHypoglycemic => _t('medHypoglycemic');
  String get medInsulin => _t('medInsulin');
  String get medBoth => _t('medBoth');
  String get currentTherapy => _t('currentTherapy');
  String get bloodSugar => _t('bloodSugar');
  String get hba1c => _t('hba1c');
  String get dateLabel => _t('dateLabel');
  String get noLabs => _t('noLabs');
  String get noMeds => _t('noMeds');

  String get myData => _t('myData');
  String get mrn => _t('mrn');
  String get patientId => _t('patientId');
  String get phone => _t('phone');
  String get diabetesType => _t('diabetesType');
  String get physician => _t('physician');
  String get lastVisit => _t('lastVisit');

  String get appearance => _t('appearance');
  String get light => _t('light');
  String get dark => _t('dark');
  String get language => _t('language');
  String get english => _t('english');
  String get arabic => _t('arabic');
  String get about => _t('about');
  String get aboutSubtitle => _t('aboutSubtitle');

  String risk(String key) => _t('risk_$key');

  // Awareness & events
  String get awareness => _t('awareness');
  String get awarenessTitle => _t('awarenessTitle');
  String get awarenessSubtitle => _t('awarenessSubtitle');
  String get footCareTips => _t('footCareTips');
  String get eventsTitle => _t('eventsTitle');
  String get eventsNote => _t('eventsNote');
  String get all => _t('all');
  String get forums => _t('forums');
  String get conferences => _t('conferences');
  String get courses => _t('courses');
  String get online => _t('online');
  String get inPerson => _t('inPerson');
  String get imInterested => _t('imInterested');
  String get removeInterest => _t('removeInterest');
  String get interestSaved => _t('interestSaved');

  // Doctor chat
  String get chatWithDoctor => _t('chatWithDoctor');
  String chatIntro(String d) => _t('chatIntro').replaceAll('{doctor}', d);
  String get chatReasonHint => _t('chatReasonHint');
  String get requestChat => _t('requestChat');
  String get chatEmergencyNote => _t('chatEmergencyNote');
  String get chatRequestSent => _t('chatRequestSent');
  String get chatPendingTitle => _t('chatPendingTitle');
  String chatPendingBody(String d) =>
      _t('chatPendingBody').replaceAll('{doctor}', d);
  String chatDeclined(String d) => _t('chatDeclined').replaceAll('{doctor}', d);
  String get chatClosed => _t('chatClosed');
  String chatAcceptedBy(String d) =>
      _t('chatAcceptedBy').replaceAll('{doctor}', d);
  String get chatNoMessages => _t('chatNoMessages');
  String get chatTypeMessage => _t('chatTypeMessage');
  String get chatSend => _t('chatSend');
  String get chatSendFailed => _t('chatSendFailed');
  String get chatOffline => _t('chatOffline');
  String get retry => _t('retry');

  static const _strings = <String, Map<String, String>>{
    'appName': {'en': 'Patient Care', 'ar': 'رعاية المريض'},
    'patientApp': {'en': 'Patient App', 'ar': 'تطبيق المريض'},
    'welcomePatient': {'en': 'Welcome', 'ar': 'مرحبًا'},
    'loginSubtitle': {
      'en': 'Sign in with your hospital file number or patient ID',
      'ar': 'سجّل الدخول برقم الملف أو رقم المريض',
    },
    'patientIdOrMrn': {
      'en': 'Patient ID or hospital file (MRN)',
      'ar': 'رقم المريض أو رقم الملف',
    },
    'password': {'en': 'Password', 'ar': 'كلمة المرور'},
    'login': {'en': 'Login', 'ar': 'تسجيل الدخول'},
    'forgotPassword': {'en': 'Forgot password?', 'ar': 'نسيت كلمة المرور؟'},
    'demoHint': {
      'en': 'Demo: MRN-10482 or P-10482 · password 1234',
      'ar': 'تجريبي: MRN-10482 أو P-10482 · كلمة المرور 1234',
    },
    'skip': {'en': 'Skip', 'ar': 'تخطي'},
    'next': {'en': 'Next', 'ar': 'التالي'},
    'getStarted': {'en': 'Get Started', 'ar': 'ابدأ'},
    'onboard1Title': {'en': 'Your care, in one place', 'ar': 'رعايتك في مكان واحد'},
    'onboard1Desc': {
      'en': 'See doctor updates, appointments, labs, and medications.',
      'ar': 'اطّلع على تحديثات الطبيب والمواعيد والتحاليل والأدوية.',
    },
    'onboard2Title': {'en': 'Share your progress', 'ar': 'شارك تقدمك'},
    'onboard2Desc': {
      'en': 'Take photos of your foot between visits so your doctor can follow up.',
      'ar': 'التقط صورًا لقدميك بين الزيارات ليتابع طبيبك حالتك.',
    },
    'onboard3Title': {'en': 'Arabic & English', 'ar': 'عربي وإنجليزي'},
    'onboard3Desc': {
      'en': 'Switch language and appearance anytime from your profile.',
      'ar': 'بدّل اللغة والمظهر في أي وقت من ملفك الشخصي.',
    },
    'invalidLogin': {
      'en': 'File number or password is incorrect',
      'ar': 'رقم الملف أو كلمة المرور غير صحيحة',
    },
    'enterId': {'en': 'Enter your patient ID or MRN', 'ar': 'أدخل رقم المريض أو الملف'},
    'enterPassword': {'en': 'Enter your password', 'ar': 'أدخل كلمة المرور'},
    'resetTitle': {'en': 'Reset password', 'ar': 'إعادة تعيين كلمة المرور'},
    'resetStepPhone': {
      'en': 'Confirm your file number and phone',
      'ar': 'أكد رقم الملف ورقم الجوال',
    },
    'resetStepCode': {
      'en': 'Enter the verification code sent to your phone',
      'ar': 'أدخل رمز التحقق المرسل إلى جوالك',
    },
    'resetStepPassword': {
      'en': 'Choose a new password',
      'ar': 'اختر كلمة مرور جديدة',
    },
    'hospitalFile': {'en': 'Hospital file number (MRN)', 'ar': 'رقم الملف'},
    'phoneNumber': {'en': 'Phone number', 'ar': 'رقم الجوال'},
    'sendCode': {'en': 'Send verification code', 'ar': 'إرسال رمز التحقق'},
    'verificationCode': {'en': 'Verification code', 'ar': 'رمز التحقق'},
    'verify': {'en': 'Verify', 'ar': 'تحقق'},
    'newPassword': {'en': 'New password', 'ar': 'كلمة المرور الجديدة'},
    'confirmPassword': {'en': 'Confirm password', 'ar': 'تأكيد كلمة المرور'},
    'savePassword': {'en': 'Save new password', 'ar': 'حفظ كلمة المرور'},
    'codeSent': {
      'en': 'Demo code: 123456',
      'ar': 'رمز التجريب: 123456',
    },
    'invalidCode': {'en': 'Invalid verification code', 'ar': 'رمز التحقق غير صحيح'},
    'passwordMismatch': {
      'en': 'Passwords do not match',
      'ar': 'كلمتا المرور غير متطابقتين',
    },
    'passwordUpdated': {
      'en': 'Password updated. You can log in now.',
      'ar': 'تم تحديث كلمة المرور. يمكنك تسجيل الدخول الآن.',
    },
    'patientNotFound': {'en': 'Patient file not found', 'ar': 'الملف غير موجود'},
    'phoneMismatch': {
      'en': 'Phone number does not match this file',
      'ar': 'رقم الجوال لا يطابق هذا الملف',
    },
    'backToLogin': {'en': 'Back to login', 'ar': 'العودة لتسجيل الدخول'},
    'home': {'en': 'Home', 'ar': 'الرئيسية'},
    'helloName': {'en': 'Hello, {name}', 'ar': 'مرحبًا، {name}'},
    'nextAppointment': {'en': 'Your next visit', 'ar': 'زيارتك القادمة'},
    'latestFromDoctor': {'en': 'Message from your doctor', 'ar': 'رسالة من طبيبك'},
    'shareProgress': {'en': 'Send a photo', 'ar': 'أرسل صورة'},
    'camera': {'en': 'Camera', 'ar': 'الكاميرا'},
    'gallery': {'en': 'Gallery', 'ar': 'المعرض'},
    'sendPhoto': {'en': 'Send a photo', 'ar': 'أرسل صورة'},
    'photoTab': {'en': 'Photo', 'ar': 'صورة'},
    'sendPhotoHelp': {
      'en': 'Take a picture of your foot for your doctor.',
      'ar': 'التقط صورة لقدميك ليراها طبيبك.',
    },
    'myVisits': {'en': 'Visits', 'ar': 'الزيارات'},
    'me': {'en': 'Me', 'ar': 'حسابي'},
    'takePhoto': {'en': 'Take photo', 'ar': 'التقط صورة'},
    'chooseFromGallery': {'en': 'Choose photo', 'ar': 'اختر صورة'},
    'painQuestion': {'en': 'How much pain today?', 'ar': 'كم الألم اليوم؟'},
    'less': {'en': 'Less', 'ar': 'أقل'},
    'more': {'en': 'More', 'ar': 'أكثر'},
    'sendToDoctor': {'en': 'Send to my doctor', 'ar': 'أرسل لطبيبي'},
    'openVisits': {'en': 'See my visits', 'ar': 'عرض زياراتي'},
    'today': {'en': 'Today', 'ar': 'اليوم'},
    'tomorrow': {'en': 'Tomorrow', 'ar': 'غدًا'},
    'yesterday': {'en': 'Yesterday', 'ar': 'أمس'},
    'inDays': {'en': 'In {n} days', 'ar': 'بعد {n} أيام'},
    'daysAgo': {'en': '{n} days ago', 'ar': 'قبل {n} أيام'},
    'noDoctorMessage': {
      'en': 'No new message from your doctor.',
      'ar': 'لا توجد رسالة جديدة من طبيبك.',
    },
    'myHealth': {'en': 'My health', 'ar': 'صحتي'},
    'tapLanguage': {'en': 'Tap to switch language', 'ar': 'اضغط لتغيير اللغة'},
    'photosISent': {'en': 'Photos I sent', 'ar': 'الصور التي أرسلتها'},
    'viewDetails': {'en': 'View details', 'ar': 'عرض التفاصيل'},
    'lastReading': {'en': 'Last reading', 'ar': 'آخر قراءة'},
    'therapy': {'en': 'Therapy', 'ar': 'العلاج'},
    'settings': {'en': 'Settings', 'ar': 'الإعدادات'},
    'updates': {'en': 'Updates', 'ar': 'التحديثات'},
    'appointments': {'en': 'Appointments', 'ar': 'المواعيد'},
    'health': {'en': 'Health', 'ar': 'الصحة'},
    'profile': {'en': 'Profile', 'ar': 'الملف الشخصي'},
    'logout': {'en': 'Log out', 'ar': 'تسجيل الخروج'},
    'doctorUpdates': {'en': 'From your doctor', 'ar': 'من طبيبك'},
    'myUpdates': {'en': 'My photo updates', 'ar': 'تحديثاتي بالصور'},
    'addPhotoUpdate': {'en': 'Add photo update', 'ar': 'إضافة تحديث بالصورة'},
    'noDoctorUpdates': {
      'en': 'No doctor updates yet.',
      'ar': 'لا توجد تحديثات من الطبيب بعد.',
    },
    'noMyUpdates': {
      'en': 'You have not uploaded photos yet.',
      'ar': 'لم ترفع صورًا بعد.',
    },
    'updateFromDoctor': {'en': 'Doctor', 'ar': 'الطبيب'},
    'updateFromYou': {'en': 'You', 'ar': 'أنت'},
    'photoAdded': {'en': 'Photo update sent to your care team', 'ar': 'تم إرسال التحديث لفريق الرعاية'},
    'painLevel': {'en': 'Pain level', 'ar': 'مستوى الألم'},
    'noteOptional': {'en': 'Note (optional)', 'ar': 'ملاحظة (اختياري)'},
    'submitUpdate': {'en': 'Submit update', 'ar': 'إرسال التحديث'},
    'captureAtLeastOne': {
      'en': 'Please capture at least one photo',
      'ar': 'يرجى التقاط صورة واحدة على الأقل',
    },
    'imageN': {'en': 'Image', 'ar': 'صورة'},
    'noImageCaptured': {
      'en': 'No image captured',
      'ar': 'لا توجد صورة ملتقطة',
    },
    'uploading': {'en': 'Uploading...', 'ar': 'جاري الرفع...'},
    'imageUploaded': {'en': 'Image uploaded', 'ar': 'تم رفع الصورة'},
    'capture': {'en': 'Capture', 'ar': 'التقاط'},
    'reset': {'en': 'Reset', 'ar': 'إعادة الضبط'},
    'chooseGallery': {
      'en': 'Choose from Gallery',
      'ar': 'اختيار من المعرض',
    },
    'selectSymptoms': {'en': 'Select Symptoms', 'ar': 'اختر الأعراض'},
    'medicationsHint': {
      'en':
          'Select hypoglycemic agents, insulin, or both chips if you take both.',
      'ar':
          'حدد خافضات السكر أو الإنسولين، أو الاثنين معًا إذا كنت تأخذ كليهما.',
    },
    'medBothShort': {'en': 'Both', 'ar': 'كلاهما'},
    'submitAnalysis': {
      'en': 'Submit for Analysis',
      'ar': 'إرسال للتحليل',
    },
    'already4Images': {
      'en': '4 images already captured',
      'ar': 'تم التقاط 4 صور بالفعل',
    },
    'cameraError': {'en': 'Camera error', 'ar': 'خطأ في الكاميرا'},
    'cameraPermissionDenied': {
      'en': 'Camera access was blocked. Allow the camera in the browser address bar, then try again.',
      'ar': 'تم حظر الكاميرا. اسمح بالوصول من شريط العنوان ثم حاول مرة أخرى.',
    },
    'sym_fever': {'en': 'Fever', 'ar': 'حمى'},
    'sym_redness': {'en': 'Redness', 'ar': 'احمرار'},
    'sym_swelling': {'en': 'Swelling', 'ar': 'تورّم'},
    'sym_open_wound': {'en': 'Open wound', 'ar': 'جرح مفتوح'},
    'sym_numbness': {'en': 'Numbness', 'ar': 'تنميل'},
    'sym_itching': {'en': 'Itching', 'ar': 'حكة'},
    'sym_fatigue': {'en': 'Fatigue', 'ar': 'إرهاق'},
    'sym_headache': {'en': 'Headache', 'ar': 'صداع'},
    'upcoming': {'en': 'Upcoming', 'ar': 'القادمة'},
    'previous': {'en': 'Previous', 'ar': 'السابقة'},
    'noUpcoming': {'en': 'No upcoming appointments.', 'ar': 'لا توجد مواعيد قادمة.'},
    'noPrevious': {'en': 'No previous appointments.', 'ar': 'لا توجد مواعيد سابقة.'},
    'withDoctor': {'en': 'With', 'ar': 'مع'},
    'result': {'en': 'Result', 'ar': 'النتيجة'},
    'status': {'en': 'Status', 'ar': 'الحالة'},
    'scheduled': {'en': 'Scheduled', 'ar': 'مجدول'},
    'completed': {'en': 'Completed', 'ar': 'مكتمل'},
    'cancelled': {'en': 'Cancelled', 'ar': 'ملغى'},
    'labResults': {'en': 'Lab results', 'ar': 'نتائج المختبر'},
    'medications': {'en': 'Medications', 'ar': 'الأدوية'},
    'mostRecentMeds': {'en': 'Most recent medications', 'ar': 'أحدث الأدوية'},
    'medHypoglycemic': {'en': 'Hypoglycemic agents', 'ar': 'خافضات السكر'},
    'medInsulin': {'en': 'Insulin', 'ar': 'إنسولين'},
    'medBoth': {'en': 'Both hypoglycemic agents and insulin', 'ar': 'خافضات السكر والإنسولين معًا'},
    'currentTherapy': {
      'en': 'Recorded with last image assessment',
      'ar': 'مسجّل مع آخر تقييم بالصور',
    },
    'bloodSugar': {'en': 'Blood sugar', 'ar': 'سكر الدم'},
    'hba1c': {'en': 'HbA1c', 'ar': 'السكر التراكمي'},
    'dateLabel': {'en': 'Date', 'ar': 'التاريخ'},
    'noLabs': {'en': 'No lab results yet.', 'ar': 'لا توجد نتائج مختبر بعد.'},
    'noMeds': {'en': 'No medications listed.', 'ar': 'لا توجد أدوية مسجلة.'},
    'myData': {'en': 'My record', 'ar': 'سجلي'},
    'mrn': {'en': 'Hospital file', 'ar': 'رقم الملف'},
    'patientId': {'en': 'Patient ID', 'ar': 'رقم المريض'},
    'phone': {'en': 'Phone', 'ar': 'الجوال'},
    'diabetesType': {'en': 'Diabetes type', 'ar': 'نوع السكري'},
    'physician': {'en': 'Physician', 'ar': 'الطبيب'},
    'lastVisit': {'en': 'Last visit', 'ar': 'آخر زيارة'},
    'appearance': {'en': 'Appearance', 'ar': 'المظهر'},
    'light': {'en': 'Light', 'ar': 'فاتح'},
    'dark': {'en': 'Dark', 'ar': 'داكن'},
    'language': {'en': 'Language', 'ar': 'اللغة'},
    'english': {'en': 'English', 'ar': 'English'},
    'arabic': {'en': 'العربية', 'ar': 'العربية'},
    'about': {'en': 'About', 'ar': 'حول التطبيق'},
    'aboutSubtitle': {
      'en': 'Patient app for diabetic foot follow-up — English & Arabic.',
      'ar': 'تطبيق المريض لمتابعة القدم السكرية — عربي وإنجليزي.',
    },
    'risk_emergency': {'en': 'Emergency', 'ar': 'طارئة'},
    'risk_high': {'en': 'High', 'ar': 'مرتفعة'},
    'risk_medium': {'en': 'Medium', 'ar': 'متوسطة'},
    'risk_low': {'en': 'Low', 'ar': 'منخفضة'},
    'awareness': {'en': 'Awareness', 'ar': 'التوعية'},
    'awarenessTitle': {
      'en': 'Diabetic foot awareness',
      'ar': 'التوعية بالقدم السكرية',
    },
    'awarenessSubtitle': {
      'en': 'Learn, prevent and stay connected with the community.',
      'ar': 'تعلّم، وقِ نفسك، وكن على تواصل مع المجتمع.',
    },
    'footCareTips': {'en': 'Daily foot care tips', 'ar': 'نصائح يومية للعناية بالقدم'},
    'eventsTitle': {
      'en': 'Forums, conferences & courses',
      'ar': 'المنتديات والمؤتمرات والدورات',
    },
    'eventsNote': {
      'en': 'Sample listings. Dates and venues are confirmed by your care team.',
      'ar': 'قائمة تجريبية. تؤكد فرقة الرعاية المواعيد والأماكن.',
    },
    'all': {'en': 'All', 'ar': 'الكل'},
    'forums': {'en': 'Forums', 'ar': 'المنتديات'},
    'conferences': {'en': 'Conferences', 'ar': 'المؤتمرات'},
    'courses': {'en': 'Courses', 'ar': 'الدورات'},
    'online': {'en': 'Online', 'ar': 'عن بُعد'},
    'inPerson': {'en': 'In person', 'ar': 'حضوري'},
    'imInterested': {'en': "I'm interested", 'ar': 'مهتم بالحضور'},
    'removeInterest': {'en': 'Remove from my list', 'ar': 'إزالة من قائمتي'},
    'interestSaved': {'en': 'Saved to your list', 'ar': 'تمت الإضافة إلى قائمتك'},
    'chatWithDoctor': {'en': 'Chat with my doctor', 'ar': 'محادثة مع طبيبي'},
    'chatIntro': {
      'en': 'You can ask {doctor} to open a chat. The chat starts only if your doctor accepts the request.',
      'ar': 'يمكنك طلب فتح محادثة مع {doctor}. تبدأ المحادثة فقط إذا وافق طبيبك على الطلب.',
    },
    'chatReasonHint': {
      'en': 'What would you like to discuss? (optional)',
      'ar': 'ما الذي تود مناقشته؟ (اختياري)',
    },
    'requestChat': {'en': 'Request chat', 'ar': 'طلب محادثة'},
    'chatEmergencyNote': {
      'en': 'Chat is not for emergencies. If your wound looks worse or you have fever, contact the clinic or emergency services.',
      'ar': 'المحادثة ليست للحالات الطارئة. إذا ساءت حالة الجرح أو ظهرت حمى فتواصل مع العيادة أو الطوارئ.',
    },
    'chatRequestSent': {
      'en': 'Chat request sent to your doctor',
      'ar': 'تم إرسال طلب المحادثة إلى طبيبك',
    },
    'chatPendingTitle': {
      'en': 'Waiting for your doctor',
      'ar': 'بانتظار رد طبيبك',
    },
    'chatPendingBody': {
      'en': 'Your request was sent to {doctor}. You will be able to chat once it is accepted.',
      'ar': 'تم إرسال طلبك إلى {doctor}. ستتمكن من المحادثة بعد قبول الطلب.',
    },
    'chatDeclined': {
      'en': '{doctor} could not accept the chat right now. You can send a new request later or book a visit.',
      'ar': 'لم يتمكن {doctor} من قبول المحادثة الآن. يمكنك إرسال طلب جديد لاحقًا أو حجز زيارة.',
    },
    'chatClosed': {
      'en': 'This chat was closed by your doctor. You can request a new one.',
      'ar': 'أنهى طبيبك هذه المحادثة. يمكنك طلب محادثة جديدة.',
    },
    'chatAcceptedBy': {
      'en': 'Chat open with {doctor}',
      'ar': 'المحادثة مفتوحة مع {doctor}',
    },
    'chatNoMessages': {
      'en': 'Your doctor accepted. Say hello!',
      'ar': 'وافق طبيبك. ابدأ المحادثة!',
    },
    'chatTypeMessage': {'en': 'Type a message', 'ar': 'اكتب رسالة'},
    'chatSend': {'en': 'Send', 'ar': 'إرسال'},
    'chatSendFailed': {
      'en': 'Message was not sent. Please try again.',
      'ar': 'لم يتم إرسال الرسالة. حاول مرة أخرى.',
    },
    'chatOffline': {
      'en': 'Cannot reach the server. Check your connection.',
      'ar': 'تعذر الوصول إلى الخادم. تحقق من الاتصال.',
    },
    'retry': {'en': 'Retry', 'ar': 'إعادة المحاولة'},
  };
}
