import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppLang {
  static String code = 'en';
}

String trs(String text) => trText(text, AppLang.code);

String trText(String text, String code) {
  if (code != 'ar' || text.isEmpty) return text;
  return _translate(text);
}

String _translate(String s) {
  final direct = _ar[s];
  if (direct != null) return direct;

  final t = s.trim();
  if (t.isEmpty || !RegExp(r'[A-Za-z]').hasMatch(t)) return s;

  final trimmed = _ar[t];
  if (trimmed != null) return s.replaceFirst(t, trimmed);

  if (t.startsWith('Exception: ')) return _translate(t.substring(11));

  for (final p in _patterns) {
    final m = p.regex.firstMatch(t);
    if (m != null) return p.build(m);
  }

  if (t.contains(' · ')) {
    final parts = t.split(' · ');
    final out = parts.map(_translate).toList();
    var changed = false;
    for (var i = 0; i < parts.length; i++) {
      if (parts[i] != out[i]) changed = true;
    }
    if (changed) return out.join(' · ');
  }

  final cap = t[0].toUpperCase() + t.substring(1).toLowerCase();
  final byCase = _ar[cap];
  if (byCase != null) return byCase;

  assert(() {
    debugPrint('Missing translation [ar]: $t');
    return true;
  }());
  return s;
}

class _P {
  final RegExp regex;
  final String Function(RegExpMatch m) build;
  _P(String pattern, this.build) : regex = RegExp(pattern, dotAll: true);
}

final List<_P> _patterns = [
  _P(r'^Shared skills: (.*)$', (m) => 'المهارات المشتركة: ${m[1]}'),
  _P(
    r'^(\d+) new messages in (.+)\. Latest from (.+?): (.*)$',
    (m) => '${m[1]} رسائل جديدة في ${m[2]}. آخر رسالة من ${m[3]}: ${m[4]}',
  ),
  _P(
    r'^(.+?) sent a message in (.+?): (.*)$',
    (m) => 'أرسل ${m[1]} رسالة في ${m[2]}: ${m[3]}',
  ),
  _P(r'^Additional skills: (.*)$', (m) => 'مهارات إضافية: ${m[1]}'),
  _P(r'^(.+) is required\.$', (m) => '${_translate(m[1]!)} مطلوب.'),
  _P(r'^Welcome, (.+)!$', (m) => 'أهلاً، ${m[1]}!'),
  _P(r'^Hey, (.+)$', (m) => 'أهلاً، ${m[1]}'),
  _P(
    r'^(\d+) planned tasks\. Define roles and milestones before publishing\.$',
    (m) => '${m[1]} مهام مخططة. حدّد الأدوار والمراحل قبل النشر.',
  ),
  _P(
    r'^Delete "(.+)" and its workspace, tasks, collaboration requests, saved entries and related notifications\? This cannot be undone\. The GitHub repository will not be deleted\.$',
    (m) =>
        'حذف "${m[1]}" ومساحة عمله ومهامه وطلبات التعاون والمحفوظات والإشعارات المرتبطة به؟ لا يمكن التراجع عن هذا الإجراء. لن يتم حذف مستودع GitHub.',
  ),
  _P(
    r'^Contribute on (.+) tasks and collaborate with the project maintainers\.$',
    (m) => 'ساهم في مهام بمستوى ${_translate(m[1]!)} وتعاون مع مشرفي المشروع.',
  ),
  _P(r'^Stars: (.*)$', (m) => 'النجوم: ${m[1]}'),
  _P(r'^Forks: (.*)$', (m) => 'التفرعات: ${m[1]}'),
  _P(r'^License: (.*)$', (m) => 'الرخصة: ${m[1]}'),
  _P(
    r'^(\d+)% listed skill coverage$',
    (m) => '${m[1]}% تغطية للمهارات المدرجة',
  ),
  _P(r'^STATUS: (.*)$', (m) => 'الحالة: ${_translate(m[1]!)}'),
  _P(r'^by (.+)$', (m) => 'بواسطة ${m[1]}'),
  _P(
    r'^Difficulty: (.+) · Contribution: (.+)$',
    (m) => 'المستوى: ${_translate(m[1]!)} · نوع المساهمة: ${_translate(m[2]!)}',
  ),
  _P(
    r'^Skill gaps: (.*)\. Generate or replace a roadmap to focus on these skills\.$',
    (m) =>
        'فجوات المهارات: ${m[1]}. أنشئ خارطة طريق أو استبدلها للتركيز على هذه المهارات.',
  ),
  _P(r'^Suggested skill gaps: (.*)$', (m) => 'فجوات مهارات مقترحة: ${m[1]}'),
  _P(r'^(\d+)/(\d+) milestones$', (m) => '${m[1]}/${m[2]} مراحل'),
  _P(r'^(\d+) / (\d+) milestones$', (m) => '${m[1]} / ${m[2]} مراحل'),
  _P(
    r'^(\d+) of (\d+) milestones completed$',
    (m) => 'تم إنجاز ${m[1]} من ${m[2]} مراحل',
  ),
  _P(r'^(\d+) of (\d+) milestones$', (m) => '${m[1]} من ${m[2]} مراحل'),
  _P(r'^(\d+)% objectives$', (m) => '${m[1]}% من الأهداف'),
  _P(r'^(\d+) milestones$', (m) => '${m[1]} مراحل'),
  _P(r'^(\d+) learning milestones$', (m) => '${m[1]} مراحل تعلّم'),
  _P(r'^(\d+)/(\d+) objectives$', (m) => '${m[1]}/${m[2]} أهداف'),
  _P(r'^MILESTONE (\d+)$', (m) => 'المرحلة ${m[1]}'),
  _P(r'^Prerequisites: (.*)$', (m) => 'المتطلبات السابقة: ${m[1]}'),
  _P(r'^Revision: (.*)$', (m) => 'النسخة: ${m[1]}'),
  _P(r'^Building: (.*)$', (m) => 'قيد البناء: ${m[1]}'),
  _P(r'^Up next: (.*)$', (m) => 'التالي: ${m[1]}'),
  _P(r'^PROJECT BLUEPRINT · (.*)$', (m) => 'مخطط المشروع · ${m[1]}'),
  _P(r'^(\d+) projects$', (m) => '${m[1]} مشروع'),
  _P(r'^Unread \((\d+)\)$', (m) => 'غير المقروءة (${m[1]})'),
  _P(
    r'^Showing the latest (\d+) notifications\.$',
    (m) => 'عرض آخر ${m[1]} إشعار.',
  ),
  _P(
    r'^Notifications, (\d+) unread recent items$',
    (m) => 'الإشعارات، ${m[1]} عناصر حديثة غير مقروءة',
  ),
  _P(
    r'^(.+) wants to collaborate on (.+)\.$',
    (m) => '${m[1]} يريد التعاون في ${m[2]}.',
  ),
  _P(
    r'^Your request to join (.+) was accepted\.$',
    (m) => 'تم قبول طلبك للانضمام إلى ${m[1]}.',
  ),
  _P(
    r'^Your request to join (.+) was declined\.$',
    (m) => 'تم رفض طلبك للانضمام إلى ${m[1]}.',
  ),
  _P(r"^You accepted (.+)\\?['’]s request$", (m) => 'لقد قبلت طلب ${m[1]}'),
  _P(r"^You declined (.+)\\?['’]s request$", (m) => 'لقد رفضت طلب ${m[1]}'),
  _P(r'^(.+) wants to collaborate$', (m) => '${m[1]} يريد التعاون'),
  _P(r'^(\d+) minutes ago$', (m) => 'منذ ${m[1]} دقيقة'),
  _P(r'^(\d+) hours ago$', (m) => 'منذ ${m[1]} ساعة'),
  _P(r'^(\d+) days ago$', (m) => 'منذ ${m[1]} يوم'),
  _P(r'^From: (.+)$', (m) => 'من: ${m[1]}'),
  _P(
    r'^Skill overlap: (\d+)%\. Based on shared skills divided by all distinct skills; not a prediction of teamwork\.$',
    (m) =>
        'تطابق المهارات: ${m[1]}%. محسوب من المهارات المشتركة مقسومة على إجمالي المهارات المختلفة، وليس توقعًا لنجاح العمل الجماعي.',
  ),
  _P(r'^Seen by (\d+)$', (m) => 'شاهدها ${m[1]}'),
  _P(r'^(\d+) team members$', (m) => '${m[1]} أعضاء في الفريق'),
  _P(
    r'^(\d+) / (\d+) tasks approved$',
    (m) => 'تم اعتماد ${m[1]} / ${m[2]} مهام',
  ),
  _P(r'^(\d+) in progress$', (m) => '${m[1]} قيد التنفيذ'),
  _P(r'^(\d+) in review$', (m) => '${m[1]} قيد المراجعة'),
  _P(r'^(\d+) blocked$', (m) => '${m[1]} متوقفة'),
  _P(r'^(\d+) tasks$', (m) => '${m[1]} مهام'),
  _P(r'^(\d+) prerequisites$', (m) => '${m[1]} متطلبات سابقة'),
  _P(r'^(\d+) stars$', (m) => '${m[1]} نجمة'),
  _P(r'^(\d+) open issues$', (m) => '${m[1]} مشكلة مفتوحة'),
  _P(
    r'^This will (accept|decline) the collaboration request for (.+)\.$',
    (m) =>
        'سيتم ${m[1] == 'accept' ? 'قبول' : 'رفض'} طلب التعاون الخاص بـ ${m[2]}.',
  ),
  _P(r'^Evidence: (.*)$', (m) => 'الدليل: ${m[1]}'),
  _P(r'^Review: (.*)$', (m) => 'المراجعة: ${m[1]}'),
  _P(r'^Blocked by: (.*)$', (m) => 'متوقفة بسبب: ${m[1]}'),
  _P(
    r'^Request limit reached\. Try again in (\d+) seconds\.$',
    (m) => 'تم الوصول لحد الطلبات. حاول مرة أخرى بعد ${m[1]} ثانية.',
  ),
  _P(
    r'^Unable to update visibility \((.+)\)\.$',
    (m) => 'تعذر تحديث الظهور (${m[1]}).',
  ),
  _P(
    r'^Unable to link account \((.+)\)\.$',
    (m) => 'تعذر ربط الحساب (${m[1]}).',
  ),
  _P(
    r'^GitHub repository access failed \((\d+)\)\.$',
    (m) => 'فشل الوصول لمستودعات GitHub (${m[1]}).',
  ),
  _P(r'^Add (.+) to reach 100%$', (m) => 'أضف ${m[1]} للوصول إلى 100%'),
  _P(r'^Matching skills: (.*)\.$', (m) => 'المهارات المتطابقة: ${m[1]}.'),
  _P(
    r'^(.+) project discovery failed\.$',
    (m) => 'تعذر اكتشاف المشاريع من ${m[1]}.',
  ),
  _P(
    r'^(.+) official developer documentation$',
    (m) => 'التوثيق الرسمي لـ ${m[1]}',
  ),
];

final Map<String, String> _ar = {
  'Home': 'الرئيسية',
  'Explore': 'استكشاف',
  'Matches': 'التوافقات',
  'Requests': 'الطلبات',
  'Profile': 'الملف الشخصي',
  'Language': 'اللغة',
  'Toggle theme': 'تغيير المظهر',
  'Light mode': 'الوضع الفاتح',
  'Dark mode': 'الوضع الداكن',
  'Projects': 'المشاريع',
  'Developers': 'المطورون',
  'View': 'عرض',
  'Notifications': 'الإشعارات',
  'Back to sign in': 'العودة لتسجيل الدخول',
  'Unable to restore your session.': 'تعذر استعادة جلستك.',
  'Unable to load your profile.': 'تعذر تحميل ملفك الشخصي.',
  'Your profile could not be found. Please sign in again.':
      'لم نجد ملفك الشخصي. سجّل الدخول مرة أخرى.',
  'Unable to register notifications.': 'تعذر تسجيل الإشعارات.',
  'Sign in required': 'تسجيل الدخول مطلوب',
  'Sign in required.': 'تسجيل الدخول مطلوب.',
  'Verified session required.': 'مطلوب جلسة موثّقة.',
  'Verified account required.': 'مطلوب حساب موثّق.',
  'Authentication session changed.': 'تغيرت جلسة المصادقة.',
  'Connect. Collaborate. Evolve.': 'تواصل. تعاون. تطوّر.',
  'Find your people.': 'اعثر على فريقك.',
  'Build something real.': 'ابنِ شيئًا حقيقيًا.',
  'Grow with purpose.': 'تطوّر بهدف.',
  'Discover developers with shared and complementary skills.':
      'اكتشف مطورين بمهارات مشتركة ومكمّلة لمهاراتك.',
  'Find projects that fit your skills and collaborate with other developers.':
      'اعثر على مشاريع تناسب مهاراتك وتعاون مع مطورين آخرين.',
  'Explore personalized learning paths and build the skills you need next.':
      'استكشف مسارات تعلّم مخصصة وابنِ المهارات التي تحتاجها.',
  'Skip': 'تخطي',
  '01 / CONNECT': '01 / تواصل',
  '02 / COLLABORATE': '02 / تعاون',
  '03 / EVOLVE': '03 / تطوّر',
  'Get started': 'ابدأ الآن',
  'Welcome back.': 'مرحبًا بعودتك.',
  'Sign in to continue your developer journey.':
      'سجّل الدخول لتكمل رحلتك كمطوّر.',
  'EMAIL ADDRESS': 'البريد الإلكتروني',
  'PASSWORD': 'كلمة المرور',
  'Enter your password': 'أدخل كلمة المرور',
  'Password is required': 'كلمة المرور مطلوبة',
  'Please enter a valid email': 'من فضلك أدخل بريدًا إلكترونيًا صحيحًا',
  'Forgot password?': 'نسيت كلمة المرور؟',
  'Sign In': 'تسجيل الدخول',
  'Sign in': 'تسجيل الدخول',
  "Don't have an account?": 'ليس لديك حساب؟',
  'Create an account': 'إنشاء حساب',
  'Create account.': 'أنشئ حسابًا.',
  'Join DevSync and find your next collaboration.':
      'انضم إلى DevSync واعثر على تعاونك القادم.',
  'FULL NAME': 'الاسم بالكامل',
  'USERNAME': 'اسم المستخدم',
  'GITHUB USERNAME': 'اسم مستخدم GitHub',
  'Your GitHub username': 'اسم مستخدم GitHub الخاص بك',
  'Enter a valid username (3-30 characters)':
      'أدخل اسم مستخدم صحيح (من 3 إلى 30 حرفًا)',
  'Invalid email address': 'عنوان بريد إلكتروني غير صحيح',
  'At least 8 characters': '8 أحرف على الأقل',
  'Use at least 8 characters': 'استخدم 8 أحرف على الأقل',
  'CONFIRM PASSWORD': 'تأكيد كلمة المرور',
  'Repeat your password': 'أعد كتابة كلمة المرور',
  'Passwords do not match': 'كلمتا المرور غير متطابقتين',
  'Create Account': 'إنشاء الحساب',
  'Already have an account? ': 'لديك حساب بالفعل؟ ',
  'OR CONTINUE WITH': 'أو تابع باستخدام',
  'Google': 'Google',
  'GitHub': 'GitHub',
  'This field is required': 'هذا الحقل مطلوب',
  'Welcome to DevSync!': 'مرحبًا بك في DevSync!',
  'Complete your profile to start your developer journey.':
      'أكمل ملفك الشخصي لتبدأ رحلتك كمطوّر.',
  'Finish Setup': 'إنهاء الإعداد',
  'John Doe': 'محمد أحمد',
  'Verify your email': 'تحقق من بريدك الإلكتروني',
  'Open the verification link sent to:': 'افتح رابط التحقق المُرسل إلى:',
  "I've verified my email": 'لقد تحققت من بريدي',
  'Resend verification email': 'إعادة إرسال رسالة التحقق',
  'Check your inbox': 'تحقق من بريدك الوارد',
  'Forgot Password?': 'نسيت كلمة المرور؟',
  'If an account exists with this email, you will receive a password reset link.': 'إذا كان هناك حساب بهذا البريد، فستصلك رسالة بها رابط إعادة تعيين كلمة المرور.',
  'Enter your email address to receive a password reset link.':
      'أدخل بريدك الإلكتروني لنرسل لك رابط إعادة تعيين كلمة المرور.',
  'Enter a valid email': 'أدخل بريدًا إلكترونيًا صحيحًا',
  'Send Reset Link': 'إرسال رابط إعادة التعيين',
  'Resend link': 'إعادة إرسال الرابط',
  'Use another email': 'استخدم بريدًا آخر',
  'Success': 'تمت العملية بنجاح',
  'Signed in successfully': 'تم تسجيل الدخول بنجاح',
  'Verification email sent.': 'تم إرسال رسالة التحقق.',
  'Your email is not verified yet.': 'لم يتم التحقق من بريدك بعد.',
  'Unable to verify your email.': 'تعذر التحقق من بريدك الإلكتروني.',
  'Unable to sign out.': 'تعذر تسجيل الخروج.',
  'Please enter a valid GitHub username.':
      'من فضلك أدخل اسم مستخدم GitHub صحيحًا.',
  'Unable to create your account.': 'تعذر إنشاء حسابك.',
  'Unable to complete registration. Please try again.':
      'تعذر إكمال التسجيل. حاول مرة أخرى.',
  'Unable to sign in. Please try again.': 'تعذر تسجيل الدخول. حاول مرة أخرى.',
  'Google sign-in was cancelled.': 'تم إلغاء تسجيل الدخول عبر Google.',
  'Google sign-in failed. Please check the app configuration.':
      'فشل تسجيل الدخول عبر Google. تحقق من إعدادات التطبيق.',
  'Unable to sign in with Google.': 'تعذر تسجيل الدخول عبر Google.',
  'Unable to sign in with Google. Please try again.':
      'تعذر تسجيل الدخول عبر Google. حاول مرة أخرى.',
  'Unable to sign in with GitHub. Please try again.':
      'تعذر تسجيل الدخول عبر GitHub. حاول مرة أخرى.',
  'Please sign in first.': 'سجّل الدخول أولًا من فضلك.',
  'Google linking was cancelled.': 'تم إلغاء ربط Google.',
  'Unsupported provider.': 'مزوّد غير مدعوم.',
  'Account linking could not be confirmed. Please try again.':
      'تعذر تأكيد ربط الحساب. حاول مرة أخرى.',
  'Authenticated user not found.': 'لم يتم العثور على المستخدم.',
  'GitHub username not found.': 'اسم مستخدم GitHub غير موجود.',
  'Your profile could not be found.': 'لم نجد ملفك الشخصي.',
  'Your profile is missing required information.':
      'ملفك الشخصي ينقصه بيانات مطلوبة.',
  'Unable to save your profile. Please try again.':
      'تعذر حفظ ملفك الشخصي. حاول مرة أخرى.',
  'GitHub validation unavailable.': 'التحقق من GitHub غير متاح.',
  'Unable to send password reset email.':
      'تعذر إرسال رسالة إعادة تعيين كلمة المرور.',
  'Please enter a valid email address.':
      'من فضلك أدخل بريدًا إلكترونيًا صحيحًا.',
  'This email is already registered. Please sign in.':
      'هذا البريد مسجّل بالفعل. سجّل الدخول.',
  'Please choose a stronger password.': 'اختر كلمة مرور أقوى.',
  'Invalid email or password.': 'البريد أو كلمة المرور غير صحيحة.',
  'This account has been disabled.': 'تم تعطيل هذا الحساب.',
  'Too many attempts. Please try again later.': 'محاولات كثيرة. حاول لاحقًا.',
  'Please check your internet connection.': 'تحقق من اتصالك بالإنترنت.',
  'This email is linked to another sign-in method. Sign in using your original method, then open Profile > Linked Accounts to connect this provider.': 'هذا البريد مرتبط بطريقة تسجيل دخول أخرى. سجّل الدخول بطريقتك الأصلية ثم افتح الملف الشخصي > الحسابات المرتبطة لربط هذه الطريقة.',
  'This credential is linked to another account.':
      'هذه البيانات مرتبطة بحساب آخر.',
  'This sign-in method is currently unavailable.':
      'طريقة تسجيل الدخول هذه غير متاحة حاليًا.',
  'Sign-in was cancelled.': 'تم إلغاء تسجيل الدخول.',
  'Authentication failed. Please try again.': 'فشلت المصادقة. حاول مرة أخرى.',
  'No profile data found.': 'لا توجد بيانات للملف الشخصي.',
  'WORKSPACE / DEVSYNC': 'مساحة العمل / DEVSYNC',
  'Build something meaningful.': 'ابنِ شيئًا ذا قيمة.',
  'Developer': 'مطوّر',
  'My tasks': 'مهامي',
  'Picked for your skills': 'مختارة لمهاراتك',
  'See all': 'عرض الكل',
  'Recommendations unavailable. Pull down to retry.':
      'التوصيات غير متاحة. اسحب للأسفل لإعادة المحاولة.',
  'No recommendations yet. Explore projects to get started.':
      'لا توجد توصيات بعد. استكشف المشاريع للبدء.',
  'Developers to explore': 'مطورون للاستكشاف',
  'Developer matches unavailable. Pull down to retry.':
      'توافقات المطورين غير متاحة. اسحب للأسفل لإعادة المحاولة.',
  'No compatible profiles found yet.': 'لم يتم العثور على ملفات متوافقة بعد.',
  'DISCOVER DIFFERENTLY': 'اكتشف بشكل مختلف',
  'Explore beyond your stack': 'استكشف خارج نطاق مهاراتك',
  'Find projects with one new skill to grow into.':
      'اعثر على مشاريع تضيف لك مهارة جديدة.',
  'FOR YOUR STACK': 'لمهاراتك',
  'No recommendations found.': 'لم يتم العثور على توصيات.',
  'DEVSYNC INTELLIGENCE': 'ذكاء DEVSYNC',
  'Build what fits you.': 'ابنِ ما يناسبك.',
  'Discover projects matched to your skills.': 'اكتشف مشاريع تناسب مهاراتك.',
  'View recommendations': 'عرض التوصيات',
  'Add your GitHub username in Profile':
      'أضف اسم مستخدم GitHub في الملف الشخصي',
  'Collaboration activity': 'نشاط التعاون',
  'View requests': 'عرض الطلبات',
  'Unable to load recent activity.': 'تعذر تحميل النشاط الأخير.',
  'No collaboration activity yet.': 'لا يوجد نشاط تعاون بعد.',
  'Accepted': 'مقبول',
  'Declined': 'مرفوض',
  'Pending': 'قيد الانتظار',
  'Your request was accepted': 'تم قبول طلبك',
  'Your request was declined': 'تم رفض طلبك',
  'Your request is waiting': 'طلبك في الانتظار',
  'Received recently': 'تم الاستلام مؤخرًا',
  'Sent recently': 'تم الإرسال مؤخرًا',
  'Just now': 'الآن',
  'Yesterday': 'أمس',
  'Sent yesterday': 'أُرسل أمس',
  'Could not load your roadmap.': 'تعذر تحميل خارطة الطريق.',
  'Create a personalized learning path based on your skills and goals.':
      'أنشئ مسار تعلّم مخصصًا بناءً على مهاراتك وأهدافك.',
  'Open Growth Studio': 'افتح استوديو النمو',
  'Objective completion': 'إنجاز الأهداف',
  'All milestones completed': 'اكتملت كل المراحل',
  'Continue your roadmap': 'تابع خارطة طريقك',
  'Shared skills': 'المهارات المشتركة',
  'Complementary profile skills': 'مهارات مكمّلة في الملف',
  'Profile no longer discoverable.': 'لم يعد الملف الشخصي قابلاً للاكتشاف.',
  'Unable to load profile.': 'تعذر تحميل الملف الشخصي.',
  'View Profile': 'عرض الملف الشخصي',
  'Explore projects': 'استكشف المشاريع',
  'Project published. Manage it from My Projects.':
      'تم نشر المشروع. أدره من مشاريعي.',
  'Some project sources are unavailable.': 'بعض مصادر المشاريع غير متاحة.',
  'No projects found.': 'لم يتم العثور على مشاريع.',
  'Developer profile not found.': 'ملف المطور غير موجود.',
  'Project sources are unavailable.': 'مصادر المشاريع غير متاحة.',
  'Explore loading failed.': 'فشل تحميل صفحة الاستكشاف.',
  'Unable to load projects. Please try again.':
      'تعذر تحميل المشاريع. حاول مرة أخرى.',
  'All sources': 'كل المصادر',
  'All levels': 'كل المستويات',
  'Search projects': 'ابحث في المشاريع',
  'Clear search': 'مسح البحث',
  'Project source': 'مصدر المشروع',
  'Difficulty level': 'مستوى الصعوبة',
  'Reset': 'إعادة ضبط',
  'Create project': 'إنشاء مشروع',
  'Projects are temporarily unavailable.': 'المشاريع غير متاحة مؤقتًا.',
  'Unable to load developers. Retry': 'تعذر تحميل المطورين. أعد المحاولة',
  'No developer matches yet. Add skills to your profile.':
      'لا توجد توافقات مطورين بعد. أضف مهارات إلى ملفك الشخصي.',
  'Compatibility reflects shared skills, not personality or team performance.':
      'التوافق يعكس المهارات المشتركة فقط، وليس الشخصية أو أداء الفريق.',
  'Collaboration requests': 'طلبات التعاون',
  'Manage incoming invites and track sent requests.':
      'أدر الدعوات الواردة وتابع الطلبات المرسلة.',
  'Refresh requests': 'تحديث الطلبات',
  'Incoming': 'الواردة',
  'Sent': 'المرسلة',
  'No incoming requests yet': 'لا توجد طلبات واردة بعد',
  'No sent requests yet': 'لا توجد طلبات مرسلة بعد',
  'When someone invites you to collaborate on a project, it will show up here.':
      'عندما يدعوك أحد للتعاون في مشروع سيظهر هنا.',
  'Requests you send to join projects will appear here.':
      'الطلبات التي ترسلها للانضمام للمشاريع ستظهر هنا.',
  'Accept request?': 'قبول الطلب؟',
  'Decline request?': 'رفض الطلب؟',
  'Accept': 'قبول',
  'Decline': 'رفض',
  'Open collaboration': 'افتح التعاون',
  'View details': 'عرض التفاصيل',
  'Collaboration': 'التعاون',
  'Session unavailable.': 'الجلسة غير متاحة.',
  'Unable to load collaboration.': 'تعذر تحميل التعاون.',
  'Collaboration unavailable.': 'التعاون غير متاح.',
  'Project owner': 'صاحب المشروع',
  'Contributor': 'مساهم',
  'Owner': 'المالك',
  'Shared project workspace': 'مساحة عمل المشروع المشتركة',
  'Follow the owner’s plan, assigned tasks, dependencies and team progress.':
      'تابع خطة المالك والمهام المسندة والاعتماديات وتقدّم الفريق.',
  'Open workspace': 'افتح مساحة العمل',
  'The workspace is available after acceptance.':
      'مساحة العمل متاحة بعد القبول.',
  'This developer has not enabled public profile discovery.':
      'هذا المطوّر لم يفعّل ظهور ملفه للعامة.',
  'Collaborator profile': 'ملف المتعاون',
  'View public repositories': 'عرض المستودعات العامة',
  'Collaboration request sent.': 'تم إرسال طلب التعاون.',
  'Collaboration request sent successfully.': 'تم إرسال طلب التعاون بنجاح.',
  'Unable to send collaboration request.': 'تعذر إرسال طلب التعاون.',
  'Unable to load collaboration requests.': 'تعذر تحميل طلبات التعاون.',
  'Request accepted.': 'تم قبول الطلب.',
  'Request declined.': 'تم رفض الطلب.',
  'Unable to update request status.': 'تعذر تحديث حالة الطلب.',
  'This is your project.': 'هذا مشروعك.',
  'This project is closed.': 'هذا المشروع مغلق.',
  'Request Sent': 'تم إرسال الطلب',
  'Send collaboration request': 'أرسل طلب تعاون',
  'Invalid request response.': 'استجابة طلب غير صالحة.',
  'Invalid request ID.': 'معرّف الطلب غير صالح.',
  'Invalid request status.': 'حالة الطلب غير صالحة.',
  'Unable to update request.': 'تعذر تحديث الطلب.',
  'Request saved but notification delivery failed.':
      'تم حفظ الطلب لكن فشل إرسال الإشعار.',
  'Read notification': 'إشعار مقروء',
  'Unread notification': 'إشعار غير مقروء',
  'Unable to update notifications. Please try again.':
      'تعذر تحديث الإشعارات. حاول مرة أخرى.',
  'Unable to load notifications.': 'تعذر تحميل الإشعارات.',
  'Try again': 'حاول مرة أخرى',
  'Your activity, in sync.': 'نشاطك، متزامن.',
  'Stay up to date with your collaborations.': 'ابقَ على اطلاع بتعاوناتك.',
  'All': 'الكل',
  'Mark all read': 'تحديد الكل كمقروء',
  'You’re all caught up': 'لقد اطّلعت على كل شيء',
  'Nothing here yet': 'لا يوجد شيء هنا بعد',
  'No unread notifications in your recent activity.':
      'لا توجد إشعارات غير مقروءة في نشاطك الأخير.',
  'New collaboration requests and responses will appear here.':
      'طلبات التعاون الجديدة وردودها ستظهر هنا.',
  'Project': 'المشروع',
  'New collaboration request': 'طلب تعاون جديد',
  'Request accepted': 'تم قبول الطلب',
  'Request declined': 'تم رفض الطلب',
  'Your profile': 'ملفك الشخصي',
  'Language preference': 'تفضيل اللغة',
  'Choose Theme': 'اختر المظهر',
  'System Default': 'افتراضي النظام',
  'System default': 'افتراضي النظام',
  'Light': 'فاتح',
  'Dark': 'داكن',
  'Push notifications enabled.': 'تم تفعيل الإشعارات.',
  'Preference saved. Check notification permissions or device setup.':
      'تم حفظ التفضيل. تحقق من أذونات الإشعارات أو إعدادات الجهاز.',
  'Push notifications disabled.': 'تم إيقاف الإشعارات.',
  'Unable to finish updating notifications. Please try again.':
      'تعذر إكمال تحديث الإشعارات. حاول مرة أخرى.',
  'profile photo': 'صورة الملف الشخصي',
  'GitHub username': 'اسم مستخدم GitHub',
  'Your profile is completely set up!': 'ملفك الشخصي مكتمل!',
  'Unable to save image. Try a smaller image.':
      'تعذر حفظ الصورة. جرّب صورة أصغر.',
  'Unable to select image.': 'تعذر اختيار الصورة.',
  'GitHub username is required.': 'اسم مستخدم GitHub مطلوب.',
  'Unable to save profile. Check your GitHub username and connection.':
      'تعذر حفظ الملف. تحقق من اسم مستخدم GitHub والاتصال.',
  'Profile updated successfully!': 'تم تحديث الملف الشخصي بنجاح!',
  'Not Connected': 'غير متصل',
  'Not connected': 'غير متصل',
  'Not connected yet': 'غير متصل بعد',
  'No user logged in': 'لا يوجد مستخدم مسجّل',
  'User data not found': 'بيانات المستخدم غير موجودة',
  'Profile stream failed': 'فشل تحميل الملف الشخصي',
  'Automatic GitHub sync failed': 'فشلت المزامنة التلقائية مع GitHub',
  'Public profile refresh failed; retry with Update public profile.':
      'فشل تحديث الملف العام؛ أعد المحاولة بزر تحديث الملف العام.',
  'Profile save failed': 'فشل حفظ الملف الشخصي',
  'Profile image upload failed': 'فشل رفع صورة الملف الشخصي',
  'Profile unavailable': 'الملف الشخصي غير متاح',
  'GitHub sync failed': 'فشلت المزامنة مع GitHub',
  'Skills': 'المهارات',
  'GitHub Username': 'اسم مستخدم GitHub',
  'e.g. torvalds': 'مثال: torvalds',
  'Saving a new username will fetch public GitHub data and merge your skills.':
      'حفظ اسم مستخدم جديد سيجلب بيانات GitHub العامة ويدمج مهاراتك.',
  'Saving...': 'جارٍ الحفظ...',
  'Save': 'حفظ',
  'Appearance': 'المظهر',
  'Experience Level': 'مستوى الخبرة',
  'Account linked successfully.': 'تم ربط الحساب بنجاح.',
  'Linked Accounts': 'الحسابات المرتبطة',
  'Manage your sign-in methods.': 'أدر طرق تسجيل الدخول.',
  'Linked': 'مرتبط',
  'Not linked': 'غير مرتبط',
  'Link': 'ربط',
  'My workspace': 'مساحة عملي',
  'My projects and saved projects': 'مشاريعي والمشاريع المحفوظة',
  'Create and manage your projects': 'أنشئ وأدر مشاريعك',
  'Saved Projects': 'المشاريع المحفوظة',
  'Preferences': 'التفضيلات',
  'Appearance, visibility and notifications': 'المظهر والظهور والإشعارات',
  'Push Notifications': 'الإشعارات الفورية',
  'Updating settings...': 'جارٍ تحديث الإعدادات...',
  'Collaboration requests and updates': 'طلبات التعاون والتحديثات',
  'Connected accounts': 'الحسابات المتصلة',
  'Google and GitHub integrations': 'ربط Google وGitHub',
  'Get AI Recommendations': 'احصل على توصيات الذكاء الاصطناعي',
  'Log Out': 'تسجيل الخروج',
  'Bio': 'نبذة',
  'No bio added yet.': 'لم تُضف نبذة بعد.',
  'Repositories': 'المستودعات',
  'Browse your GitHub repository library': 'تصفح مكتبة مستودعات GitHub',
  'All my repositories': 'كل مستودعاتي',
  'Public repositories and optional private access':
      'المستودعات العامة مع إمكانية الوصول للخاصة',
  'Profile details are separate from public GitHub data.':
      'بيانات الملف الشخصي منفصلة عن بيانات GitHub العامة.',
  'GitHub Connection': 'اتصال GitHub',
  'Add New Skill': 'إضافة مهارة جديدة',
  'e.g. React, Python...': 'مثال: React, Python...',
  'Add': 'إضافة',
  'Profile strength': 'قوة الملف الشخصي',
  'Discoverable Profile': 'ملف قابل للاكتشاف',
  'Visibility settings unavailable.': 'إعدادات الظهور غير متاحة.',
  'Allow verified developers to see your public profile and skills.':
      'اسمح للمطورين الموثّقين برؤية ملفك العام ومهاراتك.',
  'Profile photo sharing': 'مشاركة صورة الملف',
  'Update public profile to load your photo sharing preference.':
      'حدّث الملف العام لتحميل تفضيل مشاركة الصورة.',
  'Load photo preference': 'تحميل تفضيل الصورة',
  'Share uploaded profile photo': 'مشاركة صورة الملف المرفوعة',
  'Verified developers can view this photo. Turn off to remove it from your public profile.': 'يمكن للمطورين الموثّقين رؤية هذه الصورة. أوقف الخيار لإزالتها من ملفك العام.',
  'Update public profile': 'تحديث الملف العام',
  'Visibility denied. Verify your email and ask the administrator to check published Firestore rules.': 'تم رفض تغيير الظهور. تحقق من بريدك واطلب من المسؤول مراجعة قواعد Firestore.',
  'Unable to update profile visibility.': 'تعذر تحديث ظهور الملف الشخصي.',
  'Visibility update was not confirmed.': 'لم يتم تأكيد تحديث الظهور.',
  'Invalid developer ID.': 'معرّف المطوّر غير صالح.',
  'Mid-level': 'متوسط',
  'mid level': 'متوسط',
  'Senior': 'خبير',
  'Beginner': 'مبتدئ',
  'Intermediate': 'متوسط',
  'Advanced': 'متقدم',
  'Unknown': 'غير معروف',
  'UNKNOWN': 'غير معروف',
  'General': 'عام',
  'Could not authorize GitHub. Link your GitHub account in Profile, then try again.':
      'تعذر تفويض GitHub. اربط حساب GitHub من الملف الشخصي ثم حاول مرة أخرى.',
  'Unable to load repositories. Check your GitHub username or try again.':
      'تعذر تحميل المستودعات. تحقق من اسم مستخدم GitHub أو حاول مرة أخرى.',
  'Show private repositories?': 'عرض المستودعات الخاصة؟',
  'GitHub OAuth requires the broad repo permission, which also permits write access. DevSync only reads repository metadata, keeps the access token in memory, and does not publish private repositories or send them to AI. You can revoke access in GitHub settings.': 'يتطلب GitHub OAuth صلاحية repo الواسعة والتي تتيح الكتابة أيضًا. يقرأ DevSync بيانات المستودعات فقط، ويحتفظ بالرمز في الذاكرة فقط، ولا ينشر المستودعات الخاصة ولا يرسلها للذكاء الاصطناعي. يمكنك إلغاء الوصول من إعدادات GitHub.',
  'Authorize GitHub': 'تفويض GitHub',
  'Choose a repository': 'اختر مستودعًا',
  'Public repositories': 'المستودعات العامة',
  'My repositories': 'مستودعاتي',
  'Session ended.': 'انتهت الجلسة.',
  'Only public repositories can be imported into a shared DevSync project.':
      'يمكن استيراد المستودعات العامة فقط إلى مشروع DevSync مشترك.',
  'Public repositories from this developer’s GitHub profile.':
      'المستودعات العامة من ملف GitHub لهذا المطوّر.',
  'Your repository library. Private repositories are visible only to you in this session.':
      'مكتبة مستودعاتك. المستودعات الخاصة تظهر لك أنت فقط في هذه الجلسة.',
  'Include private repositories': 'تضمين المستودعات الخاصة',
  'Hide private repositories': 'إخفاء المستودعات الخاصة',
  'Search loaded repositories': 'ابحث في المستودعات المحمّلة',
  'No matching repositories.': 'لا توجد مستودعات مطابقة.',
  'Private': 'خاص',
  'Public': 'عام',
  'Unable to open GitHub.': 'تعذر فتح GitHub.',
  'Load more repositories': 'تحميل المزيد من المستودعات',
  'Link GitHub in Profile before authorizing repositories.':
      'اربط GitHub من الملف الشخصي قبل تفويض المستودعات.',
  'Account mismatch.': 'عدم تطابق الحساب.',
  'GitHub did not return repository authorization.':
      'لم يُرجع GitHub تفويض المستودعات.',
  'Add your GitHub username in Profile first.':
      'أضف اسم مستخدم GitHub في الملف الشخصي أولًا.',
  'Invalid repository response.': 'استجابة المستودع غير صالحة.',
  'Invalid GitHub username.': 'اسم مستخدم GitHub غير صالح.',
  'GitHub API rate limit reached. Please try again later.':
      'تم الوصول لحد طلبات GitHub. حاول لاحقًا.',
  'GitHub request timed out.': 'انتهت مهلة طلب GitHub.',
  'Unable to connect to GitHub.': 'تعذر الاتصال بـ GitHub.',
  'GitHub user not found.': 'مستخدم GitHub غير موجود.',
  'Failed to load GitHub repositories.': 'فشل تحميل مستودعات GitHub.',
  'Invalid GitHub response.': 'استجابة GitHub غير صالحة.',
  'Not specified': 'غير محدد',
  'Unable to validate GitHub username.': 'تعذر التحقق من اسم مستخدم GitHub.',
  'Project created successfully.': 'تم إنشاء المشروع بنجاح.',
  'Project updated successfully.': 'تم تحديث المشروع بنجاح.',
  'Project permanently deleted.': 'تم حذف المشروع نهائيًا.',
  'Project closed successfully.': 'تم إغلاق المشروع بنجاح.',
  'Project reopened successfully.': 'تمت إعادة فتح المشروع بنجاح.',
  'Project published successfully.': 'تم نشر المشروع بنجاح.',
  'Failed to load projects.': 'فشل تحميل المشاريع.',
  'Project operation failed.': 'فشلت عملية المشروع.',
  'Project operation completed.': 'اكتملت عملية المشروع.',
  'Invalid project information.': 'بيانات المشروع غير صالحة.',
  'You do not have permission to perform this action.':
      'ليس لديك صلاحية لتنفيذ هذا الإجراء.',
  'Please sign in again.': 'سجّل الدخول مرة أخرى.',
  'Connection unavailable. Please try again.':
      'الاتصال غير متاح. حاول مرة أخرى.',
  'Please try again.': 'حاول مرة أخرى.',
  'Project not found.': 'المشروع غير موجود.',
  'Service limit reached. Please try again later.':
      'تم الوصول لحد الخدمة. حاول لاحقًا.',
  'Something went wrong. Please try again.': 'حدث خطأ ما. حاول مرة أخرى.',
  'Skill is too long.': 'المهارة طويلة جدًا.',
  'Maximum 20 skills allowed.': 'الحد الأقصى 20 مهارة.',
  'This skill already exists.': 'هذه المهارة موجودة بالفعل.',
  'Unable to open your repositories. Try again.':
      'تعذر فتح مستودعاتك. حاول مرة أخرى.',
  'Add the entered skill before saving.': 'أضف المهارة المُدخلة قبل الحفظ.',
  'Add at least one required skill.': 'أضف مهارة مطلوبة واحدة على الأقل.',
  'Enter a valid GitHub repository URL.': 'أدخل رابط مستودع GitHub صحيحًا.',
  'Unable to save project.': 'تعذر حفظ المشروع.',
  'Edit project': 'تعديل المشروع',
  'Project title': 'عنوان المشروع',
  'e.g. OpenStudy Mobile App': 'مثال: تطبيق OpenStudy للموبايل',
  'Project description': 'وصف المشروع',
  'Describe what you are building and what kind of help you need...':
      'اوصف ما تبنيه ونوع المساعدة التي تحتاجها...',
  'Description': 'الوصف',
  'Difficulty': 'المستوى',
  'Contribution type': 'نوع المساهمة',
  'GitHub repository': 'مستودع GitHub',
  'Choose from my GitHub repositories': 'اختر من مستودعات GitHub الخاصة بي',
  'Project execution plan': 'خطة تنفيذ المشروع',
  'Manage the shared plan, task assignments and dependencies.':
      'أدر الخطة المشتركة وإسناد المهام والاعتماديات.',
  'Open shared workspace': 'افتح مساحة العمل المشتركة',
  'Design project plan': 'صمّم خطة المشروع',
  'Save Changes': 'حفظ التغييرات',
  'Publish Project': 'نشر المشروع',
  'Required skills': 'المهارات المطلوبة',
  'e.g. Flutter, Dart, Firebase': 'مثال: Flutter, Dart, Firebase',
  'Close project?': 'إغلاق المشروع؟',
  'Reopen project?': 'إعادة فتح المشروع؟',
  'This project will stop accepting new collaboration requests.':
      'سيتوقف هذا المشروع عن استقبال طلبات تعاون جديدة.',
  'This project will become available for collaboration again.':
      'سيصبح هذا المشروع متاحًا للتعاون مرة أخرى.',
  'Cancel': 'إلغاء',
  'Close': 'إغلاق',
  'Reopen': 'إعادة فتح',
  'Permanently delete project?': 'حذف المشروع نهائيًا؟',
  'Delete permanently': 'حذف نهائي',
  'My Projects': 'مشاريعي',
  'Refresh projects': 'تحديث المشاريع',
  'New Project': 'مشروع جديد',
  'Retry': 'إعادة المحاولة',
  'No projects yet': 'لا توجد مشاريع بعد',
  'Publish your first project and find developers to collaborate with.':
      'انشر أول مشروع لك واعثر على مطورين للتعاون معهم.',
  'Create Project': 'إنشاء مشروع',
  'Invalid repository URL.': 'رابط المستودع غير صالح.',
  'Unable to open repository.': 'تعذر فتح المستودع.',
  'Project details': 'تفاصيل المشروع',
  'This project has been deleted or is no longer available.':
      'تم حذف هذا المشروع أو لم يعد متاحًا.',
  'Explore Repository': 'استكشف المستودع',
  'Repository': 'المستودع',
  'What you can learn': 'ما يمكنك تعلمه',
  'Where you could contribute': 'أين يمكنك المساهمة',
  'Explore the repository as a learning resource based on available metadata.':
      'استكشف المستودع كمصدر تعلّم بناءً على البيانات المتاحة.',
  'A suggested starting point based on the available project information—not a guaranteed assignment.':
      'نقطة بداية مقترحة بناءً على معلومات المشروع المتاحة، وليست مهمة مضمونة.',
  'Explore real-world code': 'استكشف كودًا من الواقع',
  'Read the documentation and study the implementation to develop your skills.':
      'اقرأ التوثيق وادرس التنفيذ لتطوير مهاراتك.',
  'Skill alignment': 'توافق المهارات',
  'No skills listed.': 'لا توجد مهارات مدرجة.',
  'Matched': 'متطابقة',
  'Skill to develop': 'مهارة للتطوير',
  'Not assessed': 'لم يتم التقييم',
  'A practical next step': 'خطوة عملية تالية',
  'Read the README and explore the source code at your own pace.':
      'اقرأ ملف README واستكشف الكود المصدري على راحتك.',
  'Review the project requirements and repository before sending a request.':
      'راجع متطلبات المشروع والمستودع قبل إرسال الطلب.',
  "Match scores are estimates based on your profile and available project data. They don't measure your worth or guarantee acceptance.": 'درجات التوافق تقديرات مبنية على ملفك وبيانات المشروع المتاحة. هي لا تقيس قيمتك ولا تضمن القبول.',
  'PROJECT BLUEPRINT': 'مخطط المشروع',
  'Want to build something like this?': 'تريد بناء شيء مثل هذا؟',
  'Turn this public repository into a learning path based on your skills. Discover its stack, fill the gaps, and build your own version.': 'حوّل هذا المستودع العام إلى مسار تعلّم بناءً على مهاراتك. اكتشف التقنيات وسدّ الفجوات وابنِ نسختك الخاصة.',
  'Learn to build this': 'تعلّم بناء هذا',
  'Project workspace': 'مساحة عمل المشروع',
  'Edit': 'تعديل',
  'Delete project': 'حذف المشروع',
  'Skill coverage unavailable.': 'تغطية المهارات غير متاحة.',
  'Add skills to your profile to assess readiness.':
      'أضف مهارات إلى ملفك الشخصي لتقييم الجاهزية.',
  'No project skill requirements listed.': 'لا توجد متطلبات مهارات للمشروع.',
  'Project readiness': 'جاهزيتك للمشروع',
  'Based on your recorded skills, not verified proficiency.':
      'مبنية على مهاراتك المسجلة، وليست إتقانًا موثّقًا.',
  'Already listed in your profile': 'موجودة بالفعل في ملفك الشخصي',
  'Skills to develop': 'مهارات للتطوير',
  'Explore skill gaps': 'استكشف فجوات المهارات',
  'ACTIVELY LOOKING FOR CONTRIBUTORS': 'يبحث بنشاط عن مساهمين',
  'OPEN FOR COLLABORATION': 'مفتوح للتعاون',
  'No description provided.': 'لا يوجد وصف.',
  'Match breakdown': 'تفاصيل التوافق',
  'GitHub learning resource · Difficulty not assessed':
      'مصدر تعلّم من GitHub · المستوى غير مقيّم',
  'Skill alignment details are based on available project metadata.':
      'تفاصيل توافق المهارات مبنية على بيانات المشروع المتاحة.',
  'Missing': 'ناقصة',
  'PROJECT MATCH': 'توافق المشروع',
  'Match not calculated': 'لم يتم حساب التوافق',
  'Personalized match': 'توافق مخصص',
  'Explore recommendations for a personalized score.':
      'استكشف التوصيات للحصول على درجة توافق مخصصة.',
  'See full match breakdown': 'عرض تفاصيل التوافق كاملة',
  'Invalid GitHub projects response.': 'استجابة مشاريع GitHub غير صالحة.',
  'No valid GitHub projects received.': 'لم يتم استلام مشاريع GitHub صالحة.',
  'Feature': 'ميزة',
  'Bug Fix': 'إصلاح خطأ',
  'Documentation': 'توثيق',
  'Testing': 'اختبار',
  'Refactoring': 'إعادة هيكلة',
  'Invalid project ID.': 'معرّف المشروع غير صالح.',
  'Please complete all required fields.': 'أكمل كل الحقول المطلوبة.',
  'Project information is too long.': 'معلومات المشروع طويلة جدًا.',
  'Invalid difficulty level.': 'مستوى الصعوبة غير صالح.',
  'Invalid contribution type.': 'نوع المساهمة غير صالح.',
  'Unexpected project response.': 'استجابة مشروع غير متوقعة.',
  'Invalid project status.': 'حالة المشروع غير صالحة.',
  'Unauthorized operation.': 'عملية غير مصرّح بها.',
  'Open': 'مفتوح',
  'Closed': 'مغلق',
  'Active': 'نشط',
  'No saved projects yet.': 'لا توجد مشاريع محفوظة بعد.',
  'Unable to load saved projects.': 'تعذر تحميل المشاريع المحفوظة.',
  'Unable to update saved projects.': 'تعذر تحديث المشاريع المحفوظة.',
  'Invalid project.': 'مشروع غير صالح.',
  'Remove from saved': 'إزالة من المحفوظات',
  'Save project': 'حفظ المشروع',
  'Project removed.': 'تمت إزالة المشروع.',
  'Project saved.': 'تم حفظ المشروع.',
  'Recommended Projects': 'مشاريع مقترحة',
  'Failed to load recommendations.': 'فشل تحميل التوصيات.',
  'Unable to load recommendations. Please try again.':
      'تعذر تحميل التوصيات. حاول مرة أخرى.',
  'Project sources are temporarily unavailable.':
      'مصادر المشاريع غير متاحة مؤقتًا.',
  'Project skill requirements are unavailable.':
      'متطلبات مهارات المشروع غير متاحة.',
  'No direct skill overlap was found.':
      'لم يتم العثور على تطابق مباشر في المهارات.',
  'AI-powered recommendations': 'توصيات بالذكاء الاصطناعي',
  'Skill-based recommendations': 'توصيات مبنية على المهارات',
  'No recommendations available': 'لا توجد توصيات متاحة',
  'Invalid recommendation.': 'توصية غير صالحة.',
  'Unable to submit feedback.': 'تعذر إرسال الملاحظات.',
  'Feedback temporarily unavailable.': 'الملاحظات غير متاحة مؤقتًا.',
  'Was this recommendation helpful?': 'هل كانت هذه التوصية مفيدة؟',
  'Helpful': 'مفيدة',
  'Not helpful': 'غير مفيدة',
  'GITHUB PROJECT': 'مشروع GitHub',
  'DIFFICULTY NOT SPECIFIED': 'المستوى غير محدد',
  'Why it fits': 'لماذا يناسبك',
  'Explore project': 'استكشف المشروع',
  'Invalid recommendations response.': 'استجابة التوصيات غير صالحة.',
  'No valid recommendations received.': 'لم يتم استلام توصيات صالحة.',
  'Unknown recommendation source.': 'مصدر توصيات غير معروف.',
  'Delete roadmap?': 'حذف خارطة الطريق؟',
  'This permanently removes this skill graph and its progress. Your previous legacy roadmap is not affected.': 'سيؤدي هذا إلى حذف رسم المهارات وتقدّمك فيه نهائيًا. خارطة الطريق القديمة لن تتأثر.',
  'Delete': 'حذف',
  'Growth Studio': 'استوديو النمو',
  'Unable to load skill graph.': 'تعذر تحميل رسم المهارات.',
  'New path': 'مسار جديد',
  'Tap a milestone to see objectives': 'اضغط على مرحلة لعرض أهدافها',
  'Drag to explore · Tap a skill': 'اسحب للاستكشاف · اضغط على مهارة',
  'Delete roadmap': 'حذف خارطة الطريق',
  'Skill graph': 'رسم المهارات',
  'Milestones': 'المراحل',
  'View previous roadmap': 'عرض خارطة الطريق السابقة',
  'Build your next skill.': 'ابنِ مهارتك التالية.',
  'A personalized learning journey with connected milestones, practical tasks and learning resources.':
      'رحلة تعلّم مخصصة بمراحل مترابطة ومهام عملية ومصادر تعلّم.',
  'Choose your learning path': 'اختر مسار التعلّم',
  'Technology paths · Concept mastery · Project blueprints':
      'مسارات التقنيات · إتقان المفاهيم · مخططات المشاريع',
  'Unable to load skill.': 'تعذر تحميل المهارة.',
  'Skill graph changed. Reopen this skill.':
      'تغيّر رسم المهارات. أعد فتح هذه المهارة.',
  'Mobile Development': 'تطوير تطبيقات الموبايل',
  'Backend Development': 'تطوير الواجهة الخلفية',
  'Frontend Development': 'تطوير الواجهة الأمامية',
  'AI & Data Science': 'الذكاء الاصطناعي وعلوم البيانات',
  'Explore my potential': 'اكتشف إمكانياتي',
  'Back to Home': 'العودة للرئيسية',
  'Choose another goal?': 'اختيار هدف آخر؟',
  'Generating a new roadmap will replace your saved plan and progress.':
      'إنشاء خارطة جديدة سيستبدل خطتك المحفوظة وتقدّمك.',
  'Continue': 'متابعة',
  'Choose another goal': 'اختر هدفًا آخر',
  'Build your next version.': 'ابنِ نسختك التالية.',
  'A personal learning path powered by your skills and goals.':
      'مسار تعلّم شخصي مبني على مهاراتك وأهدافك.',
  'Choose your direction': 'اختر اتجاهك',
  'Add skills to your profile first.': 'أضف مهارات إلى ملفك الشخصي أولًا.',
  'Creating your roadmap...': 'جارٍ إنشاء خارطة طريقك...',
  'Generate my roadmap': 'أنشئ خارطة طريقي',
  'Could not load your saved roadmap.': 'تعذر تحميل خارطة طريقك المحفوظة.',
  'Could not create or save your roadmap. Try again.':
      'تعذر إنشاء خارطة الطريق أو حفظها. حاول مرة أخرى.',
  'Other / custom topic': 'موضوع آخر / مخصص',
  'Replace your active roadmap?': 'استبدال خارطة الطريق الحالية؟',
  'Saving this path replaces your current skill graph and resets its progress.':
      'حفظ هذا المسار سيستبدل رسم المهارات الحالي ويعيد ضبط تقدّمك.',
  'Keep current': 'الإبقاء على الحالية',
  'Replace': 'استبدال',
  'Enter a public GitHub repository URL or owner/repository.':
      'أدخل رابط مستودع GitHub عام أو owner/repository.',
  'Shape your path': 'صمّم مسارك',
  'Review your roadmap': 'راجع خارطة طريقك',
  'Working on your roadmap…': 'جارٍ العمل على خارطة طريقك…',
  'GROWTH STUDIO / NEW PATH': 'استوديو النمو / مسار جديد',
  'What do you want to learn?': 'ماذا تريد أن تتعلم؟',
  'Choose a direction. Your roadmap will use your recorded skills and experience.':
      'اختر اتجاهًا. ستعتمد خارطة طريقك على مهاراتك وخبرتك المسجلة.',
  'Technology path': 'مسار تقنية',
  'A language, framework or technology stack.':
      'لغة برمجة أو إطار عمل أو مجموعة تقنيات.',
  'Concept mastery': 'إتقان مفهوم',
  'Go deeper into a software engineering concept.':
      'تعمّق في مفهوم من هندسة البرمجيات.',
  'Project blueprint': 'مخطط مشروع',
  'Learn to build a project inspired by GitHub.':
      'تعلّم بناء مشروع مستوحى من GitHub.',
  'Public GitHub repository': 'مستودع GitHub عام',
  'Open project blueprint': 'افتح مخطط المشروع',
  '01 / FIELD': '01 / المجال',
  'Development field': 'مجال التطوير',
  '01 / CONCEPT': '01 / المفهوم',
  '02 / TECHNOLOGY': '02 / التقنية',
  'Concept name': 'اسم المفهوم',
  'Technology name': 'اسم التقنية',
  'e.g. Dependency Injection': 'مثال: Dependency Injection',
  'e.g. Svelte': 'مثال: Svelte',
  'Language (optional)': 'اللغة (اختياري)',
  'Keep the suggested language or choose your own.':
      'أبقِ اللغة المقترحة أو اختر لغتك.',
  '02 / OBJECTIVE': '02 / الهدف',
  '03 / OBJECTIVE': '03 / الهدف',
  'Your current roadmap stays unchanged until you save a new one.':
      'تبقى خارطة طريقك الحالية كما هي حتى تحفظ خارطة جديدة.',
  'Save as active roadmap': 'حفظ كخارطة طريق نشطة',
  'Replace active roadmap': 'استبدال خارطة الطريق النشطة',
  'Change learning choices': 'تغيير خيارات التعلّم',
  'Cancel without saving': 'إلغاء بدون حفظ',
  'Learn from fundamentals': 'التعلّم من الأساسيات',
  'Build real applications': 'بناء تطبيقات حقيقية',
  'Improve my existing skills': 'تحسين مهاراتي الحالية',
  'Prepare for a developer role': 'التحضير لوظيفة مطوّر',
  'Invalid learning topic.': 'موضوع تعلّم غير صالح.',
  'Invalid learning preferences.': 'تفضيلات تعلّم غير صالحة.',
  'Concept paths do not require a language.':
      'مسارات المفاهيم لا تتطلب لغة برمجة.',
  'No saved roadmap': 'لا توجد خارطة طريق محفوظة',
  'Could not restore progress.': 'تعذر استعادة التقدّم.',
  'Could not save progress. Try again.': 'تعذر حفظ التقدّم. حاول مرة أخرى.',
  'My roadmap': 'خارطة طريقي',
  'YOUR LEARNING JOURNEY': 'رحلة تعلّمك',
  'Saving progress...': 'جارٍ حفظ التقدّم...',
  'Progress saved to your account.': 'تم حفظ التقدّم في حسابك.',
  'Session changed.': 'تغيرت الجلسة.',
  'Session changed': 'تغيرت الجلسة',
  'This saves the project blueprint as your active roadmap. Progress on the current skill graph will be reset.': 'سيتم حفظ مخطط المشروع كخارطة طريقك النشطة، وسيُعاد ضبط تقدّمك في رسم المهارات الحالي.',
  'Project Blueprint': 'مخطط المشروع',
  'LEARN BY BUILDING': 'تعلّم بالبناء',
  'Generate a personal learning path to build an original project inspired by this public repository. We use available repository evidence and your recorded skills, not a copy of its code.': 'أنشئ مسار تعلّم شخصيًا لبناء مشروع أصلي مستوحى من هذا المستودع العام. نستخدم الأدلة المتاحة من المستودع ومهاراتك المسجلة، وليس نسخًا لكوده.',
  'Analyzing repository and generating milestones…':
      'جارٍ تحليل المستودع وإنشاء المراحل…',
  'Working on your blueprint…': 'جارٍ العمل على مخططك…',
  'Generate blueprint': 'إنشاء المخطط',
  'Your existing roadmap stays unchanged until you choose to save a new one.':
      'تبقى خارطة طريقك الحالية كما هي حتى تختار حفظ خارطة جديدة.',
  'Repository evidence': 'أدلة المستودع',
  'Partial analysis; generated learning requirements can include inferences.':
      'تحليل جزئي؛ قد تتضمن متطلبات التعلّم المُنشأة استنتاجات.',
  'Generate another version': 'إنشاء نسخة أخرى',
  'COMPLETED': 'مكتملة',
  'WHY IT MATTERS': 'لماذا هذا مهم',
  'PRACTICAL CHALLENGE': 'تحدٍّ عملي',
  'Mark incomplete': 'تحديد كغير مكتملة',
  'Mark completed': 'تحديد كمكتملة',
  'Continue my journey': 'تابع رحلتي',
  'Invalid project response': 'استجابة مشروع غير صالحة',
  'Could not open repository.': 'تعذر فتح المستودع.',
  'Learn by building': 'تعلّم بالبناء',
  'Explore public repositories related to this skill. Review their README and contribution guidelines.': 'استكشف مستودعات عامة مرتبطة بهذه المهارة. راجع ملف README وإرشادات المساهمة.',
  'Find practice projects': 'ابحث عن مشاريع للتدرّب',
  'Could not load projects. Retry': 'تعذر تحميل المشاريع. أعد المحاولة',
  'No matching public repositories found. Try GitHub search below.':
      'لم يتم العثور على مستودعات عامة مطابقة. جرّب البحث في GitHub بالأسفل.',
  'Could not open resource.': 'تعذر فتح المصدر.',
  'Complete prerequisites first:': 'أكمل المتطلبات السابقة أولًا:',
  'Learning objectives': 'أهداف التعلّم',
  'Hands-on challenge': 'تحدٍّ عملي',
  'Learning resources': 'مصادر التعلّم',
  'Documentation or search': 'التوثيق أو البحث',
  'Search more on GitHub': 'ابحث أكثر في GitHub',
  'Completed': 'مكتملة',
  'Available': 'متاحة',
  'Locked': 'مقفلة',
  'Zoom out': 'تصغير',
  'Fit view': 'ملاءمة العرض',
  'Zoom in': 'تكبير',
  'Focus next milestone': 'التركيز على المرحلة التالية',
  'Programming fundamentals': 'أساسيات البرمجة',
  'State Management': 'إدارة الحالة',
  'Clean Architecture': 'العمارة النظيفة (Clean Architecture)',
  'SOLID & Design Patterns': 'مبادئ SOLID وأنماط التصميم',
  'Data Structures & Algorithms': 'هياكل البيانات والخوارزميات',
  'REST API Design': 'تصميم REST API',
  'Database Design': 'تصميم قواعد البيانات',
  'Authentication & Security': 'المصادقة والأمان',
  'Git & GitHub': 'Git وGitHub',
  'Performance Optimization': 'تحسين الأداء',
  'System Design': 'تصميم الأنظمة',
  'Concurrency & Async Programming': 'التزامن والبرمجة غير المتزامنة',
  'Machine Learning': 'تعلّم الآلة',
  'Deep Learning': 'التعلّم العميق',
  'Data Analysis': 'تحليل البيانات',
  'Generative AI': 'الذكاء الاصطناعي التوليدي',
  'Computer Vision': 'الرؤية الحاسوبية',
  'The server returned an older roadmap format. Update the backend and retry.':
      'أرجع الخادم صيغة خارطة قديمة. حدّث الخادم وأعد المحاولة.',
  'Learning choices were not returned. Update the backend and retry.':
      'لم يتم إرجاع خيارات التعلّم. حدّث الخادم وأعد المحاولة.',
  'Missing repository analysis. Update the backend and retry.':
      'تحليل المستودع مفقود. حدّث الخادم وأعد المحاولة.',
  'Roadmap changed. Reopen Growth Studio.':
      'تغيرت خارطة الطريق. أعد فتح استوديو النمو.',
  'Unable to open project workspace.': 'تعذر فتح مساحة عمل المشروع.',
  'Unable to save. Refresh before retrying.':
      'تعذر الحفظ. حدّث الصفحة قبل إعادة المحاولة.',
  'Unassigned': 'غير مسند',
  'Acceptance criteria': 'معايير القبول',
  'Start task': 'ابدأ المهمة',
  'Submit for review': 'إرسال للمراجعة',
  'Approve': 'اعتماد',
  'Request changes': 'طلب تعديلات',
  'Learn to complete this task': 'تعلّم كيف تُنجز هذه المهمة',
  'Submit task': 'إرسال المهمة',
  'Optional public GitHub PR or commit URL':
      'رابط PR أو commit عام على GitHub (اختياري)',
  'What needs to change?': 'ما الذي يحتاج للتغيير؟',
  'All listed skills are already in your profile.':
      'كل المهارات المدرجة موجودة بالفعل في ملفك الشخصي.',
  'Unable to load skill gaps.': 'تعذر تحميل فجوات المهارات.',
  'This member has not enabled public profile discovery. Their private data remains hidden.':
      'هذا العضو لم يفعّل ظهور ملفه للعامة. بياناته الخاصة تظل مخفية.',
  'Public GitHub repositories': 'مستودعات GitHub العامة',
  'Public profile unavailable.': 'الملف العام غير متاح.',
  'Refresh workspace': 'تحديث مساحة العمل',
  'Workspace unavailable. Verify access and published Firestore rules.':
      'مساحة العمل غير متاحة. تحقق من الصلاحيات وقواعد Firestore.',
  'Workspace not found.': 'مساحة العمل غير موجودة.',
  'SHARED PROJECT': 'مشروع مشترك',
  'Project progress': 'تقدّم المشروع',
  'Edit plan & assignments': 'تعديل الخطة والإسنادات',
  'Roadmap': 'خارطة الطريق',
  'Tasks': 'المهام',
  'Team': 'الفريق',
  'Activity': 'النشاط',
  'No plan yet. The project owner can add tasks.':
      'لا توجد خطة بعد. يمكن لصاحب المشروع إضافة المهام.',
  'Blocked': 'متوقفة',
  'Project plan': 'خطة المشروع',
  'Replace draft tasks?': 'استبدال المهام المسودة؟',
  'Your draft will only change if a valid suggestion is returned.':
      'لن تتغير مسودتك إلا إذا وصل اقتراح صالح.',
  'Suggest': 'اقتراح',
  'Unable to generate a plan.': 'تعذر إنشاء الخطة.',
  'Plan the work': 'خطّط للعمل',
  'Create tasks in prerequisite order. Set a role now and assign an accepted collaborator when available.': 'أنشئ المهام بترتيب المتطلبات. حدّد دورًا الآن وأسنِد المهمة لمتعاون مقبول عند توفره.',
  'Suggest tasks with AI': 'اقترح مهامًا بالذكاء الاصطناعي',
  'No tasks yet. Add the first milestone.': 'لا توجد مهام بعد. أضف أول مرحلة.',
  'Edit task': 'تعديل المهمة',
  'Remove task': 'حذف المهمة',
  'Add task': 'إضافة مهمة',
  'Use this plan': 'استخدم هذه الخطة',
  'Enter required skills first.': 'أدخل المهارات المطلوبة أولًا.',
  'No available public skills for comparison.':
      'لا توجد مهارات عامة متاحة للمقارنة.',
  'Required': 'مطلوب',
  'Task details': 'تفاصيل المهمة',
  'Task title': 'عنوان المهمة',
  'Required role': 'الدور المطلوب',
  'Required skills (comma separated)': 'المهارات المطلوبة (مفصولة بفواصل)',
  'Assignee': 'المُسنَد إليه',
  'Unassigned / role needed': 'غير مسند / مطلوب دور',
  'Compare team skills': 'قارن مهارات الفريق',
  'Based on public self-reported skills only. Owner chooses the assignee.': 'مبنية على المهارات العامة المُبلَغ عنها ذاتيًا فقط. المالك هو من يختار المُسنَد إليه.',
  'Prerequisites': 'المتطلبات السابقة',
  'No earlier tasks.': 'لا توجد مهام سابقة.',
  'Use up to 12 skills, 50 characters each.':
      'استخدم حتى 12 مهارة، بحد أقصى 50 حرفًا لكل منها.',
  'Save task': 'حفظ المهمة',
  'Unable to load tasks.': 'تعذر تحميل المهام.',
  'Refresh tasks': 'تحديث المهام',
  'Your work, in one place.': 'عملك، في مكان واحد.',
  'Showing tasks from the first 100 workspaces.':
      'عرض المهام من أول 100 مساحة عمل.',
  'Include completed': 'تضمين المكتملة',
  'No assigned tasks here yet.': 'لا توجد مهام مسندة هنا بعد.',
  'Team chat': 'دردشة الفريق',
  'Open team chat': 'فتح دردشة الفريق',
  'Say hello to your team': 'ابدأ المحادثة مع فريقك',
  'Share updates, ask questions and coordinate on tasks.':
      'شارك التحديثات واطرح الأسئلة ونسّق المهام.',
  'Write a message': 'اكتب رسالة',
  'Send message': 'إرسال الرسالة',
  'Message failed to send': 'تعذر إرسال الرسالة',
  'Chat unavailable': 'الدردشة غير متاحة',
  'Only members of this project can open its chat.':
      'أعضاء هذا المشروع فقط يمكنهم فتح دردشته.',
  'Today': 'اليوم',
  'You': 'أنت',
  'Member': 'عضو',
  'members': 'أعضاء',
  'Delivered': 'تم الإرسال',
  'Seen by everyone': 'شاهدها الجميع',
  'Authentication required.': 'المصادقة مطلوبة.',
  'Unable to authenticate.': 'تعذرت المصادقة.',
  'Server response timed out. Refresh before retrying.':
      'انتهت مهلة استجابة الخادم. حدّث قبل إعادة المحاولة.',
  'Unable to connect to the server.': 'تعذر الاتصال بالخادم.',
  'Invalid server response.': 'استجابة الخادم غير صالحة.',
  'Too many requests. Please try again shortly.': 'طلبات كثيرة. حاول بعد قليل.',
  'Request failed.': 'فشل الطلب.',
  'Unexpected response format.': 'صيغة استجابة غير متوقعة.',
  'Unable to refresh notification token.': 'تعذر تحديث رمز الإشعارات.',
  'Page not found.': 'الصفحة غير موجودة.',
  'This page needs more information. Open it from the app.':
      'هذه الصفحة تحتاج معلومات إضافية. افتحها من داخل التطبيق.',
  'Sign in with a verified account first.': 'سجّل الدخول بحساب موثّق أولًا.',
  'Your session changed. Return to the main screen.':
      'تغيرت جلستك. ارجع إلى الشاشة الرئيسية.',
  'Back to main screen': 'العودة للشاشة الرئيسية',
  'You are already a member of this project’s channel.':
      'أنت بالفعل عضو في قناة هذا المشروع.',
  'You have already sent a collaboration request for this project. It is awaiting the owner’s response.':
      'لقد أرسلت بالفعل طلب تعاون لهذا المشروع، وهو في انتظار رد مالك المشروع.',
  'Active projects': 'المشاريع النشطة',
  'You are not part of any project yet.': 'أنت لست عضوًا في أي مشروع حتى الآن.',
  'New chat message': 'رسالة جديدة في الشات',
};

extension AppStrings on String {
  String tr(BuildContext context) =>
      trText(this, Localizations.localeOf(context).languageCode);

  String trArgs(BuildContext context, Map<String, String> args) {
    var text = tr(context);
    args.forEach((key, value) {
      text = text.replaceAll('{$key}', value);
    });
    return text;
  }
}

extension AppStringsContext on BuildContext {
  String tr(String key) => key.tr(this);
}
