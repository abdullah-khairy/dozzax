import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Callers can lookup localized strings using an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the i18n-friendly approach is to call
/// `AppLocalizations.of(context)` to get the localized strings.

class AppLocalizations {
  AppLocalizations(this.locale, {this.translations = const {}});

  final Locale locale;
  final Map<String, Map<String, String>> translations;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ?? AppLocalizations(const Locale('ar'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // Navigation and Headers
  String get home => _getString('home', 'الرئيسية');
  String get profile => _getString('profile', 'الملف الشخصي');
  String get requests => _getString('requests', 'إدارة الطلبات');
  String get services => _getString('services', 'خدماتنا التقنية');
  String get portfolio => _getString('portfolio', 'سابقة الأعمال');
  String get contactUs => _getString('contactUs', 'تواصل معنا');
  String get dozzax => _getString('dozzax', 'DOZZA X');
  String get lightMode => _getString('lightMode', 'الوضع المضيء');
  String get darkMode => _getString('darkMode', 'الوضع الليلي');

  // Home Page
  String get topTierAgency => _getString('topTierAgency', 'وكالة رائدة في تطوير تطبيقات Flutter');
  String get buildOnceRunEverywhere => _getString('buildOnceRunEverywhere', 'كود واحد، منصات متعددة\nبأعلى معايير الجودة');
  String get highPerformanceDesc => _getString('highPerformanceDesc', 'نحن نصمم تطبيقات عالية الأداء وقابلة للتوسع لأنظمة iOS و Android والويب وسطح المكتب.\nهندسة برمجية متطورة، صُممت لنمو أعمالك.');
  String get launchProject => _getString('launchProject', 'ابدأ مشروعك الرقمي');
  String get exploreWork => _getString('exploreWork', 'استكشف مشاريعنا');
  String get crossPlatformMastery => _getString('crossPlatformMastery', 'إتقان الأنظمة المتعددة');
  String get macos => _getString('macos', 'macOS');
  String get windows => _getString('windows', 'Windows');
  String get ios => _getString('ios', 'iOS');
  String get android => _getString('android', 'Android');
  String get web => _getString('web', 'الويب');
  String get lightningFast => _getString('lightningFast', 'سرعة فائقة');
  String get optimizedPerformance => _getString('optimizedPerformance', 'أداء معالج بدقة لضمان تجربة مستخدم انسيابية واستجابة فورية.');
  String get enterpriseGrade => _getString('enterpriseGrade', 'معايير المؤسسات');
  String get secureScalable => _getString('secureScalable', 'معمارية برمجية آمنة كلياً وقابلة للتوسع، صُممت لتصمد أمام التحديات التقنية.');
  String get multiPlatform => _getString('multiPlatform', 'توافق شامل');
  String get oneCodebase => _getString('oneCodebase', 'تطوير قاعدة برمجية موحدة تخدم الهواتف الذكية، الويب، وأنظمة سطح المكتب.');
  String get successfulProjects => _getString('successfulProjects', '100+');
  String get successfulProjectsLabel => _getString('successfulProjectsLabel', 'مشروعاً ناجحاً');
  String get globalPartners => _getString('globalPartners', '50+');
  String get globalPartnersLabel => _getString('globalPartnersLabel', 'شريكاً استراتيجياً');
  String get yearsOfInnovation => _getString('yearsOfInnovation', '6+');
  String get yearsOfInnovationLabel => _getString('yearsOfInnovationLabel', 'سنوات من الابتكار التقني');

  // Footer
  String get dozzaxCompany => _getString('dozzaxCompany', 'DOZZA X');
  String get elevatingBusinesses => _getString('elevatingBusinesses', 'نعمل على تمكين الشركات من خلال حلول تقنية مبتكرة للهواتف والويب. من قلب الجيزة، مصر، نخدم شركاءنا حول العالم.');
  String get solutions => _getString('solutions', 'حلولنا الذكية');
  String get amoSystem => _getString('amoSystem', 'نظام AMO المطور');
  String get raieLms => _getString('raieLms', 'منصة Raie للتعليم');
  String get customApps => _getString('customApps', 'حلول برمجية مخصصة');
  String get uiuxDesign => _getString('uiuxDesign', 'تصميم واجهات وتجربة المستخدم (UI/UX)');
  String get contact => _getString('contact', 'اتصل بنا');
  String get gizaEgypt => _getString('gizaEgypt', 'الجيزة، جمهورية مصر العربية');
  String get supportEmail => _getString('supportEmail', 'support@dozzax.com');
  String get liveChat => _getString('liveChat', 'المحادثة واتساب المباشرة');
  String get copyright => _getString('copyright', '© 2026 Dozza X. جميع الحقوق محفوظة لشركة دوزا إكس.');

  // Contact & Estimation Page
  String get projectEstimator => _getString('projectEstimator', 'حاسبة تكلفة المشروع');
  String get tailorMade => _getString('tailorMade', 'حلول صُممت خصيصاً لأهدافك');
  String get selectFeatures => _getString('selectFeatures', '1. حدد الخصائص التقنية');
  String get uiuxComplexity => _getString('uiuxComplexity', '2. مستوى تعقيد التصميم');
  String get approxPrice => _getString('approxPrice', 'التكلفة التقديرية');
  String get deliveryTime => _getString('deliveryTime', 'مدة التنفيذ المتوقعة');
  String get finalizeRequest => _getString('finalizeRequest', '3. مراجعة وتأكيد الطلب');
  String get fullName => _getString('fullName', 'الاسم بالكامل');
  String get whatsappPhone => _getString('whatsappPhone', 'رقم الهاتف (واتساب)');
  String get projectDetails => _getString('projectDetails', 'شرح موجز للمشروع');
  String get submitRequest => _getString('submitRequest', 'إرسال الطلب لخبراء Dozza X');
  String get requestSentSuccess => _getString('requestSentSuccess', 'تم إرسال طلبك بنجاح، سيتواصل معك فريقنا قريباً.');
  String get requestSentFailed => _getString('requestSentFailed', 'عذراً، حدث خطأ أثناء الإرسال. يرجى المحاولة ثانية.');

  // My Requests Page
  String get trackRequests => _getString('trackRequests', 'تتبع طلباتك السابقة');
  String get noRequestsMessage => _getString('noRequestsMessage', 'ستظهر هنا تفاصيل وحالة المشاريع التي قمت بتقديمها لشركة Dozza X.');
  String get requestDetails => _getString('requestDetails', 'تفاصيل الطلب:');
  String get deleteRequest => _getString('deleteRequest', 'إلغاء الطلب');
  String get downloadPDF => _getString('downloadPDF', 'تحميل عرض السعر الرسمي (PDF)');

  // Portfolio Page
  String get showcasingExcellence => _getString('showcasingExcellence', 'معرض التميز التقني');
  String get builtWithFlutter => _getString('builtWithFlutter', 'بُني باستخدام تقنيات Flutter.. صُمم ليتوسع مع أعمالك.');
  String get portfolioDescription => _getString('portfolioDescription', 'استكشف مجموعتنا الواسعة من التطبيقات والأنظمة الذكية التي تم تطويرها لعملائنا في منطقة الشرق الأوسط وشمال أفريقيا.');
  String get uncategorized => _getString('uncategorized', 'عام');
  String get details => _getString('details', 'استعراض التفاصيل');
  String get coreEngine => _getString('coreEngine', 'المحركات التقنية المستخدمة');
  String get flutter => _getString('flutter', 'Flutter');
  String get firebase => _getString('firebase', 'Firebase');
  String get supabase => _getString('supabase', 'Supabase');
  String get restApi => _getString('restApi', 'RESTful API');
  String get sqlNoSql => _getString('sqlNoSql', 'Databases (SQL/NoSQL)');

  // Admin Pages
  String get manageRequests => _getString('manageRequests', 'بوابة إدارة الطلبات');
  String get noNewRequests => _getString('noNewRequests', 'قائمة الطلبات فارغة حالياً');
  String get contactNumber => _getString('contactNumber', 'بيانات التواصل:');
  String get projectDetailsLabel => _getString('projectDetailsLabel', 'وصف المشروع:');
  String get requiredFeatures => _getString('requiredFeatures', 'المواصفات التقنية المطلوبة:');
  String get whatsappContact => _getString('whatsappContact', 'التواصل عبر واتساب');
  String get generatePDF => _getString('generatePDF', 'إصدار عرض سعر PDF');
  String get addNewSystem => _getString('addNewSystem', 'إضافة نظام برمجيم جديد');
  String get editSystem => _getString('editSystem', 'تعديل بيانات النظام');
  String get basicInfo => _getString('basicInfo', '1. المعلومات الأساسية');
  String get systemTitle => _getString('systemTitle', 'اسم النظام (مثال: AMO POS)');
  String get briefDescription => _getString('briefDescription', 'نبذة تعريفية');
  String get coverImageUrl => _getString('coverImageUrl', 'رابط الصورة التعريفية');
  String get platformLinks => _getString('platformLinks', '2. روابط التوافق مع المنصات');
  String get macsOsLink => _getString('macsOsLink', 'نسخة macOS');
  String get windowsLink => _getString('windowsLink', 'نسخة Windows');
  String get iosLink => _getString('iosLink', 'تطبيق iOS');
  String get androidLink => _getString('androidLink', 'تطبيق Android');
  String get webDashboardLink => _getString('webDashboardLink', 'لوحة تحكم الويب');
  String get technicalFeatures => _getString('technicalFeatures', '3. الميزات والمواصفات');
  String get addFeature => _getString('addFeature', 'إضافة ميزة جديدة');
  String get pricingPlans => _getString('pricingPlans', '4. الخطط السعرية');
  String get addPricingPlan => _getString('addPricingPlan', 'إضافة خطة اشتراك');
  String get cancel => _getString('cancel', 'تراجع');
  String get saveSystem => _getString('saveSystem', 'اعتماد وحفظ النظام');
  String get featureName => _getString('featureName', 'اسم الخدمة/الميزة');
  String get loadingError => _getString('loadingError', 'عذراً، تعذر التحميل:');
  String get successSaved => _getString('successSaved', 'تم تحديث البيانات وحفظها بنجاح');
  String get addTechnicalFeature => _getString('addTechnicalFeature', 'إدراج ميزة تقنية');
  String get editFeature => _getString('editFeature', 'تعديل بيانات الخدمة');
  String get price => _getString('price', 'التكلفة (\$)');
  String get days => _getString('days', 'مدة العمل (أيام)');
  String get implementationRoadmap => _getString('implementationRoadmap', 'خطة التنفيذ المرحلية لهذه الخدمة:');
  String get phaseTitle => _getString('phaseTitle', 'اسم المرحلة');
  String get phaseTechnicalDescription => _getString('phaseTechnicalDescription', 'الوصف الفني للمرحلة');

  // AMO Product Page
  String get enterprisePosTitle => _getString('enterprisePosTitle', 'حلول نقاط البيع المتكاملة للمؤسسات');
  String get getStartedNow => _getString('getStartedNow', 'ابدأ رحلة النجاح الآن');
  String get availableOnAllPlatforms => _getString('availableOnAllPlatforms', 'دعم كامل لجميع المنصات والأنظمة');
  String get webDashboard => _getString('webDashboard', 'بوابة الإدارة السحابية');
  String get coreEngineFeatures => _getString('coreEngineFeatures', 'مميزات المعيار العالمي للمؤسسات');
  String get chooseYourPlan => _getString('chooseYourPlan', 'اختر الباقة المناسبة لأعمالك');
  String get pricePerMonth => _getString('pricePerMonth', ' / شهرياً');
  String get experiencePower => _getString('experiencePower', 'اختبر القوة التكنولوجية مع Dozza X');
  String get scheduleDemo => _getString('scheduleDemo', 'احجز جلسة عرض توضيحي (Live Demo)');

  // Authentication Strings
  String get email => _getString('email', 'البريد الإلكتروني');
  String get password => _getString('password', 'كلمة المرور');
  String get confirmPassword => _getString('confirmPassword', 'تأكيد كلمة المرور');
  String get login => _getString('login', 'تسجيل الدخول');
  String get signUp => _getString('signUp', 'إنشاء حساب');
  String get pleaseEnterEmail => _getString('pleaseEnterEmail', 'يرجى إدخال البريد الإلكتروني');
  String get invalidEmail => _getString('invalidEmail', 'البريد الإلكتروني غير صحيح');
  String get pleaseEnterPassword => _getString('pleaseEnterPassword', 'يرجى إدخال كلمة المرور');
  String get passwordMinLength => _getString('passwordMinLength', 'كلمة المرور يجب أن تكون 6 أحرف على الأقل');
  String get pleaseConfirmPassword => _getString('pleaseConfirmPassword', 'يرجى تأكيد كلمة المرور');
  String get passwordsNotMatch => _getString('passwordsNotMatch', 'كلمات المرور غير متطابقة');
  String get haveAccount => _getString('haveAccount', 'لديك حساب بالفعل؟');
  String get createAccount => _getString('createAccount', 'إنشاء حساب');
  String get fromDozzaX => _getString('fromDozzaX', 'من دوزا إكس');
  String get noInternetConnection => _getString('noInternetConnection', 'لا يوجد اتصال بالإنترنت');
  String get checkInternetConnection => _getString('checkInternetConnection', 'يرجى التحقق من اتصال الإنترنت');
  String get chatSignInRequired => _getString('chatSignInRequired', 'سجّل الدخول لبدء محادثة خاصة مع فريقنا.');
  String get chatLoadError => _getString('chatLoadError', 'تعذر تحميل المحادثة');
  String get chatSendError => _getString('chatSendError', 'تعذر إرسال الرسالة');
  String get chatNoConversations => _getString('chatNoConversations', 'لا توجد محادثات حتى الآن.');
  String get chatSelectConversation => _getString('chatSelectConversation', 'اختر محادثة لعرض الرسائل.');
  String get chatStartConversation => _getString('chatStartConversation', 'ابدأ المحادثة بإرسال رسالتك.');
  String get chatMessageHint => _getString('chatMessageHint', 'اكتب رسالتك...');
  String get sendMessage => _getString('sendMessage', 'إرسال الرسالة');
  String get refresh => _getString('refresh', 'تحديث');
  String get retry => _getString('retry', 'إعادة المحاولة');
  String get customer => _getString('customer', 'العميل');
  String get you => _getString('you', 'أنت');

  String _getString(String key, String defaultValue) {
    if (locale.languageCode == 'ar') {
      return defaultValue;
    }
    // Add English translations if needed
    final englishTranslations = {
      'home': 'Home',
      'requests': 'Requests',
      'services': 'Services',
      'portfolio': 'Portfolio',
      'contactUs': 'Contact Us',
      'dozzax': 'DOZZAX',
      'lightMode': 'Light Mode',
      'darkMode': 'Dark Mode',
      'topTierAgency': 'TOP-TIER FLUTTER DEVELOPMENT AGENCY',
      'buildOnceRunEverywhere': 'Build Once, Run Everywhere\nWith Superior Quality',
      'highPerformanceDesc': 'High-performance, scalable applications for iOS, Android, Windows, and macOS.\nEngineered by experts, designed for growth.',
      'launchProject': 'Launch Your Project',
      'exploreWork': 'Explore Our Work',
      'crossPlatformMastery': 'CROSS-PLATFORM MASTERY',
      'macos': 'macOS',
      'windows': 'Windows',
      'ios': 'iOS',
      'android': 'Android',
      'web': 'Web',
      'lightningFast': 'Lightning Fast',
      'optimizedPerformance': 'Optimized performance for a smooth user experience.',
      'enterpriseGrade': 'Enterprise Grade',
      'secureScalable': 'Secure and scalable architecture built to last.',
      'multiPlatform': 'Multi-Platform',
      'oneCodebase': 'One codebase for Mobile, Desktop, and Web.',
      'successfulProjects': '100+',
      'successfulProjectsLabel': 'Successful Projects',
      'globalPartners': '50+',
      'globalPartnersLabel': 'Global Partners',
      'yearsOfInnovation': '6+',
      'yearsOfInnovationLabel': 'Years of Innovation',
      'dozzaxCompany': 'DOZZA X',
      'elevatingBusinesses': 'Elevating businesses through innovative mobile and web solutions. Based in Giza, Egypt, serving the world.',
      'solutions': 'Solutions',
      'amoSystem': 'AMO System',
      'raieLms': 'Raie LMS',
      'customApps': 'Custom Apps',
      'uiuxDesign': 'UI/UX Design',
      'contact': 'Contact',
      'gizaEgypt': 'Giza, Egypt',
      'supportEmail': 'support@dozzax.com',
      'liveChat': 'Live Chat',
      'copyright': '© 2026 Dozza X. All rights reserved.',
      'projectEstimator': 'PROJECT ESTIMATOR',
      'tailorMade': 'Tailor-made for your business',
      'selectFeatures': '1. Select Features',
      'uiuxComplexity': '2. UI/UX Complexity',
      'approxPrice': 'Approx. Price',
      'deliveryTime': 'Delivery Time',
      'finalizeRequest': '3. Finalize Request',
      'fullName': 'Full Name',
      'whatsappPhone': 'WhatsApp / Phone',
      'projectDetails': 'Project Details',
      'submitRequest': 'Submit to Dozza X',
      'requestSentSuccess': 'Request sent successfully!',
      'requestSentFailed': 'Failed to send request.',
      'trackRequests': 'Track Your Previous Requests',
      'noRequestsMessage': 'Here will appear the projects you sent to us at Dozza X',
      'requestDetails': 'My Request Details:',
      'deleteRequest': 'Delete Request',
      'downloadPDF': 'Download Price Offer PDF',
      'showcasingExcellence': 'SHOWCASING EXCELLENCE',
      'builtWithFlutter': 'Built with Flutter. Scaled for Business.',
      'portfolioDescription': 'Explore our diverse range of mobile, desktop, and web solutions developed for clients across the Middle East.',
      'uncategorized': 'Uncategorized',
      'details': 'Details',
      'coreEngine': 'THE CORE ENGINE',
      'flutter': 'Flutter',
      'firebase': 'Firebase',
      'supabase': 'Supabase',
      'restApi': 'REST API',
      'sqlNoSql': 'SQL/NoSQL',
      'manageRequests': 'Manage Client Requests',
      'noNewRequests': 'No new requests currently',
      'contactNumber': 'Contact Number:',
      'projectDetailsLabel': 'Project Details:',
      'requiredFeatures': 'Required Technical Features:',
      'whatsappContact': 'Contact via WhatsApp',
      'generatePDF': 'Generate Price Offer PDF',
      'addNewSystem': 'Add New System',
      'editSystem': 'Edit System',
      'basicInfo': '1. Basic Information',
      'systemTitle': 'System Title (e.g., AMO POS)',
      'briefDescription': 'Brief Description',
      'coverImageUrl': 'Cover Image URL',
      'platformLinks': '2. Available Platform Links',
      'macsOsLink': 'macOS Link',
      'windowsLink': 'Windows Link',
      'iosLink': 'iOS Link',
      'androidLink': 'Android Link',
      'webDashboardLink': 'Web Dashboard Link',
      'technicalFeatures': '3. Technical Features',
      'addFeature': 'Add Technical Feature',
      'pricingPlans': '4. Pricing Plans',
      'addPricingPlan': 'Add Pricing Plan',
      'cancel': 'Cancel',
      'saveSystem': 'Save Entire System',
      'featureName': 'Feature Name',
      'loadingError': 'Loading Error:',
      'successSaved': 'All changes saved successfully',
      'addTechnicalFeature': 'Add Technical Feature',
      'editFeature': 'Edit Feature and Service',
      'price': 'Price (\$)',
      'days': 'Days',
      'implementationRoadmap': 'Implementation Roadmap for this Service:',
      'phaseTitle': 'Phase Title',
      'phaseTechnicalDescription': 'Phase Technical Description',
      'enterprisePosTitle': 'ENTERPRISE POS SOLUTION',
      'getStartedNow': 'Get Started Now',
      'availableOnAllPlatforms': 'AVAILABLE ON ALL PLATFORMS',
      'webDashboard': 'Web Dashboard',
      'coreEngineFeatures': 'Enterprise-Grade Features',
      'chooseYourPlan': 'CHOOSE YOUR PLAN',
      'pricePerMonth': '/mo',
      'experiencePower': 'Experience the power of DozzaX',
      'scheduleDemo': 'Schedule a Live Demo',
      'email': 'Email',
      'password': 'Password',
      'confirmPassword': 'Confirm Password',
      'login': 'Login',
      'signUp': 'Sign Up',
      'pleaseEnterEmail': 'Please enter your email',
      'invalidEmail': 'Invalid email address',
      'pleaseEnterPassword': 'Please enter your password',
      'passwordMinLength': 'Password must be at least 6 characters',
      'pleaseConfirmPassword': 'Please confirm your password',
      'passwordsNotMatch': 'Passwords do not match',
      'haveAccount': 'Already have an account?',
      'createAccount': 'Create Account',
      'fromDozzaX': 'From Dozza X',
      'noInternetConnection': 'No Internet Connection',
      'checkInternetConnection': 'Please check your internet connection',
      'chatSignInRequired': 'Sign in to start a private conversation with our team.',
      'chatLoadError': 'Could not load the conversation',
      'chatSendError': 'Could not send the message',
      'chatNoConversations': 'There are no conversations yet.',
      'chatSelectConversation': 'Select a conversation to view its messages.',
      'chatStartConversation': 'Start the conversation by sending a message.',
      'chatMessageHint': 'Write your message...',
      'sendMessage': 'Send message',
      'refresh': 'Refresh',
      'retry': 'Try again',
      'customer': 'Customer',
      'you': 'You',
    };
    return englishTranslations[key] ?? defaultValue;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ar', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
