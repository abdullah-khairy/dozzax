import 'package:dozzax/view/admin/ClientRequestsAdminPage.dart';
import 'package:dozzax/view/admin/servicesAdminDashboardPage.dart';
import 'package:dozzax/view/admin/ProjectsAdminPage.dart';
import 'package:dozzax/models/requestClient.dart';
import 'package:dozzax/view/auth/login.dart';
import 'package:dozzax/view/auth/signUp.dart';
import 'package:dozzax/view/pages/CommunityAppsPage.dart';
import 'package:dozzax/view/admin/CommunityAdminPage.dart';
import 'package:dozzax/view/pages/AmoProductPage.dart';
import 'package:dozzax/view/pages/ContactEstimationPage.dart';
import 'package:dozzax/view/pages/Home.dart';
import 'package:dozzax/view/pages/PortfolioPage.dart';
import 'package:dozzax/view/pages/SupportChatPage.dart';
import 'package:dozzax/view/pages/WebsiteInfoPage.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/l10n/app_localizations.dart';
import 'package:dozzax/models/auth/saved_login_middleware.dart';
import 'package:dozzax/models/auth/userController.dart';
import 'package:dozzax/view/programmers/ProgrammerProfilePage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

// Navigation Provider for state management
class NavigationProvider with ChangeNotifier {
  String _currentRoute = '/';

  String get currentRoute => _currentRoute;

  void navigateTo(String route) {
    _currentRoute = route;
    notifyListeners();
  }
}

// Theme Provider for Dark/Light mode
class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = true; // Default is dark mode
  bool _isInitialized = false; // Track if we've checked system preference

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Initialize theme based on system preference
  void initializeWithSystemPreference(BuildContext context) {
    if (!_isInitialized) {
      final brightness = MediaQuery.of(context).platformBrightness;
      final shouldBeDark = brightness == Brightness.dark;
      if (_isDarkMode != shouldBeDark) {
        _isDarkMode = shouldBeDark;
        notifyListeners();
      }
      _isInitialized = true;
    }
  }
}

class LanguageProvider with ChangeNotifier {
  Locale _appLocale = const Locale('ar');

  Locale get appLocale => _appLocale;

  void toggleLanguage() {
    if (_appLocale.languageCode == 'ar') {
      _appLocale = const Locale('en');
    } else {
      _appLocale = const Locale('ar');
    }
    notifyListeners();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: 'https://lsgjlstekpxfzbsrfpni.supabase.co', anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxzZ2psc3Rla3B4Znpic3JmcG5pIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcwMzg5ODgsImV4cCI6MjA5MjYxNDk4OH0.p4lixBERGQK82moFnDcfpvrDigNnc40anlIAzfKzF8A');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize SavedLoginMiddleware
  final savedLoginMiddleware = SavedLoginMiddleware();
  await savedLoginMiddleware.init();

  usePathUrlStrategy();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // التصحيح: يجب إضافة LanguageProvider هنا ليكون متاحاً لـ MaterialApp
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(
          create: (_) => RequestClient(name: '', phone: '', projectType: '', details: '', features: []),
        ),
        // Add SavedLoginMiddleware as a provider
        Provider<SavedLoginMiddleware>(create: (_) => savedLoginMiddleware),
        // Add UserController
        ChangeNotifierProvider(create: (_) => UserController()),
      ],
      child: DozzaXWebsite(),
    ),
  );
}

class DozzaXWebsite extends StatefulWidget {
  @override
  _DozzaXWebsiteState createState() => _DozzaXWebsiteState();
}

class _DozzaXWebsiteState extends State<DozzaXWebsite> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ThemeProvider>().initializeWithSystemPreference(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    // التصحيح: يجب استخدام Consumer للـ LanguageProvider لكي يتحدث التطبيق عند تغيير اللغة
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, langProvider, child) {
        final routes = <String, WidgetBuilder>{
          '/': (context) => HomePage(),
          '/amo': (context) => AmoProductPage(),
          '/contact': (context) => ContactEstimationPage(),
          '/portfolio': (context) => PortfolioPage(),
          '/projects-admin': (context) => ProjectsAdminPage(),
          '/services': (context) => servicesAdminDashboardPage(),
          '/requests': (context) => ClientRequestsAdminPage(),
          '/support-chat': (context) => const SupportChatPage(),
          '/login': (context) => Login(),
          '/signup': (context) => SignUp(),
          '/profile': (context) => ProgrammerProfilePage(),
          '/community': (context) => const CommunityAppsPage(),
          '/community-admin': (context) => const CommunityAdminPage(),
          '/about': (context) => const WebsiteInfoPage(type: WebsiteInfoType.about),
          '/terms': (context) => const WebsiteInfoPage(type: WebsiteInfoType.terms),
          '/refund-policy': (context) => const WebsiteInfoPage(type: WebsiteInfoType.refunds),
          '/privacy-policy': (context) => const WebsiteInfoPage(type: WebsiteInfoType.privacy),
          '/shipping-policy': (context) => const WebsiteInfoPage(type: WebsiteInfoType.shipping),
          '/checkout': (context) => const WebsiteInfoPage(type: WebsiteInfoType.checkout),
        };
        Route<dynamic>? generateRoute(RouteSettings settings) {
          final uri = Uri.tryParse(settings.name ?? '');
          final segments = uri?.pathSegments.where((segment) => segment.isNotEmpty).toList();
          if (segments != null && segments.length == 2 && (segments.first == 'project' || segments.first == 'amo')) {
            final projectMatch = RegExp(r'^(?:.*-)?(\d+)$').firstMatch(segments.last);
            final projectId = projectMatch == null ? null : int.tryParse(projectMatch.group(1)!);
            if (projectId != null) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => AmoProductPage(projectId: projectId),
              );
            }
          }
          if (uri?.path == '/community') {
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const CommunityAppsPage());
          }
          return null;
        }

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Dozza X',
          // استخدام اللغة من الـ Provider
          locale: langProvider.appLocale,

          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          supportedLocales: const [Locale('ar'), Locale('en')],
          theme: themeProvider.isDarkMode ? AppTheme.darkTheme().copyWith(textTheme: GoogleFonts.lexendTextTheme(AppTheme.darkTheme().textTheme)) : AppTheme.lightTheme().copyWith(textTheme: GoogleFonts.lexendTextTheme(AppTheme.lightTheme().textTheme)),
          initialRoute: Uri.base.path,
          routes: routes,
          onGenerateInitialRoutes: (initialRoute) {
            final settings = RouteSettings(name: initialRoute);
            final generatedRoute = generateRoute(settings);
            if (generatedRoute != null) return [generatedRoute];

            final routeBuilder = routes[initialRoute];
            if (routeBuilder != null) {
              return [MaterialPageRoute<void>(settings: settings, builder: routeBuilder)];
            }

            return [
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: '/'),
                builder: routes['/']!,
              ),
            ];
          },
          onGenerateRoute: generateRoute,
        );
      },
    );
  }
}
