import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/upload_screen.dart';
import 'screens/signature_screen.dart';
import 'screens/signing_screen.dart';
import 'providers/app_state_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppStateProvider(),
      child: MaterialApp(
        title: 'Sign From Snap',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6366F1),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: 'Roboto',
        ),

        home: const AppNavigator(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AppNavigator extends StatelessWidget {
  const AppNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        switch (appState.currentStep) {
          case AppStep.upload:
            return const UploadScreen();
          case AppStep.signature:
            return const SignatureScreen();
          case AppStep.signing:
            return const SigningScreen();
        }
      },
    );
  }
}
