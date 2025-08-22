import 'package:flutter/material.dart';
import '../Database/database_file.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String userIdentifier; // This should be the current user's username or email

  const ChangePasswordScreen({super.key, required this.userIdentifier});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameOrEmailController = TextEditingController();
  final _newUsernameController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isUsernameOrEmailVisible = false;
  bool _isOldPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  bool _changeUsername = false;
  bool _changePassword = true;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    // Pre-fill the username/email if provided
    _usernameOrEmailController.text = widget.userIdentifier;
  }

  @override
  void dispose() {
    _usernameOrEmailController.dispose();
    _newUsernameController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Password validation function
  String? _validateNewPassword(String? value) {
    if (!_changePassword) return null; // Skip validation if not changing password

    if (value == null || value.isEmpty) {
      return 'Please enter a new password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (value.length > 15) {
      return 'Password must not exceed 15 characters';
    }

    // Check for at least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }

    // Check for at least one special character
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }

    if (value == _oldPasswordController.text) {
      return 'New password must be different from current password';
    }

    return null;
  }

  // Username validation function
  String? _validateNewUsername(String? value) {
    if (!_changeUsername) return null; // Skip validation if not changing username

    if (value == null || value.trim().isEmpty) {
      return 'Please enter a new username';
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (value.trim().length > 20) {
      return 'Username must not exceed 20 characters';
    }
    // Check for valid username characters (alphanumeric and underscore)
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value.trim())) {
      return 'Username can only contain letters, numbers, and underscore';
    }
    return null;
  }

  Future<void> _updateUserDetails() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_changeUsername && !_changePassword) {
      _showSnackBar('Please select what you want to change!', Colors.orange);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // First validate the current password with username/email
      Map<String, dynamic>? user = await _dbHelper.validateLogin(
        _usernameOrEmailController.text.trim(),
        _oldPasswordController.text,
      );

      if (user == null) {
        _showSnackBar('Invalid username/email or current password!', Colors.red);
        setState(() {
          _isLoading = false;
        });
        return;
      }

      bool success = true;
      String successMessage = '';

      // Check if new username already exists (if changing username)
      if (_changeUsername) {
        bool usernameExists = await _dbHelper.usernameExists(_newUsernameController.text.trim());
        if (usernameExists) {
          _showSnackBar('Username already exists! Please choose another.', Colors.red);
          setState(() {
            _isLoading = false;
          });
          return;
        }

        // Update username
        bool usernameUpdated = await _dbHelper.updateUsernameByIdentifier(
          _usernameOrEmailController.text.trim(),
          _newUsernameController.text.trim(),
        );

        if (!usernameUpdated) {
          success = false;
        } else {
          successMessage += 'Username updated successfully! ';
        }
      }

      // Update password if requested
      if (_changePassword && success) {
        bool passwordUpdated = await _dbHelper.updatePassword(
          _usernameOrEmailController.text.trim(),
          _newPasswordController.text,
        );

        if (!passwordUpdated) {
          success = false;
        } else {
          successMessage += 'Password updated successfully!';
        }
      }

      if (success) {
        _showSnackBar(successMessage.trim(), Colors.green);

        // Wait a moment for the success message to show
        await Future.delayed(Duration(seconds: 2));
        Navigator.pop(context);
      } else {
        _showSnackBar('Failed to update details. Please try again.', Colors.red);
      }
    } catch (e) {
      _showSnackBar('An error occurred: $e', Colors.red);
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              "Update Account",
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 25,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Options to select what to change
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                         color: Color(0xfff8f8f8),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.black
                        )
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "What would you like to update?",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Checkbox(
                                value: _changeUsername,
                                onChanged: (value) {
                                  setState(() {
                                    _changeUsername = value ?? false;
                                  });
                                },
                                activeColor: Color(0xFF6dbefe),
                              ),
                              Text(
                                "Change Username",
                                style: TextStyle(color: Colors.black, fontSize: 14),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Checkbox(
                                value: _changePassword,
                                onChanged: (value) {
                                  setState(() {
                                    _changePassword = value ?? false;
                                  });
                                },
                                activeColor:Color(0xFF6dbefe),//color: Color(0xFF6dbefe)
                              ),
                              Text(
                                "Change Password",
                                style: TextStyle(color: Colors.black, fontSize: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // Username or Email Field
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: TextFormField(
                      controller: _usernameOrEmailController,
                      style: TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your current username or email';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "Current Username or Email",
                        labelStyle: TextStyle(color: Colors.black),
                        prefixIcon: Icon(Icons.person_outline, color: Colors.black),
                        filled: true,
                        fillColor: Color(0xfff8f8f8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.black),
                        ),
                        errorStyle: TextStyle(color: Colors.red),
                        helperText: "Enter your current username or email",
                        helperStyle: TextStyle(color: Colors.black, fontSize: 12),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // New Username Field (only shown if changing username)
                  if (_changeUsername) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                      child: TextFormField(
                        controller: _newUsernameController,
                        style: TextStyle(color: Colors.black),
                        validator: _validateNewUsername,
                        decoration: InputDecoration(
                          labelText: "New Username",
                          labelStyle: TextStyle(color: Colors.black),
                          prefixIcon: Icon(Icons.alternate_email, color: Colors.black),
                          filled: true,
                          fillColor: Color(0xfff8f8f8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black),
                          ),
                          errorStyle: TextStyle(color: Colors.red),
                          helperText: "3-20 characters, letters, numbers, and underscore only",
                          helperStyle: TextStyle(color: Colors.black, fontSize: 11),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],

                  // Current Password Field
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: TextFormField(
                      controller: _oldPasswordController,
                      style: TextStyle(color: Colors.black),
                      obscureText: !_isOldPasswordVisible,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your current password';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "Current Password",
                        labelStyle: TextStyle(color: Colors.black),
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.black),
                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isOldPasswordVisible = !_isOldPasswordVisible;
                            });
                          },
                          child: Icon(
                            _isOldPasswordVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.black,
                          ),
                        ),
                        filled: true,
                        fillColor: Color(0xfff8f8f8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color:Colors.black),
                        ),
                        errorStyle: TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // New Password Fields (only shown if changing password)
                  if (_changePassword) ...[
                    // New Password Field
                    Padding(
                      padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                      child: TextFormField(
                        controller: _newPasswordController,
                        style: TextStyle(color: Colors.black),
                        obscureText: !_isNewPasswordVisible,
                        validator: _validateNewPassword,
                        decoration: InputDecoration(
                          labelText: "New Password",
                          labelStyle: TextStyle(color: Colors.black),
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.black),
                          suffixIcon: GestureDetector(
                            onTap: () {
                              setState(() {
                                _isNewPasswordVisible = !_isNewPasswordVisible;
                              });
                            },
                            child: Icon(
                              _isNewPasswordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.black,
                            ),
                          ),
                          filled: true,
                          fillColor: Color(0xfff8f8f8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color:Colors.black),
                          ),
                          errorStyle: TextStyle(color: Colors.red),
                          helperText: "8-15 chars, 1 uppercase, 1 lowercase, 1 special char",
                          helperStyle: TextStyle(color: Colors.black, fontSize: 11),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Confirm New Password Field
                    Padding(
                      padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                      child: TextFormField(
                        controller: _confirmPasswordController,
                        style: TextStyle(color: Colors.black),
                        obscureText: !_isConfirmPasswordVisible,
                        validator: (value) {
                          if (!_changePassword) return null;
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your new password';
                          }
                          if (value != _newPasswordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "Confirm New Password",
                          labelStyle: TextStyle(color: Colors.black),
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.black),
                          suffixIcon: GestureDetector(
                            onTap: () {
                              setState(() {
                                _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                              });
                            },
                            child: Icon(
                              _isConfirmPasswordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.black,
                            ),
                          ),
                          filled: true,
                          fillColor: Color(0xfff8f8f8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color:Colors.black),
                          ),
                          errorStyle: TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],

                  SizedBox(height: 10),

                  // Update Button
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: GestureDetector(
                      onTap: _isLoading ? null : _updateUserDetails,
                      child: Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: _isLoading ? Colors.grey : Color(0xFF5B67CA),
                        ),
                        child: Center(
                          child: _isLoading
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text(
                            "Update Details",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}