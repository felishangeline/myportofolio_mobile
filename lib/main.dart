import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ApiClient _apiClient = ApiClient();

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _apiClient),
        ChangeNotifierProvider<AuthState>(create: (_) => AuthState(_apiClient)),
      ],
      child: MaterialApp(
        title: 'MyPortofolio',
        debugShowCheckedModeBanner: false,
        theme: _buildAppTheme(),
        home: const MyHomePage(),
      ),
    );
  }
}

ThemeData _buildAppTheme() {
  const primaryBrown = Color(0xFF6F4E37);
  const mediumBrown = Color(0xFFA47551);
  const sandContainer = Color(0xFFEADBC8);
  const creamBackground = Color(0xFFFAF6F1);
  const warmSurface = Color(0xFFFFFDF9);
  const warmOutline = Color(0xFFD8C3A5);
  const darkText = Color(0xFF2C1E16);
  const mutedText = Color(0xFF6E5A4F);

  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primaryBrown,
    onPrimary: Colors.white,
    primaryContainer: sandContainer,
    onPrimaryContainer: darkText,
    secondary: mediumBrown,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF1E5D6),
    onSecondaryContainer: darkText,
    surface: warmSurface,
    onSurface: darkText,
    onSurfaceVariant: mutedText,
    outline: warmOutline,
    outlineVariant: Color(0xFFE9DCCB),
    error: Color(0xFF9E3B2E),
    onError: Colors.white,
  );

  return ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    scaffoldBackgroundColor: creamBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryBrown,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: creamBackground),
    cardTheme: CardThemeData(
      color: warmSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE9DCCB)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: warmSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: warmOutline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: warmOutline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryBrown, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryBrown,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryBrown,
        side: const BorderSide(color: warmOutline),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF4A3324),
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE9DCCB),
      thickness: 1,
    ),
  );
}
