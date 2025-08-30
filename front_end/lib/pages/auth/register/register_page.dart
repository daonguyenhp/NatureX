// Import necessary packages
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Import custom components and services
import 'package:springr/utils/constants.dart';
import 'package:springr/services/config.dart';
import 'package:springr/pages/auth/login/login_page.dart'; // Import LoginPage for navigation

import '../../../components/c_elevated_button.dart';
import '../../../components/c_text_form_field.dart';
import '../../../providers/password_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // A global key for the form to validate inputs
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  // Dispose controllers to free up resources
  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Helpers to show a message Snackbar
  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ---------------------------------------------
  // Method to handle user registration
  // ---------------------------------------------
  Future<void> _handleRegister() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return; // If form is not valid, do not proceed
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final regBody = {
        "email": _emailController.text.trim(),
        "phonenumber": _phoneController.text.trim(),
        "password": _passwordController.text,
      };

      // Send POST request to registration endpoint
      final response = await http.post(
        Uri.parse(registrationUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(regBody),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage('Registration successful!', isError: false);

        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      } else {
        // Registration failed, show error message
        final errorData = jsonDecode(response.body);
        final errorMessage =
            errorData['message'] ?? 'Registration failed. Please try again.';
        _showMessage(errorMessage);
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('An error occurred: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; 
        });
      }
    }
  }

  // ---------------------------------------------
  // Method to build static background elements
  // ---------------------------------------------
  Widget _buildStaticBackground() {
    return Stack(
      children: [
        Positioned(
          top: -100.h,
          left: -150.w,
          child: Container(
            width: 400.w,
            height: 400.h,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          top: 250.h,
          right: -50.w,
          child: Container(
            width: 100.w,
            height: 100.h,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldColor,
      // Custom AppBar with back button
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          _buildStaticBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Create an account',
                      style: heading2Dark,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Start your journey with us',
                      style: descriptionStyle,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 40.h),
                    CTextFormField(
                      textControllor: _emailController,
                      hintText: 'E-mail',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: secondaryTextColor,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null; 
                      },
                    ),
                    SizedBox(height: 20.h),
                    CTextFormField(
                      textControllor: _phoneController,
                      hintText: 'Phone Number',
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        color: secondaryTextColor,
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 20.h),
                    Consumer<PasswordProvider>(
                      builder: (context, passwordProvider, child) =>
                          CTextFormField(
                            textControllor: _passwordController,
                            hintText: 'Password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: secondaryTextColor,
                            ),
                            obscureText: passwordProvider.isObscure,
                            suffixIcon: IconButton(
                              icon: Icon(
                                passwordProvider.isObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: secondaryTextColor,
                              ),
                              onPressed: () =>
                                  passwordProvider.toggleIsObscure(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                    ),
                    SizedBox(height: 20.h),
                    Consumer<PasswordProvider>(
                      builder: (context, passwordProvider, child) =>
                          CTextFormField(
                            textControllor: _confirmPasswordController,
                            hintText: 'Confirm Password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: secondaryTextColor,
                            ),
                            obscureText: passwordProvider.isConfirmObscure,
                            suffixIcon: IconButton(
                              icon: Icon(
                                passwordProvider.isConfirmObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: secondaryTextColor,
                              ),
                              onPressed: () =>
                                  passwordProvider.toggleIsConfirmObscure(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (value != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null; 
                            },
                          ),
                    ),
                    SizedBox(height: 40.h),
                    SizedBox(
                      width: double.infinity,
                      child: CElevatedButton(
                        onPressed: () {
                          if (!_isLoading) {
                            _handleRegister();
                          }
                        },
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white, 
                                  strokeWidth: 2,  
                                ),
                              )
                            : const Text(
                                'Register',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    InkWell(
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        }
                      },
                      child: Text.rich(
                        textAlign: TextAlign.center,
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Already have an account? ',
                              style: smallTextDark,
                            ),
                            TextSpan(text: 'Login now', style: linkText),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
