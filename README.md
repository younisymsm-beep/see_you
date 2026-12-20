# See You - Flutter Firebase Chat App

تطبيق دردشة متكامل باسم **see you** بالتصميم الداكن، يدعم 3 لغات (**العربية RTL**، **الإنجليزية LTR**، **التركية LTR**)، مع ميزة الحذف التلقائي للصور والفويسات من Firebase Storage بعد تنزيلها محلياً في SQLite.

## خطوات التشغيل وإضافة الشعار:
1. فك الضغط عن الملف.
2. أنشئ مجلد `assets/images/` داخل المشروع وضع صورة الشعار (`شموس.png`) فيه وأعد تسميتها إلى `logo.png`.
3. نفّذ الأمر `flutter pub get`.
4. أنشئ مشروعاً على **Firebase Console** وفعّل:
   - Authentication (Email/Password)
   - Cloud Firestore
   - Firebase Storage
5. اربط التطبيق بـ Firebase عبر `flutterfire configure` أو بوضع `google-services.json` داخل `android/app/`.
6. أضف الصلاحيات في `android/app/src/main/AndroidManifest.xml` قبل وسم `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
```
7. لتغيير أيقونة التطبيق على شاشة الهاتف بنفس الشعار، يمكنك إضافة حزمة `flutter_launcher_icons` لاحقاً.
8. شغّل التطبيق عبر `flutter run`.
