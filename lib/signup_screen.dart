import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';
import 'firestore_service.dart';
import 'app_user.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  final _auth = AuthService();
  final _fs = FirestoreService();

  bool loading = false;

  // ✅ PSUT colors
  static const psutBlue = Color(0xFF003A70);
  static const psutGold = Color(0xFFF4B400);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      // ✅ Signup (Firebase auto login happens here)
      UserCredential cred = await _auth.signup(
        _email.text.trim(),
        _pass.text.trim(),
      );

      // ✅ Save user profile in Firestore
      await _fs.createUser(
        AppUser(
          uid: cred.user!.uid,
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          photoUrl: "",
        ),
      );

      if (!mounted) return;

      // ✅ Correct message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created ✅ Welcome!")),
      );

      // ✅ Go back to first screen (StreamBuilder will open HomeScreen automatically)
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Signup failed: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  InputDecoration _dec({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Column(
          children: [
            // ✅ Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    psutBlue,
                    psutBlue.withOpacity(0.92),
                    psutBlue.withOpacity(0.82),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Create Account",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Princess Sumaya University • Lost & Found",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const SizedBox(height: 16),

                  Card(
                    elevation: 3,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Join PSUT Community 🎓",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Fill your information to continue",
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                            const SizedBox(height: 18),

                            TextFormField(
                              controller: _name,
                              decoration: _dec(
                                label: "Full Name",
                                icon: Icons.person_outline,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? "Name required"
                                  : null,
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: _dec(
                                label: "Email",
                                icon: Icons.email_outlined,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Email required";
                                }
                                if (!v.contains("@")) return "Invalid email";
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              decoration: _dec(
                                label: "Phone",
                                icon: Icons.phone_outlined,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? "Phone required"
                                  : null,
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _pass,
                              obscureText: true,
                              decoration: _dec(
                                label: "Password",
                                icon: Icons.lock_outline,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return "Password required";
                                }
                                if (v.length < 6) return "Min 6 characters";
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _confirm,
                              obscureText: true,
                              decoration: _dec(
                                label: "Confirm Password",
                                icon: Icons.lock_reset_outlined,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return "Confirm required";
                                }
                                if (v != _pass.text) return "Passwords not match";
                                return null;
                              },
                            ),

                            const SizedBox(height: 18),

                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: loading ? null : _signup,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: psutGold,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: loading
                                    ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                    : const Text(
                                  "Create Account",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    "By signing up, you agree to use the app responsibly inside PSUT.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
