import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'ar': {
      'chats': 'المحادثات',
      'contacts': 'الأشخاص',
      'settings': 'الإعدادات',
      'search_chats': 'ابحث في المحادثات...',
      'search_name': 'ابحث بالاسم...',
      'all': 'الكل',
      'unread': 'غير مقروءة',
      'online': 'متصلون',
      'online_now': 'متصل الآن',
      'other_users': 'باقي المستخدمين',
      'sign_in_title': 'تسجيل الدخول إلى حسابك',
      'sign_in_subtitle': 'محادثات فورية آمنة تحفظ خصوصيتك ومساحة جهازك تلقائياً.',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'name': 'الاسم',
      'login': 'دخول',
      'register': 'إنشاء حساب جديد',
      'no_account': 'ليس لديك حساب؟',
      'have_account': 'لديك حساب بالفعل؟',
      'logout': 'تسجيل الخروج',
      'app_language': 'لغة التطبيق',
      'local_storage': 'التخزين المحلي (SQLite)',
      'local_storage_desc': 'مساحة موفرة بالحذف التلقائي للوسائط بعد التنزيل',
      'new_group': 'مجموعة جديدة',
      'group_name': 'اسم المجموعة...',
      'create': 'إنشاء',
      'write_msg': 'اكتب رسالة...',
      'deleted_msg': 'تم حذف هذه الرسالة',
      'delete_for_me': 'حذف لدي فقط',
      'delete_for_all': 'حذف لدى الجميع',
    },
    'en': {
      'chats': 'Chats',
      'contacts': 'Contacts',
      'settings': 'Settings',
      'search_chats': 'Search chats...',
      'search_name': 'Search by name...',
      'all': 'All',
      'unread': 'Unread',
      'online': 'Online',
      'online_now': 'Online now',
      'other_users': 'Other users',
      'sign_in_title': 'Sign in to your account',
      'sign_in_subtitle': 'Instant secure chats that save your privacy and device storage automatically.',
      'email': 'Email',
      'password': 'Password',
      'name': 'Name',
      'login': 'Sign In',
      'register': 'Create Account',
      'no_account': "Don't have an account?",
      'have_account': 'Already have an account?',
      'logout': 'Log out',
      'app_language': 'App Language',
      'local_storage': 'Local Storage (SQLite)',
      'local_storage_desc': 'Space saved by auto-deleting media after download',
      'new_group': 'New Group',
      'group_name': 'Group name...',
      'create': 'Create',
      'write_msg': 'Write a message...',
      'deleted_msg': 'This message was deleted',
      'delete_for_me': 'Delete for me',
      'delete_for_all': 'Delete for everyone',
    },
    'tr': {
      'chats': 'Sohbetler',
      'contacts': 'Kişiler',
      'settings': 'Ayarlar',
      'search_chats': 'Sohbetlerde ara...',
      'search_name': 'İsme göre ara...',
      'all': 'Tümü',
      'unread': 'Okunmamış',
      'online': 'Çevrimiçi',
      'online_now': 'Şimdi çevrimiçi',
      'other_users': 'Diğer kullanıcılar',
      'sign_in_title': 'Hesabınıza giriş yapın',
      'sign_in_subtitle': 'Gizliliğinizi ve depolama alanınızı otomatik koruyan güvenli sohbetler.',
      'email': 'E-posta',
      'password': 'Şifre',
      'name': 'İsim',
      'login': 'Giriş Yap',
      'register': 'Hesap Oluştur',
      'no_account': 'Hesabınız yok mu?',
      'have_account': 'Zaten hesabınız var mı?',
      'logout': 'Çıkış Yap',
      'app_language': 'Uygulama Dili',
      'local_storage': 'Yerel Depolama (SQLite)',
      'local_storage_desc': 'Medya indirildikten sonra otomatik silinerek alan kazanılır',
      'new_group': 'Yeni Grup',
      'group_name': 'Grup adı...',
      'create': 'Oluştur',
      'write_msg': 'Bir mesaj yazın...',
      'deleted_msg': 'Bu mesaj silindi',
      'delete_for_me': 'Benden sil',
      'delete_for_all': 'Herkesten sil',
    },
  };

  String tr(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en', 'tr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
