// Import necessary packages
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert'; 
import 'package:http/http.dart' as http; 
import 'package:shared_preferences/shared_preferences.dart';

// Import local files and constants
import 'package:springr/pages/auth/register/register_page.dart';
import 'package:springr/utils/constants.dart';
import 'package:springr/services/config.dart';
import 'package:springr/utils/routes.dart';

import '../../../components/c_elevated_button.dart';
import '../../../components/c_text_form_field.dart';
import '../../../components/secondary_button.dart';
import '../../../providers/password_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // A global key for the form and allows validation
  final _formKey = GlobalKey<FormState>();

  // Controllers to manage the input fields
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  // Dispose controllers when the widget is disposed
  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }


  // ---------------------------------------------
  // Helpers method to show error Snackbar
  // ---------------------------------------------  
  void _showErrorSnackbar(String message) {
    // Check if the widget is still mounted before showing the snackbar
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  // ---------------------------------------------
  // Method to handle login logic
  // ---------------------------------------------
  Future<void> _handleLogin() async {
    // Enable Form validation
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    
    // Set loading state to true
    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare login request body for API call
      final identifier = _loginController.text.trim();
      final loginBody = {
        // Use collection-if to conditionally include fields
        if (identifier.contains('@'))
          'email': identifier
        else
          'phonenumber': identifier,
        'password': _passwordController.text,
      };


      // Send a POST request to the login endpoint
      final response = await http.post(
        Uri.parse(loginUrl), 
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(loginBody),
      );

      final responseData = jsonDecode(response.body);

      // HTTP 200 OK
      if (response.statusCode == 200) {
        // Login successful, extract token
        final userToken = responseData['token'];

        // Save token to SharedPreferences
        if (userToken != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', userToken);
          
          if (!mounted) return;
          Navigator.of(context).pushReplacementNamed(RouteGenerator.navigationPage);
        } else {
          _showErrorSnackbar('Login successful: Token not found in response.');
        }
      } else {
        // Login failed, show error message
        final errorMessage = responseData['message'] ?? 'Incorrect email or password';
        _showErrorSnackbar('Login failed: $errorMessage');
      }
    } catch (e) {
      // Another error occurred, show error message
      _showErrorSnackbar('An error occurred: $e');
    } finally {
      // Reset loading state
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
              color: primaryColor.withValues(alpha: 0.2),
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
      body: Stack(
        children: [
          _buildStaticBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 70.h),
                    Text(
                      'Hello, Welcome Back!',
                      textAlign: TextAlign.center,
                      style: heading2Dark,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Login or create an account and experience something amazing',
                      style: descriptionStyle,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 60.h),
                    // Emal/Phone Number Input Field
                    CTextFormField(
                      textControllor: _loginController,
                      hintText: 'E-mail/Phone Number',
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email or phone number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),
                    // Password Input Field with visibility toggle
                    Consumer<PasswordProvider>(
                      builder: (context, pp, child) {
                        return CTextFormField(
                          textControllor: _passwordController,
                          obscureText: pp.isObscure,
                          textInputAction: TextInputAction.done,
                          hintText: 'Password',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                          suffixIcon: IconButton(
                            onPressed: () => pp.toggleIsObscure(),
                            icon: Icon(
                              pp.isObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.grey[600],
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Forgot Password?',
                        style: xSmallTextDark,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    // Sign In Button
                    SizedBox(
                      width: double.infinity,
                      child: CElevatedButton(
                        onPressed: () {
                          if (!_isLoading) {
                            _handleLogin();
                          }
                        },
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Sign In',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text('Or Sign In with', style: xSmallTextDark),
                    SizedBox(height: 16.h),
                    SizedBox(
                      width: double.infinity,
                      child: SecondaryButton(
                        child: const Text(
                          'Google',
                          style: TextStyle(color: Color.fromARGB(255, 250, 250, 250)),
                        ),
                        onPressed: () {
                          // TODO: Implement Google Sign-In
                        },
                      ),
                    ),
                    SizedBox(height: 24.h),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RegisterPage()),
                        );
                      },
                      child: Text.rich(
                        textAlign: TextAlign.center,
                        TextSpan(
                          children: [
                            TextSpan(text: 'Not Register? ', style: smallTextDark),
                            TextSpan(
                              text: 'Create an Account',
                              style: linkText,
                            ),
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
