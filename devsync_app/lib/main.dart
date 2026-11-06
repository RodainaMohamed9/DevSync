import 'package:devsync/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:devsync/features/main/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/cubit/theme_state.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/otp_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DevSyncApp());
}

class DevSyncApp extends StatelessWidget {
  const DevSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => AuthCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'DevSync',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            home: StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(body: Center(child: CircularProgressIndicator()));
                }
                
                if (snapshot.hasData) {
                  // User is logged in, check if they are verified
                  return const AuthCheckWrapper();
                }
                
                return const LoginScreen();
              },
            ),
          );
        },
      ),
    );
  }
}

// Wrapper to check isVerified from Firestore
class AuthCheckWrapper extends StatelessWidget {
  const AuthCheckWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final isVerified = data['isVerified'] ?? false;
          final isProfileComplete = data['isProfileComplete'] ?? false;
          
          if (isVerified == true) {
            if (isProfileComplete == true) {
              return const MainScreen();
            } else {
              // If logged in via social but profile incomplete, we should ideally route here
              // For now, if they logged in via email, isProfileComplete is true.
              return const MainScreen(); // Modify if you want a specific profile completion route
            }
          } else {
            // Not verified, show OTP screen (Standard flow)
            return OtpScreen(email: user.email ?? '', isForPasswordReset: false); // <--- FIXED
          }
        }
        
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}