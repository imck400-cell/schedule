# تطبيق إدارة الدورات التدريبية

تم إنشاء جميع ملفات مشروع Flutter بنجاح! هذا التطبيق يتيح لك:
- إضافة الدورات بتواريخ ميلادية ويقوم بتحويلها تلقائياً إلى تواريخ هجرية وأسماء الأيام.
- يمنع حجز نفس اليوم لدورتين.
- يجدول إشعارات لتذكيرك قبل الدورة بيوم.
- يمكنك تغيير حالة الدورة (تم التنفيذ، قيد التنفيذ، لم يتم).

## كيفية تشغيل المشروع:

بما أن الأمر `flutter` غير متوفر حالياً في موجه الأوامر الخاص بك، يرجى اتباع الخطوات التالية:

1. تأكد من تثبيت [Flutter SDK](https://docs.flutter.dev/get-started/install) وإضافته إلى مسار النظام (Environment Variables -> PATH).
2. افتح مجلد المشروع `d:\1.6\1.6` في محرر الأكواد (مثل VS Code أو Android Studio).
3. افتح موجه الأوامر داخل هذا المجلد ونفذ الأوامر التالية:
   ```bash
   flutter pub get
   flutter run
   ```

## بنية المشروع:
- `lib/main.dart`: نقطة بداية التطبيق والإعدادات.
- `lib/models/course.dart`: نموذج بيانات الدورة.
- `lib/services/database_helper.dart`: إدارة قاعدة بيانات SQLite لمنع التكرار والحفظ المحلي.
- `lib/services/notification_service.dart`: جدولة التنبيهات باستخدام `flutter_local_notifications`.
- `lib/providers/course_provider.dart`: إدارة حالة الدورات (State Management).
- `lib/screens/dashboard_screen.dart`: الشاشة الرئيسية التي تعرض الدورات وحالتها.
- `lib/screens/add_course_screen.dart`: شاشة إضافة الدورة وإدخال التواريخ.
