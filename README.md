# تطبيق ع الباب (Flutter) — تطبيق العميل

بيكلم نفس الباك إند بتاع الموقع (`POST https://bns-delivery.pages.dev/api` بـ actions: places, find, menu, order, track, cancel).
مفيش أي تعديل على كود السايت.

## التشغيل
1. نزّل Flutter SDK وتأكد بـ `flutter doctor`.
2. نفّذ: `flutter create abab --org com.eco --platforms android`
3. انسخ `pubspec.yaml` وفولدر `lib/` من هنا فوق اللي اتعمل، وبعدين: `flutter pub get`
4. في `android/app/src/main/AndroidManifest.xml` ضيف جوه `<manifest>` قبل `<application>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
   ```
   وجوه `<manifest>` كمان (عشان الاتصال وواتساب يفتحوا على أندرويد 11+):
   ```xml
   <queries>
     <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
     <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
   </queries>
   ```
5. جرّب على موبايلك: `flutter run`
6. ملف الـ APK: `flutter build apk --release` ← في `build/app/outputs/flutter-apk/app-release.apk`

## تنبيه تجارب
أي أوردر من التطبيق بيدخل الداتابيز الحقيقية. جرّب بأوردر مكتوب فيه "تجربة" وامسحه بعدها، أو وجّه `Api.origin` لنسخة تجريبية.

## بناء الـ APK أونلاين من غير ما تنزّل حاجة (GitHub Actions)
1. اعمل حساب على github.com وعمل Repository جديد (Private أحسن).
2. ارفع كل محتويات المشروع (بما فيها فولدر `.github`) على الـ Repository.
3. من تاب **Actions** ← **Build APK** ← **Run workflow**.
4. بعد 5-8 دقايق افتح الـ run الأخضر، ونزّل **abab-apk** من تحت (Artifacts). جواه `app-release.apk`.
