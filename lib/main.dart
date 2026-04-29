import 'package:dozzax/admin/AdminDashboardPage.dart';
import 'package:dozzax/admin/ProjectsAdminPage.dart';
import 'package:dozzax/models/requestClient.dart';
import 'package:dozzax/pages/AmoProductPage.dart';
import 'package:dozzax/pages/ContactEstimationPage.dart';
import 'package:dozzax/pages/Home.dart';
import 'package:dozzax/pages/PortfolioPage.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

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

  // void setDarkMode(bool isDark) {
  //   _isDarkMode = isDark;
  //   notifyListeners();
  // }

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

// void main() {
//   runApp(DozzaXApp());
// }

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lsgjlstekpxfzbsrfpni.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxzZ2psc3Rla3B4Znpic3JmcG5pIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcwMzg5ODgsImV4cCI6MjA5MjYxNDk4OH0.p4lixBERGQK82moFnDcfpvrDigNnc40anlIAzfKzF8A',
  );


// ...

await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
);
  runApp(
    MultiProvider(
      providers: [
        // الـ Provider الخاص بالتنقل الذي أنشأته سابقاً
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // أضف Requistclint هنا ليكون متاحاً في كل التطبيق
        ChangeNotifierProvider(create: (_) => RequestClient(name: '', phone: '', projectType: '', details: '', features: [] )),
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
    // Initialize theme based on system preference after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ThemeProvider>().initializeWithSystemPreference(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Dozza X',
          theme: themeProvider.isDarkMode
              ? AppTheme.darkTheme().copyWith(
                  textTheme: GoogleFonts.lexendTextTheme(
                    AppTheme.darkTheme().textTheme,
                  ),
                )
              : AppTheme.lightTheme().copyWith(
                  textTheme: GoogleFonts.lexendTextTheme(
                    AppTheme.lightTheme().textTheme,
                  ),
                ),
          // نظام التنقل بين الصفحات
          initialRoute: '/',
          
          routes: {
            '/': (context) => HomePage(),
            '/amo': (context) => AmoProductPage(),
            '/contact': (context) => ContactEstimationPage(),
            '/portfolio': (context) => PortfolioPage(),
            '/projects-admin': (context) => ProjectsAdminPage(),
            '/admin': (context) => AdminDashboardPage(),

          },
        );
      },
    );
  }
}
