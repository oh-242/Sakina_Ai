import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  String get(String key) {
    if (locale.languageCode == 'ar') {
      return _arabic[key] ?? _english[key] ?? key;
    }
    return _english[key] ?? key;
  }

  static const _english = <String, String>{
    // --- Splash / Brand ---
    'sakinaAi': 'SAKINA AI',
    'sakina': 'SAKINA',
    'digitalTwinHome': 'DIGITAL TWIN HOME',

    // --- Auth Screen ---
    'yourDigitalTwinForMentalWellness': 'Your Digital Twin for Mental Wellness',
    'signIn': 'Sign In',
    'createAccount': 'Create Account',
    'dontHaveAccount': "Don't have an account? Register",
    'alreadyHaveAccount': 'Already have an account? Sign In',
    'username': 'Username',
    'password': 'Password',
    'fullName': 'Full Name',
    'email': 'Email',
    'confirmPassword': 'Confirm Password',
    'birthdate': 'Birthdate',
    'sex': 'Sex',
    'role': 'ROLE',
    'select': 'Select...',
    'male': 'Male',
    'female': 'Female',
    'required': 'Required',
    'atLeast2Chars': 'At least 2 characters',
    'atLeast3Chars': 'At least 3 characters',
    'alphanumericOnly': 'Alphanumeric only',
    'atLeast8Chars': 'At least 8 characters',
    'passwordsDontMatch': 'Passwords do not match',
    'invalidEmail': 'Invalid email',
    'pleaseSelectBirthdate': 'Please select your birthdate.',
    'server': 'Server',
    'serverUrl': 'Server URL',
    'includePort': 'Include port (e.g. :8080)',

    // --- Home Screen ---
    'biometrics': 'BIOMETRICS',
    'workload': 'WORKLOAD',
    'screenTime': 'SCREEN TIME',
    'mood': 'MOOD',
    'bpm': 'bpm',
    'hSleep': 'h sleep',
    'activeTask': 'Active Task',
    'activeTasks': 'Active Tasks',
    'hPerDay': 'h / day',
    'burnout': 'BURNOUT',
    'risk': 'RISK',
    'resilient': 'Resilient',
    'steady': 'Steady',
    'fragile': 'Fragile',

    // --- Insights Screen ---
    'yourVitalBalance': 'Your Vital Balance',
    'insightsAndTasks': 'Insights & Tasks',
    'burnoutRisk': 'BURNOUT\nRISK',
    'biometricState': 'BIOMETRIC STATE',
    'sleep': 'SLEEP',
    'sleepQuality': 'Quality',
    'hr': 'HR',
    'restingAvg': 'Resting Avg',
    'activity': 'ACTIVITY',
    'normalized': 'Normalized',
    'tasks': 'TASKS',
    'cancel': 'Cancel',
    'add': 'Add',
    'addTask': 'Add Task',
    'taskTitle': 'Task title...',
    'setDeadline': 'Set deadline',
    'noTasksYet': 'No tasks yet. Tap "Add" to create one.',
    'overdue': 'Overdue',
    'deleteTask': 'Delete Task',
    'delete': 'Delete',
    'deleteConfirm': 'Delete this task?',
    'weeklyMentalReflection': 'Weekly Mental Reflection',
    'mentalReflectionDesc': '3 quick questions to sync your digital twin with your subjective state.',
    'startQuiz': 'Start Quiz',
    'failedToAddTask': 'Failed to add task',

    // --- Radar Screen ---
    'predictiveRadar': 'Predictive Radar',
    'hourForwardScan': '72-Hour Forward Scan',
    'conflictTimeline': 'CONFLICT TIMELINE',
    'environmentalScan': 'ENVIRONMENTAL SCAN',
    'aiRecommendations': 'AI RECOMMENDATIONS',
    'submitMetricsForPredictions': 'Submit your metrics to see conflict predictions.',
    'urgent': 'URGENT',
    'high': 'HIGH',

    // --- Profile Screen ---
    'personalProfile': 'PERSONAL PROFILE',
    'digitalTwinActive': 'Digital Twin Active & Synced',
    'personalInfo': 'Personal Information',
    'permissions': 'PERMISSIONS',
    'healthConnect': 'Health Connect',
    'location': 'Location (Commute)',
    'syncAllData': 'Sync All Data',
    'syncing': 'Syncing...',
    'connected': 'Connected',
    'granted': 'Granted',
    'notAvailable': 'Not available',
    'tapToConnect': 'Tap to connect',
    'tapToGrant': 'Tap to grant',
    'account': 'ACCOUNT',
    'aboutSakinaAI': 'About Sakina AI',
    'signOut': 'Sign Out',
    'signOutConfirm': 'Are you sure you want to sign out?',
    'signOutMessage': 'Your session and local data will be cleared.',
    'confirm': 'Confirm',

    // --- Profile: Metrics Summary ---
    'sleepSummary': 'Sleep Duration',
    'heartRateSummary': 'Heart Rate',
    'activitySummary': 'Physical Activity',
    'screenTimeSummary': 'Screen Time',
    'commuteSummary': 'Commute Time',
    'resilienceSummary': 'Stress Resilience',

    // --- Profile: Hidden Academic Settings ---
    'academicSettings': 'Academic Settings',
    'creditHours': 'Credit Hours',
    'gpa': 'GPA',
    'blackboardPercent': 'Blackboard Performance (%)',
    'absences': 'Absences',
    'resilience': 'Stress Resilience',
    'applyAcademicChanges': 'Apply Academic Changes',

    // --- Quiz Screen ---
    'quizDescription': 'Help your digital twin understand your real-world context.',
    'commuteHoursPerWeek': 'Commute Hours Per Week',
    'commuteSubtitle': 'Self-reported estimate — used when location access is unavailable.',
    'employment': 'Employment',
    'employmentSubtitle': 'Your current employment status and weekly work hours.',
    'resilienceToStress': 'Resilience to Stress',
    'resilienceSubtitle': 'How well do you handle academic and life pressure? (1 = very low, 5 = very high)',
    'workOutsideSchool': 'Work Outside School & Employment',
    'workOutsideSchoolSubtitle': 'Extracurriculars, hobbies, volunteering, clubs — anything else that takes your time.',
    'hours': 'Hours',
    'hrsPerWeek': 'hrs/week',
    'saveResponses': 'Save Responses',
    'saving': 'Saving...',
    'responsesSaved': 'Your responses have been saved!',
    'failedToSave': 'Failed to save. Please check your connection and try again.',
    'none': 'None',
    'student': 'Student',
    'partTime': 'Part-time',
    'fullTime': 'Full-time',
    'freelancer': 'Freelancer',
    'intern': 'Intern',
    'veryLow': 'Very Low',
    'low': 'Low',
    'moderate': 'Moderate',
    'veryHigh': 'Very High',
    'autoDetected': 'Auto-detected',
  };

  static const _arabic = <String, String>{
    // --- Splash / Brand ---
    'sakinaAi': 'سكينة AI',
    'sakina': 'سكينة',
    'digitalTwinHome': 'التوأم الرقمي',

    // --- Auth Screen ---
    'yourDigitalTwinForMentalWellness': 'توأمك الرقمي للصحة النفسية',
    'signIn': 'تسجيل الدخول',
    'createAccount': 'إنشاء حساب',
    'dontHaveAccount': 'ليس لديك حساب؟ سجل الآن',
    'alreadyHaveAccount': 'لديك حساب بالفعل؟ سجل الدخول',
    'username': 'اسم المستخدم',
    'password': 'كلمة المرور',
    'fullName': 'الاسم الكامل',
    'email': 'البريد الإلكتروني',
    'confirmPassword': 'تأكيد كلمة المرور',
    'birthdate': 'تاريخ الميلاد',
    'sex': 'الجنس',
    'role': 'الدور',
    'select': 'اختر...',
    'male': 'ذكر',
    'female': 'أنثى',
    'required': 'مطلوب',
    'atLeast2Chars': 'حرفان على الأقل',
    'atLeast3Chars': '3 أحرف على الأقل',
    'alphanumericOnly': 'أحرف وأرقام فقط',
    'atLeast8Chars': '8 أحرف على الأقل',
    'passwordsDontMatch': 'كلمات المرور غير متطابقة',
    'invalidEmail': 'بريد إلكتروني غير صالح',
    'pleaseSelectBirthdate': 'الرجاء اختيار تاريخ الميلاد.',
    'server': 'الخادم',
    'serverUrl': 'رابط الخادم',
    'includePort': 'أدخل المنفذ (مثال: 8080:)',

    // --- Home Screen ---
    'biometrics': 'القياسات الحيوية',
    'workload': 'عبء العمل',
    'screenTime': 'وقت الشاشة',
    'mood': 'المزاج',
    'bpm': 'نبضة/دقيقة',
    'hSleep': 'ساعة نوم',
    'activeTask': 'مهمة نشطة',
    'activeTasks': 'مهام نشطة',
    'hPerDay': 'ساعة / يوم',
    'burnout': 'الاحتراق',
    'risk': 'الخطر',
    'resilient': 'مرن',
    'steady': 'ثابت',
    'fragile': 'هش',

    // --- Insights Screen ---
    'yourVitalBalance': 'توازنك الحيوي',
    'insightsAndTasks': 'الرؤى والمهام',
    'burnoutRisk': 'خطر\nالاحتراق',
    'biometricState': 'الحالة الحيوية',
    'sleep': 'النوم',
    'sleepQuality': 'الجودة',
    'hr': 'القلب',
    'restingAvg': 'متوسط الراحة',
    'activity': 'النشاط',
    'normalized': 'مُسوّى',
    'tasks': 'المهام',
    'cancel': 'إلغاء',
    'add': 'إضافة',
    'addTask': 'إضافة مهمة',
    'taskTitle': 'عنوان المهمة...',
    'setDeadline': 'تحديد الموعد',
    'noTasksYet': 'لا توجد مهام بعد. اضغط "إضافة" لإنشاء واحدة.',
    'overdue': 'متأخرة',
    'deleteTask': 'حذف المهمة',
    'delete': 'حذف',
    'deleteConfirm': 'هل تريد حذف هذه المهمة؟',
    'weeklyMentalReflection': 'تقييم الصحة النفسية الأسبوعي',
    'mentalReflectionDesc': '3 أسئلة سريعة لمزامنة توأمك الرقمي مع حالتك الذهنية.',
    'startQuiz': 'ابدأ الاختبار',
    'failedToAddTask': 'فشلت إضافة المهمة',

    // --- Radar Screen ---
    'predictiveRadar': 'الرادار التنبؤي',
    'hourForwardScan': 'مسح استشرافي لـ 72 ساعة',
    'conflictTimeline': 'الجدول الزمني للصراعات',
    'environmentalScan': 'المسح البيئي',
    'aiRecommendations': 'توصيات الذكاء الاصطناعي',
    'submitMetricsForPredictions': 'أرسل مقاييسك لرؤية تنبؤات الصراعات.',
    'urgent': 'عاجل',
    'high': 'مرتفع',

    // --- Profile Screen ---
    'personalProfile': 'الملف الشخصي',
    'digitalTwinActive': 'التوأم الرقمي نشط ومتزامن',
    'personalInfo': 'المعلومات الشخصية',
    'permissions': 'الصلاحيات',
    'healthConnect': 'Health Connect',
    'location': 'الموقع (التنقل)',
    'syncAllData': 'مزامنة جميع البيانات',
    'syncing': 'جارٍ المزامنة...',
    'connected': 'متصل',
    'granted': 'ممنوح',
    'notAvailable': 'غير متاح',
    'tapToConnect': 'اضغط للاتصال',
    'tapToGrant': 'اضغط للمنح',
    'account': 'الحساب',
    'aboutSakinaAI': 'حول سكينة AI',
    'signOut': 'تسجيل الخروج',
    'signOutConfirm': 'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
    'signOutMessage': 'سيتم مسح جلستك وبياناتك المحلية.',
    'confirm': 'تأكيد',

    // --- Profile: Metrics Summary ---
    'sleepSummary': 'مدة النوم',
    'heartRateSummary': 'معدل ضربات القلب',
    'activitySummary': 'النشاط البدني',
    'screenTimeSummary': 'وقت الشاشة',
    'commuteSummary': 'وقت التنقل',
    'resilienceSummary': 'المرونة النفسية',

    // --- Profile: Hidden Academic Settings ---
    'academicSettings': 'الإعدادات الأكاديمية',
    'creditHours': 'الساعات المعتمدة',
    'gpa': 'المعدل التراكمي',
    'blackboardPercent': 'أداء البلاك بورد (%)',
    'absences': 'الغيابات',
    'resilience': 'المرونة النفسية',
    'applyAcademicChanges': 'تطبيق التغييرات الأكاديمية',

    // --- Quiz Screen ---
    'quizDescription': 'ساعد توأمك الرقمي على فهم سياقك الواقعي.',
    'commuteHoursPerWeek': 'ساعات التنقل في الأسبوع',
    'commuteSubtitle': 'تقدير ذاتي — يُستخدم عند عدم توفر بيانات الموقع.',
    'employment': 'الحالة الوظيفية',
    'employmentSubtitle': 'حالتك الوظيفية الحالية وساعات العمل الأسبوعية.',
    'resilienceToStress': 'المرونة تجاه الضغط',
    'resilienceSubtitle': 'ما مدى قدرتك على التعامل مع الضغط الأكاديمي والحياتي؟ (1 = منخفضة جداً، 5 = مرتفعة جداً)',
    'workOutsideSchool': 'العمل خارج الدراسة والوظيفة',
    'workOutsideSchoolSubtitle': 'الأنشطة اللامنهجية، الهوايات، التطوع، النوادي — أي شيء آخر يستهلك وقتك.',
    'hours': 'الساعات',
    'hrsPerWeek': 'ساعة/أسبوع',
    'saveResponses': 'حفظ الإجابات',
    'saving': 'جارٍ الحفظ...',
    'responsesSaved': 'تم حفظ إجاباتك!',
    'failedToSave': 'فشل الحفظ. تحقق من اتصالك وحاول مرة أخرى.',
    'none': 'لا يوجد',
    'student': 'طالب',
    'partTime': 'دوام جزئي',
    'fullTime': 'دوام كامل',
    'freelancer': 'عمل حر',
    'intern': 'متدرب',
    'veryLow': 'منخفضة جداً',
    'low': 'منخفضة',
    'moderate': 'متوسطة',
    'veryHigh': 'مرتفعة جداً',
    'autoDetected': 'تم الكشف التلقائي',
  };
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
