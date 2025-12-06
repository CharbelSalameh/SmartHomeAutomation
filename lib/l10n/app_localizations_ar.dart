// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'أتمتة المنزل الذكي';

  @override
  String get welcome => 'مرحباً';

  @override
  String welcomeBack(String name) {
    return 'مرحباً بعودتك، $name';
  }

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'الاسم الأخير';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get gender => 'الجنس';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get address => 'العنوان';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get security => 'الأمان';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get language => 'اللغة';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get devices => 'الأجهزة';

  @override
  String get addDevice => 'إضافة جهاز';

  @override
  String get deviceName => 'اسم الجهاز';

  @override
  String get room => 'الغرفة';

  @override
  String get deviceType => 'نوع الجهاز';

  @override
  String get submit => 'إرسال';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get update => 'تحديث';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get fillDetails => 'املأ بياناتك للبدء';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get accountInfo => 'معلومات الحساب';

  @override
  String get additionalInfo => 'معلومات إضافية';

  @override
  String get agreeTerms => 'أوافق على الشروط والأحكام';

  @override
  String get noDevices => 'لا توجد أجهزة بعد';

  @override
  String get addFirstDevice => 'أضف جهازك الأول للبدء';

  @override
  String get configureDevice => 'تهيئة جهازك الذكي';

  @override
  String get roomLocation => 'موقع الغرفة';

  @override
  String get customRoom => 'اسم الغرفة المخصص';

  @override
  String get customDeviceType => 'نوع الجهاز المخصص';

  @override
  String get deviceAdded => 'تم إضافة الجهاز بنجاح!';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور بنجاح';

  @override
  String get errorOccurred => 'حدث خطأ';

  @override
  String get tryAgain => 'يرجى المحاولة مرة أخرى';

  @override
  String requiredField(String field) {
    return '$field مطلوب';
  }

  @override
  String get invalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get weakPassword => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

  @override
  String get passwordsDontMatch => 'كلمات المرور غير متطابقة';

  @override
  String get usernameExists => 'اسم المستخدم موجود مسبقاً';

  @override
  String get invalidCredentials => 'بيانات الدخول غير صحيحة';

  @override
  String get noUserFound => 'لم يتم العثور على مستخدم بهذا البريد الإلكتروني';

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get pushNotifications => 'إشعارات الدفع';

  @override
  String get pushNotificationsSubtitle => 'تلقي إشعارات الدفع على جهازك';

  @override
  String get emailNotifications => 'إشعارات البريد الإلكتروني';

  @override
  String get emailNotificationsSubtitle =>
      'تلقي الإشعارات عبر البريد الإلكتروني';

  @override
  String get smsNotifications => 'إشعارات الرسائل القصيرة';

  @override
  String get smsNotificationsSubtitle => 'تلقي الإشعارات عبر الرسائل القصيرة';

  @override
  String get unitPreferences => 'تفضيلات الوحدات';

  @override
  String get temperatureUnit => 'وحدة درجة الحرارة';

  @override
  String get celsius => 'مئوية';

  @override
  String get fahrenheit => 'فهرنهايت';

  @override
  String get distanceUnit => 'وحدة المسافة';

  @override
  String get metric => 'متري';

  @override
  String get imperial => 'إمبراطوري';

  @override
  String get timeFormat => 'تنسيق الوقت';

  @override
  String get dateFormat => 'تنسيق التاريخ';

  @override
  String get privacySettings => 'إعدادات الخصوصية';

  @override
  String get dataUsageTracking => 'تتبع استخدام البيانات';

  @override
  String get dataUsageTrackingSubtitle =>
      'ساعد في تحسين التطبيق من خلال مشاركة بيانات الاستخدام';

  @override
  String get crashReporting => 'تقارير الأعطال';

  @override
  String get analytics => 'التحليلات';

  @override
  String get analyticsSubtitle => 'ساعدنا في فهم كيفية استخدامك للتطبيق';

  @override
  String get locationServices => 'خدمات الموقع';

  @override
  String get locationServicesSubtitle => 'السماح للتطبيق بالوصول إلى موقعك';

  @override
  String get selectTheme => 'اختر المظهر';

  @override
  String get systemDefault => 'النظام الافتراضي';

  @override
  String get lightTheme => 'المظهر الفاتح';

  @override
  String get darkTheme => 'المظهر الداكن';

  @override
  String get resetSettings => 'إعادة تعيين الإعدادات';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get settingsReset => 'تم إعادة تعيين الإعدادات إلى الوضع الافتراضي';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get accountDeletionNotImplemented => 'ميزة حذف الحساب غير منفذة بعد';

  @override
  String get confirm => 'تأكيد';

  @override
  String get couldNotLaunchEmail => 'تعذر فتح تطبيق البريد الإلكتروني';

  @override
  String failedToChangeLanguage(Object error) {
    return 'فشل تغيير اللغة: $error';
  }

  @override
  String get english => 'الإنجليزية';

  @override
  String get french => 'الفرنسية';

  @override
  String get spanish => 'الإسبانية';

  @override
  String get arabic => 'العربية';

  @override
  String get german => 'الألمانية';

  @override
  String languageChangedTo(String language) {
    return 'تم تغيير اللغة إلى $language';
  }

  @override
  String errorChangingPassword(Object error) {
    return 'خطأ في تغيير كلمة المرور: $error';
  }

  @override
  String get crashReportingSubtitle =>
      'الإبلاغ التلقائي عن الأعطال للمساعدة في إصلاح المشكلات';

  @override
  String get appearance => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get appSettings => 'إعدادات التطبيق';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get unitsAndFormat => 'الوحدات والتنسيق';

  @override
  String get privacyAndData => 'الخصوصية والبيانات';

  @override
  String get privacyAndDataSubtitle => 'تحكم في إعدادات الخصوصية الخاصة بك';

  @override
  String get support => 'الدعم';

  @override
  String get reportBug => 'الإبلاغ عن خطأ';

  @override
  String get rateApp => 'قيم التطبيق';

  @override
  String get shareApp => 'شارك التطبيق';

  @override
  String get about => 'حول';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get account => 'الحساب';

  @override
  String get resetSettingsSubtitle =>
      'استعادة جميع الإعدادات إلى الوضع الافتراضي';

  @override
  String get areYouSureReset =>
      'هل أنت متأكد أنك تريد إعادة تعيين جميع الإعدادات إلى قيمها الافتراضية؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get areYouSureDelete =>
      'هل أنت متأكد أنك تريد حذف حسابك؟ لا يمكن التراجع عن هذا الإجراء وسيتم فقد جميع بياناتك بشكل دائم.';

  @override
  String get unknownCountry => 'دولة غير معروفة';
}
