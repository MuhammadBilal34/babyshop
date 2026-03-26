import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  bool _obscurePassword = true;

  static const Color pinkPrimary =const Color.fromARGB(238, 240, 86, 175);
  static const Color pinkLight = Color(0xFFFFF0F5);
  static const Color pinkSurface = Color(0xFFFFE4E1);
  static const Color pinkSecondary = const Color.fromARGB(238, 240, 86, 175);

  void loginUser() async {
    if (_formKey.currentState!.validate()) {
      try {
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passController.text.trim(),
        );

        final String uid = credential.user!.uid;
        final SharedPreferences prefs = await SharedPreferences.getInstance();

        final userDoc = await FirebaseFirestore.instance.collection("users").doc(uid).get();
        final userDetails = userDoc.data();

        if (userDetails == null) throw Exception("User data not found in Firestore.");

        final String role = userDetails["role"] ?? "user";
        final String username = userDetails["username"] ?? "User";
        final String email = userDetails["email"] ?? emailController.text.trim();

        await prefs.setString("role", role);
        await prefs.setString("username", username);
        await prefs.setString("id", uid);
        await prefs.setString("email", email);
        await prefs.setBool("isloggedIn", true);
        await prefs.setBool("isAdmin", role == "admin");

        if (role == "admin") {
          Navigator.pushReplacementNamed(context, "/adminhome");
        } else {
          Navigator.pushReplacementNamed(context, "/home");
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Signed in as $email", style: const TextStyle(color: Colors.white)),
            backgroundColor: pinkPrimary,
          ),
        );
      } on FirebaseAuthException catch (e) {
        String errorMessage = "Login failed";
        if (e.code == 'user-not-found') {
          errorMessage = "No user found for that email.";
        } else if (e.code == 'wrong-password') {
          errorMessage = "Wrong password provided.";
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage, style: const TextStyle(color: Colors.white)),
            backgroundColor: Color.fromARGB(255, 112, 184, 233),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }
  }

  void resetPassword() async {
    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email to reset password")),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailController.text.trim());

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Reset Link Sent"),
          content: Text("A password reset link has been sent to ${emailController.text.trim()}"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Failed to send reset email"),
          backgroundColor: Color.fromARGB(255, 112, 184, 233),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pinkLight,
      appBar: AppBar(
        title: const Text("BabyShopHub"),
        centerTitle: true,
        backgroundColor: pinkPrimary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                "Welcome Back!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: pinkPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  hintText: "Enter email",
                  prefixIcon: const Icon(Icons.email),
                  filled: true,
                  fillColor: pinkSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return "Email is required";
                  if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,4}$').hasMatch(value.trim())) {
                    return "Email format is not valid";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: passController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  hintText: "Enter password",
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: pinkSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Password is required";
                  if (!RegExp(r'^(?=.*[a-z])(?=.*\d)[A-Za-z\d@$!%*?&]{5,}$').hasMatch(value)) {
                    return "Password must include lowercase, digit, and be 5+ chars";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: resetPassword,
                  child: Text(
                    "Forgot Password?",
                    style: TextStyle(color: pinkSecondary, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loginUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: pinkPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text("Log In", style: TextStyle(fontSize: 20, color: Colors.white)),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
                child: Text(
                  "Don't have an account? Sign Up",
                  style: TextStyle(color: pinkSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
