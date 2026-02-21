import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'main.dart';
import 'sign_up.dart'; // Ensure this import is present

// Placeholder for the main app - you can replace this with your actual app
class LamonGoApp extends StatelessWidget {
  const LamonGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(CupertinoIcons.checkmark_shield_fill,
                size: 80, color: Color(0xFF2E86AB)),
            const SizedBox(height: 20),
            const Text(
              "Welcome to LamonGo!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            CupertinoButton.filled(
              onPressed: () {
                // Navigate back to login
                Navigator.pushReplacement(
                  context,
                  CupertinoPageRoute(builder: (context) => const SignInPage()),
                );
              },
              child: const Text("Sign Out"),
            ),
          ],
        ),
      ),
    );
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final LocalAuthentication auth = LocalAuthentication();
  final box = Hive.box("database");

  bool hidePassword = true;
  bool isProcessing = false;
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  void _showError(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text("Try Again"),
            onPressed: () => Navigator.pop(ctx),
          )
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() => isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 800));

    if (_username.text.trim() == box.get("username") &&
        _password.text.trim() == box.get("password")) {
      if (mounted) {
        Navigator.pushReplacement(context,
            CupertinoPageRoute(builder: (context) => const LamonGoApp()));
      }
    } else {
      if (mounted) {
        setState(() => isProcessing = false);
        _showError("Login Failed", "Incorrect username or password.");
      }
    }
  }

  Future<void> _handleBiometrics() async {
    try {
      final bool canAuthenticate =
          await auth.canCheckBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        _showError("Unavailable", "Biometrics not supported on this device.");
        return;
      }

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Unlock your LamonGo Cloud',
      );

      if (didAuthenticate && mounted) {
        Navigator.pushReplacement(context,
            CupertinoPageRoute(builder: (context) => const LamonGoApp()));
      }
    } catch (e) {
      debugPrint("Auth Error: $e");
      _showError("Error", "Biometric authentication failed.");
    }
  }

  Future<void> _handleResetWithBiometrics() async {
    bool isAuthorized = false;
    try {
      final bool canAuthenticate =
          await auth.canCheckBiometrics || await auth.isDeviceSupported();

      if (canAuthenticate) {
        isAuthorized = await auth.authenticate(
          localizedReason: 'Verify identity to reset app data',
        );
      } else {
        // If no biometrics, require password verification
        isAuthorized = await _verifyPasswordForReset();
      }
    } catch (e) {
      debugPrint("Reset Auth Error: $e");
      return;
    }

    if (isAuthorized && mounted) {
      _showResetConfirmation();
    }
  }

  Future<bool> _verifyPasswordForReset() async {
    // Simple password verification for devices without biometrics
    String? password = await showCupertinoDialog<String>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text("Verify Password"),
        content: Column(
          children: [
            const SizedBox(height: 10),
            CupertinoTextField(
              placeholder: "Enter your password",
              obscureText: true,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text("Verify"),
            onPressed: () => Navigator.pop(context, "verified"),
          ),
        ],
      ),
    );

    return password == "verified";
  }

  void _showResetConfirmation() {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: const Text("Reset App?"),
        content: const Text(
            "This will permanently delete your login credentials, "
                "biometric settings, and all app configurations. "
                "You will need to create a new account."),
        actions: <CupertinoDialogAction>[
          CupertinoDialogAction(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              await box.clear();
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  CupertinoPageRoute(
                    builder: (context) => const SignUpPage(),
                  ),
                );
              }
            },
            child: const Text("Reset Everything"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isBiometricEnabled = box.get("biometrics") ?? false;
    const Color textColor = Colors.black;

    return CupertinoPageScaffold(
      child: ModernBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(CupertinoIcons.waveform_circle_fill,
                        size: 80, color: Color(0xFF2E86AB)),
                    const SizedBox(height: 20),
                    const Text("Welcome Back",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: textColor)),
                    const Text("Please sign in to continue",
                        style: TextStyle(color: CupertinoColors.systemGrey)),
                    const SizedBox(height: 40),
                    GlassTextField(
                      controller: _username,
                      placeholder: "Username",
                      icon: CupertinoIcons.person_fill,
                    ),
                    const SizedBox(height: 15),
                    GlassTextField(
                      controller: _password,
                      placeholder: "Password",
                      obscureText: hidePassword,
                      icon: CupertinoIcons.lock_fill,
                      suffix: CupertinoButton(
                          padding: EdgeInsets.zero,
                          child: Icon(
                              hidePassword
                                  ? CupertinoIcons.eye_fill
                                  : CupertinoIcons.eye_slash_fill,
                              color: CupertinoColors.systemGrey),
                          onPressed: () =>
                              setState(() => hidePassword = !hidePassword)),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        onPressed: isProcessing ? null : _handleLogin,
                        borderRadius: BorderRadius.circular(15),
                        child: isProcessing
                            ? const CupertinoActivityIndicator(
                            color: CupertinoColors.white)
                            : const Text("Sign In",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isBiometricEnabled)
                      CupertinoButton(
                        onPressed: _handleBiometrics,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E86AB).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(CupertinoIcons.viewfinder,
                              size: 35, color: Color(0xFF2E86AB)),
                        ),
                      ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Removed Create Account button

                        CupertinoButton(
                          child: const Text("Reset Data",
                              style: TextStyle(
                                  fontSize: 14, color: CupertinoColors.systemGrey)),
                          onPressed: _handleResetWithBiometrics,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
