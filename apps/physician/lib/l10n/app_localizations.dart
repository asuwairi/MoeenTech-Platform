import 'package:flutter/material.dart';

class AppLocale {
  static final ValueNotifier<Locale> locale = ValueNotifier(const Locale('en'));

  static bool get isArabic => locale.value.languageCode == 'ar';

  static void setLocale(Locale value) {
    locale.value = value;
  }

  static void toggle() {
    locale.value =
        isArabic ? const Locale('en') : const Locale('ar');
  }
}

class S {
  S._(this._code);
  final String _code;

  static S of(BuildContext context) {
    return S._(AppLocale.locale.value.languageCode);
  }

  static S get current {
    return S._(AppLocale.locale.value.languageCode);
  }

  String get _lang => _code.startsWith('ar') ? 'ar' : 'en';

  String _t(String key) => _strings[key]?[_lang] ?? _strings[key]?['en'] ?? key;

  // App
  String get appName => _t('appName');
  String get welcomeTitle => _t('welcomeTitle');
  String get skip => _t('skip');
  String get next => _t('next');
  String get getStarted => _t('getStarted');

  // Onboarding
  String get onboard1Title => _t('onboard1Title');
  String get onboard1Desc => _t('onboard1Desc');
  String get onboard2Title => _t('onboard2Title');
  String get onboard2Desc => _t('onboard2Desc');
  String get onboard3Title => _t('onboard3Title');
  String get onboard3Desc => _t('onboard3Desc');

  // Login
  String get doctor => _t('doctor');
  String get enterDoctorName => _t('enterDoctorName');
  String get doctorLoginSubtitle => _t('doctorLoginSubtitle');
  String get nameHint => _t('nameHint');
  String get login => _t('login');

  // Doctor home
  String get doctorApp => _t('doctorApp');
  String get check => _t('check');
  String get results => _t('results');
  String get records => _t('records');
  String get settings => _t('settings');

  // Health check
  String get patientInfo => _t('patientInfo');
  String get patientName => _t('patientName');
  String get patientMrn => _t('patientMrn');
  String get enterPatientNameRequired => _t('enterPatientNameRequired');
  String get captureImages => _t('captureImages');
  String get imageN => _t('imageN');
  String get noImageCaptured => _t('noImageCaptured');
  String get uploading => _t('uploading');
  String get imageUploaded => _t('imageUploaded');
  String get capture => _t('capture');
  String get reset => _t('reset');
  String get chooseGallery => _t('chooseGallery');
  String get painLevel => _t('painLevel');
  String get selectSymptoms => _t('selectSymptoms');
  String get medications => _t('medications');
  String get medicationsHint => _t('medicationsHint');
  String get medHypoglycemic => _t('medHypoglycemic');
  String get medInsulin => _t('medInsulin');
  String get medBoth => _t('medBoth');
  String get medNone => _t('medNone');
  String medication(String key) {
    if (key == 'hypoglycemic') return medHypoglycemic;
    if (key == 'insulin') return medInsulin;
    return key;
  }
  String get submitAnalysis => _t('submitAnalysis');
  String get already4Images => _t('already4Images');
  String get captureAtLeastOne => _t('captureAtLeastOne');
  String get imageReadySnack => _t('imageReadySnack');
  String get cameraError => _t('cameraError');
  String get takePhoto => _t('takePhoto');
  String get cameraPermissionDenied => _t('cameraPermissionDenied');
  String get checkSubmitted => _t('checkSubmitted');

  // Symptoms
  String symptom(String key) => _t('sym_$key');

  // Risk
  String risk(String key) => _t('risk_$key');
  String riskRecommendation(String key) => _t('rec_$key');
  String get riskLevelLabel => _t('riskLevelLabel');
  String get dateLabel => _t('dateLabel');
  String get noResultsYet => _t('noResultsYet');
  String get horizonForecasts => _t('horizonForecasts');
  String get pred24h => _t('pred24h');
  String get pred48h => _t('pred48h');
  String get pred7d => _t('pred7d');
  String get progressionRisk => _t('progressionRisk');
  String get bookAppointment => _t('bookAppointment');
  String get bookAppointmentSubtitle => _t('bookAppointmentSubtitle');
  String get chooseTimeSlot => _t('chooseTimeSlot');
  String get confirmAppointment => _t('confirmAppointment');
  String get urgentAppointmentHint => _t('urgentAppointmentHint');
  String get slotTodayMorning => _t('slotTodayMorning');
  String get slotTodayAfternoon => _t('slotTodayAfternoon');
  String get slotTomorrowMorning => _t('slotTomorrowMorning');
  String get slotTomorrowAfternoon => _t('slotTomorrowAfternoon');
  String get slotInTwoDays => _t('slotInTwoDays');
  String appointmentBooked(String name) =>
      _t('appointmentBooked').replaceAll('{name}', name);

  // Records
  String get previousCheckups => _t('previousCheckups');
  String get noPreviousCheckups => _t('noPreviousCheckups');
  String get labResults => _t('labResults');
  String get bloodSugar => _t('bloodSugar');
  String get symptoms => _t('symptoms');
  String get markReviewed => _t('markReviewed');
  String get images => _t('images');

  // Settings
  String get appearance => _t('appearance');
  String get systemDefault => _t('systemDefault');
  String get light => _t('light');
  String get dark => _t('dark');
  String get language => _t('language');
  String get english => _t('english');
  String get arabic => _t('arabic');
  String get about => _t('about');
  String get aboutSubtitle => _t('aboutSubtitle');

  // Patient chat
  String get chats => _t('chats');
  String get chatRequests => _t('chatRequests');
  String get noChatRequests => _t('noChatRequests');
  String get openChats => _t('openChats');
  String get noOpenChats => _t('noOpenChats');
  String get pastChats => _t('pastChats');
  String get accept => _t('accept');
  String get decline => _t('decline');
  String get cancel => _t('cancel');
  String get chatAcceptedToast => _t('chatAcceptedToast');
  String get chatDeclinedToast => _t('chatDeclinedToast');
  String get chatOffline => _t('chatOffline');
  String get chatSendFailed => _t('chatSendFailed');
  String get chatTypeMessage => _t('chatTypeMessage');
  String get chatNoMessages => _t('chatNoMessages');
  String get chatDeclinedLabel => _t('chatDeclinedLabel');
  String get chatClosedLabel => _t('chatClosedLabel');
  String get closeChat => _t('closeChat');
  String get closeChatConfirm => _t('closeChatConfirm');

  static const _strings = <String, Map<String, String>>{
    'chats': {'en': 'Patient chats', 'ar': 'محادثات المرضى'},
    'chatRequests': {'en': 'Chat requests', 'ar': 'طلبات المحادثة'},
    'noChatRequests': {'en': 'No pending requests.', 'ar': 'لا توجد طلبات معلّقة.'},
    'openChats': {'en': 'Open chats', 'ar': 'المحادثات المفتوحة'},
    'noOpenChats': {'en': 'No open chats.', 'ar': 'لا توجد محادثات مفتوحة.'},
    'pastChats': {'en': 'Past chats', 'ar': 'محادثات سابقة'},
    'accept': {'en': 'Accept', 'ar': 'قبول'},
    'decline': {'en': 'Decline', 'ar': 'رفض'},
    'cancel': {'en': 'Cancel', 'ar': 'إلغاء'},
    'chatAcceptedToast': {'en': 'Chat accepted', 'ar': 'تم قبول المحادثة'},
    'chatDeclinedToast': {'en': 'Request declined', 'ar': 'تم رفض الطلب'},
    'chatOffline': {
      'en': 'Cannot reach the server.',
      'ar': 'تعذر الوصول إلى الخادم.',
    },
    'chatSendFailed': {
      'en': 'Message was not sent. Please try again.',
      'ar': 'لم يتم إرسال الرسالة. حاول مرة أخرى.',
    },
    'chatTypeMessage': {'en': 'Type a message', 'ar': 'اكتب رسالة'},
    'chatNoMessages': {'en': 'No messages yet.', 'ar': 'لا توجد رسائل بعد.'},
    'chatDeclinedLabel': {'en': 'Request declined', 'ar': 'تم رفض الطلب'},
    'chatClosedLabel': {'en': 'This chat is closed.', 'ar': 'هذه المحادثة مغلقة.'},
    'closeChat': {'en': 'Close chat', 'ar': 'إنهاء المحادثة'},
    'closeChatConfirm': {
      'en': 'The patient will no longer be able to message you in this chat.',
      'ar': 'لن يتمكن المريض من مراسلتك في هذه المحادثة.',
    },
    'appName': {'en': 'Health Monitoring', 'ar': 'المراقبة الصحية'},
    'welcomeTitle': {
      'en': 'Welcome, Doctor',
      'ar': 'مرحبًا بك أيها الطبيب',
    },
    'skip': {'en': 'Skip', 'ar': 'تخطي'},
    'next': {'en': 'Next', 'ar': 'التالي'},
    'getStarted': {'en': 'Get Started', 'ar': 'ابدأ'},
    'onboard1Title': {'en': 'Capture & Assess', 'ar': 'التقاط وتقييم'},
    'onboard1Desc': {
      'en': 'Capture clinical images, record pain level and symptoms during the visit.',
      'ar': 'التقط الصور السريرية وسجّل مستوى الألم والأعراض أثناء الزيارة.',
    },
    'onboard2Title': {'en': 'AI Risk Insights', 'ar': 'رؤى الخطورة بالذكاء الاصطناعي'},
    'onboard2Desc': {
      'en': 'Get instant risk levels and recommendations to support your decision.',
      'ar': 'احصل فورًا على مستوى الخطورة والتوصيات لدعم قرارك السريري.',
    },
    'onboard3Title': {'en': 'Case Records', 'ar': 'سجل الحالات'},
    'onboard3Desc': {
      'en': 'Review past assessments and lab history for each patient.',
      'ar': 'راجع التقييمات السابقة وسجل المختبر لكل مريض.',
    },
    'doctor': {'en': 'Doctor', 'ar': 'طبيب'},
    'enterDoctorName': {'en': 'Doctor name', 'ar': 'اسم الطبيب'},
    'doctorLoginSubtitle': {
      'en': 'Physician clinical assessment app',
      'ar': 'تطبيق التقييم السريري للطبيب',
    },
    'nameHint': {'en': 'Name', 'ar': 'الاسم'},
    'login': {'en': 'Login', 'ar': 'تسجيل الدخول'},
    'doctorApp': {'en': 'Doctor App', 'ar': 'تطبيق الطبيب'},
    'check': {'en': 'Check', 'ar': 'فحص'},
    'results': {'en': 'Results', 'ar': 'النتائج'},
    'records': {'en': 'Records', 'ar': 'السجل'},
    'settings': {'en': 'Settings', 'ar': 'الإعدادات'},
    'patientInfo': {'en': 'Patient Information', 'ar': 'معلومات المريض'},
    'patientName': {'en': 'Patient name', 'ar': 'اسم المريض'},
    'patientMrn': {'en': 'MRN (optional)', 'ar': 'رقم الملف (اختياري)'},
    'enterPatientNameRequired': {
      'en': 'Please enter the patient name',
      'ar': 'يرجى إدخال اسم المريض',
    },
    'captureImages': {'en': 'Capture Images', 'ar': 'التقاط الصور'},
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
    'painLevel': {'en': 'Pain Level', 'ar': 'مستوى الألم'},
    'selectSymptoms': {'en': 'Select Symptoms', 'ar': 'اختر الأعراض'},
    'medications': {'en': 'Medications', 'ar': 'الأدوية'},
    'medicationsHint': {
      'en': 'Select hypoglycemic agents, insulin, or both chips if the patient takes both.',
      'ar': 'حدد خافضات السكر أو الإنسولين، أو الاثنين معًا إذا كان المريض يأخذ كليهما.',
    },
    'medHypoglycemic': {
      'en': 'Hypoglycemic agents',
      'ar': 'خافضات السكر',
    },
    'medInsulin': {'en': 'Insulin', 'ar': 'إنسولين'},
    'medBoth': {'en': 'Both', 'ar': 'كلاهما'},
    'medNone': {'en': 'None recorded', 'ar': 'غير مسجّل'},
    'submitAnalysis': {
      'en': 'Submit for Analysis',
      'ar': 'إرسال للتحليل',
    },
    'already4Images': {
      'en': '4 images already captured',
      'ar': 'تم التقاط 4 صور بالفعل',
    },
    'captureAtLeastOne': {
      'en': 'Please capture at least one image',
      'ar': 'يرجى التقاط صورة واحدةً على الأقل',
    },
    'imageReadySnack': {
      'en': 'Image uploaded for analysis',
      'ar': 'تم رفع الصورة للتحليل',
    },
    'cameraError': {'en': 'Camera error', 'ar': 'خطأ في الكاميرا'},
    'takePhoto': {'en': 'Take photo', 'ar': 'التقط صورة'},
    'cameraPermissionDenied': {
      'en': 'Camera access was blocked. Allow the camera in the browser address bar, then try again.',
      'ar': 'تم حظر الكاميرا. اسمح بالوصول من شريط العنوان ثم حاول مرة أخرى.',
    },
    'checkSubmitted': {
      'en': 'Assessment submitted for analysis',
      'ar': 'تم إرسال التقييم للتحليل',
    },
    'sym_fever': {'en': 'Fever', 'ar': 'حمى'},
    'sym_redness': {'en': 'Redness', 'ar': 'احمرار'},
    'sym_swelling': {'en': 'Swelling', 'ar': 'تورّم'},
    'sym_open_wound': {'en': 'Open wound', 'ar': 'جرح مفتوح'},
    'sym_numbness': {'en': 'Numbness', 'ar': 'تنميل'},
    'sym_itching': {'en': 'Itching', 'ar': 'حكة'},
    'sym_fatigue': {'en': 'Fatigue', 'ar': 'إرهاق'},
    'sym_headache': {'en': 'Headache', 'ar': 'صداع'},
    'risk_emergency': {'en': 'Emergency', 'ar': 'طارئة'},
    'risk_high': {'en': 'High', 'ar': 'مرتفعة'},
    'risk_medium': {'en': 'Medium', 'ar': 'متوسطة'},
    'risk_low': {'en': 'Low', 'ar': 'منخفضة'},
    'rec_emergency': {
      'en': 'Please go to the emergency room immediately or call an ambulance.',
      'ar': 'يرجى التوجه فورًا إلى الطوارئ أو الاتصال بالإسعاف.',
    },
    'rec_high': {
      'en': 'Schedule an urgent appointment within 24–48 hours.',
      'ar': 'حدد موعدًا عاجلاً خلال 24–48 ساعة.',
    },
    'rec_medium': {
      'en': 'Monitor symptoms and book a routine check soon.',
      'ar': 'راقب الأعراض واحجز فحصًا روتينيًا قريبًا.',
    },
    'rec_low': {
      'en': 'Maintain routine care and a healthy lifestyle.',
      'ar': 'حافظ على الرعاية الروتينية ونمط حياة صحي.',
    },
    'riskLevelLabel': {'en': 'Risk Level', 'ar': 'مستوى الخطورة'},
    'dateLabel': {'en': 'Date', 'ar': 'التاريخ'},
    'noResultsYet': {
      'en': 'No results yet. Submit an assessment from Check.',
      'ar': 'لا توجد نتائج بعد. أرسل تقييمًا من تبويب الفحص.',
    },
    'horizonForecasts': {
      'en': 'Horizon forecasts',
      'ar': 'توقعات المدى الزمني',
    },
    'pred24h': {'en': '1 day', 'ar': 'يوم واحد'},
    'pred48h': {'en': '2 days', 'ar': 'يومان'},
    'pred7d': {'en': '7 days', 'ar': '7 أيام'},
    'progressionRisk': {
      'en': 'Predicted progression risk',
      'ar': 'احتمال التطور المتوقع',
    },
    'bookAppointment': {
      'en': 'Book appointment',
      'ar': 'حجز موعد',
    },
    'bookAppointmentSubtitle': {
      'en': 'Select a clinic slot for follow-up based on the risk forecast.',
      'ar': 'اختر موعدًا للمتابعة حسب توقع مستوى الخطورة.',
    },
    'chooseTimeSlot': {
      'en': 'Available time slots',
      'ar': 'المواعيد المتاحة',
    },
    'confirmAppointment': {
      'en': 'Confirm appointment',
      'ar': 'تأكيد الموعد',
    },
    'urgentAppointmentHint': {
      'en': 'Emergency case — prioritize the earliest available slot.',
      'ar': 'حالة طارئة — يُفضّل أقرب موعد متاح.',
    },
    'slotTodayMorning': {
      'en': 'Today · 10:00 AM',
      'ar': 'اليوم · 10:00 ص',
    },
    'slotTodayAfternoon': {
      'en': 'Today · 2:30 PM',
      'ar': 'اليوم · 2:30 م',
    },
    'slotTomorrowMorning': {
      'en': 'Tomorrow · 9:00 AM',
      'ar': 'غدًا · 9:00 ص',
    },
    'slotTomorrowAfternoon': {
      'en': 'Tomorrow · 3:00 PM',
      'ar': 'غدًا · 3:00 م',
    },
    'slotInTwoDays': {
      'en': 'In 2 days · 11:00 AM',
      'ar': 'بعد يومين · 11:00 ص',
    },
    'appointmentBooked': {
      'en': 'Appointment booked for {name}',
      'ar': 'تم حجز موعد لـ {name}',
    },
    'previousCheckups': {
      'en': 'Assessment Records',
      'ar': 'سجل التقييمات',
    },
    'noPreviousCheckups': {
      'en': 'No assessments yet.',
      'ar': 'لا توجد تقييمات بعد.',
    },
    'labResults': {'en': 'Lab Results', 'ar': 'نتائج المختبر'},
    'bloodSugar': {'en': 'Blood Sugar', 'ar': 'سكر الدم'},
    'symptoms': {'en': 'Symptoms', 'ar': 'الأعراض'},
    'markReviewed': {'en': 'Mark Reviewed', 'ar': 'تمت المراجعة'},
    'images': {'en': 'Images', 'ar': 'الصور'},
    'appearance': {'en': 'Appearance', 'ar': 'المظهر'},
    'systemDefault': {'en': 'System Default', 'ar': 'افتراضي النظام'},
    'light': {'en': 'Light', 'ar': 'فاتح'},
    'dark': {'en': 'Dark', 'ar': 'داكن'},
    'language': {'en': 'Language', 'ar': 'اللغة'},
    'english': {'en': 'English', 'ar': 'English'},
    'arabic': {'en': 'العربية', 'ar': 'العربية'},
    'about': {'en': 'About', 'ar': 'حول التطبيق'},
    'aboutSubtitle': {
      'en': 'Physician assessment app: capture images, pain, symptoms — English & Arabic.',
      'ar': 'تطبيق تقييم الطبيب: التقاط الصور والألم والأعراض — عربي وإنجليزي.',
    },
  };
}
