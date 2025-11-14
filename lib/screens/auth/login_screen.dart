import 'package:flutter/material.dart';
import '../admin/admin_screens/admin_dashboard.dart';
import '../supervisor/supervisor_dashboard.dart';
import '../staff/staff_dashboard.dart';
import '../accountant/accountant_dashboard.dart';
import '../customer/customer_dashboard.dart';
import 'signup_screen.dart';
import '../../data/dummy_users.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _floatingAnimation = Tween<double>(begin: 0, end: 20).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _animationController.reverse();
        } else if (status == AnimationStatus.dismissed) {
          _animationController.forward();
        }
      });

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ Login using DummyUsers
  Future<void> _loginUser() async {
    final emailOrName = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (emailOrName.isEmpty || password.isEmpty) {
      _showSnackBar("Please enter both email/username and password");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = DummyUsers.users.firstWhere(
        (u) =>
            (u['email'] == emailOrName || u['name'] == emailOrName) &&
            u['password'] == password,
        orElse: () => {},
      );

      if (user.isNotEmpty) {
        final role = user['role']!.toLowerCase();
        final name = user['name'] ?? "";
        _navigateToDashboard(role, name, emailOrName);
      } else {
        _showSnackBar("Invalid email/username or password");
      }
    } catch (e) {
      _showSnackBar("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToDashboard(String role, String name, String email) {
    Widget screen;
    switch (role) {
      case "admin":
        screen = AdminDashboard(adminName: name);
        break;
      case "supervisor":
        screen = SupervisorDashboard(supervisorName: name);
        break;
      case "staff":
        screen = const StaffDashboard();
        break;
      case "accountant":
        screen = const AccountantDashboard();
        break;
      case "customer":
        screen = CustomerDashboard(customerName: name, email: email);
        break;
      default:
        _showSnackBar("Unknown role");
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orangeAccent, Colors.pinkAccent],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
          ),

          // Floating ice cream icons
          AnimatedBuilder(
            animation: _floatingAnimation,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    top: 50 + _floatingAnimation.value,
                    left: 30,
                    child: const Icon(Icons.icecream,
                        color: Colors.white70, size: 40),
                  ),
                  Positioned(
                    top: 150 - _floatingAnimation.value,
                    right: 50,
                    child: const Icon(Icons.icecream,
                        color: Colors.white60, size: 35),
                  ),
                  Positioned(
                    bottom: 100 + _floatingAnimation.value,
                    left: 100,
                    child: const Icon(Icons.icecream,
                        color: Colors.white54, size: 45),
                  ),
                ],
              );
            },
          ),

          // Login Card
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 10,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "IceCream Store 🍦",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.pinkAccent,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: "Email or Username",
                          prefixIcon: Icon(Icons.email),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(_isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _loginUser,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pinkAccent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 60, vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "Login",
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account? "),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const SignupScreen()),
                              );
                            },
                            child: const Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Colors.pinkAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
