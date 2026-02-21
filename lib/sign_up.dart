import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'main.dart';
import 'sign_in.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final box = Hive.box("database");
  bool hidePassword = true;
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  void _showError(String message) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text("Oops"),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(ctx),
          )
        ],
      ),
    );
  }

  void _handleSignup() {
    if (_username.text.trim().isEmpty || _password.text.trim().isEmpty) {
      _showError("Please fill in all fields.");
      return;
    }

    if (_password.text.trim().length < 6) {
      _showError("Password must be at least 6 characters.");
      return;
    }

    box.put("username", _username.text.trim());
    box.put("password", _password.text.trim());
    box.put("biometrics", false);
    if (box.get("storage") == null) {
      box.put("storage", 0.0);
    }

    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text("Success"),
        content: const Text("Account created successfully!\nPlease sign in to continue."),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text("Sign In"),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                CupertinoPageRoute(builder: (context) => const SignInPage()),
              );
            },
          )
        ],
      ),
    );
  }

  void _navigateToSignIn() {
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (context) => const SignInPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color textColor = Color(0xFF2D3436);

    return CupertinoPageScaffold(
      child: ModernBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Create\nAccount",
                    style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                        color: textColor)),
                const SizedBox(height: 10),
                const Text("Sign up to start your secure cloud storage.",
                    style: TextStyle(
                        fontSize: 16, color: CupertinoColors.systemGrey)),
                const SizedBox(height: 40),
                GlassTextField(
                  controller: _username,
                  placeholder: "Username",
                  icon: CupertinoIcons.person,
                ),
                const SizedBox(height: 15),
                GlassTextField(
                  controller: _password,
                  placeholder: "Password",
                  icon: CupertinoIcons.lock,
                  obscureText: hidePassword,
                  suffix: CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Icon(
                        hidePassword
                            ? CupertinoIcons.eye_fill
                            : CupertinoIcons.eye_slash_fill,
                        color: CupertinoColors.systemGrey),
                    onPressed: () =>
                        setState(() => hidePassword = !hidePassword),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Password must be at least 6 characters",
                  style: TextStyle(
                    fontSize: 12,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton.filled(
                    onPressed: _handleSignup,
                    borderRadius: BorderRadius.circular(15),
                    child: const Text("Get Started",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account? ",
                      style: TextStyle(color: CupertinoColors.systemGrey),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text(
                        "Sign In",
                        style: TextStyle(
                          color: Color(0xFF2E86AB),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _navigateToSignIn,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}