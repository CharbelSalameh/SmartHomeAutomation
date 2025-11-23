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
  String welcomeBack(Object name) {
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
  String requiredField(Object field) {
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
}
