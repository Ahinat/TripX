import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully!');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp(
        title: 'Travel Planner',
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  // Future<void> _checkAuthState() async {
  //   // Check if user is already logged in
  //   await Future.delayed(
  //     const Duration(milliseconds: 500),
  //   ); // Small delay for smoother UX

  //   if (mounted) {
  //     await context.read<AuthProvider>().checkAuthState();
  //     setState(() {
  //       _isCheckingAuth = false;
  //     });
  //   }
  // }

  Future<void> checkAuthState() async {
    User? user = FirebaseAuth.instance.currentUser;

    print("🔍 Checking Auth State...");
    print("User: $user");

    if (user != null) {
      print("✅ User is logged in");
      print("UID: ${user.uid}");
      print("Email: ${user.email}");
      print("Phone: ${user.phoneNumber}");
      print("Provider data:");
      for (var provider in user.providerData) {
        print(" - Provider ID: ${provider.providerId}");
        print(" - UID: ${provider.uid}");
        print(" - Email: ${provider.email}");
        print(" - Display Name: ${provider.displayName}");
      }

      isAuthenticated = true;
    } else {
      print("❌ No authenticated user");
      isAuthenticated = false;
    }

    notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    // Show splash/loading while checking auth
    if (_isCheckingAuth) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.flight_takeoff,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Travel Planner',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // After checking, show appropriate screen
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isAuthenticated) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
