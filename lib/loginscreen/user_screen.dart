import 'package:flutter/material.dart';
import '../Database/database_file.dart';
import '../Hivedatabase/home_screen.dart';

class UsernameCreationScreen extends StatefulWidget {
  final String email;
  final String fullName;

  const UsernameCreationScreen({
    super.key,
    required this.email,
    required this.fullName,
  });

  @override
  State<UsernameCreationScreen> createState() => _UsernameCreationScreenState();
}

class _UsernameCreationScreenState extends State<UsernameCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  bool _isLoading = false;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _createUsername() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Check if username already exists
      bool usernameExists = await _dbHelper.usernameExists(
        _usernameController.text.trim(),
      );

      if (usernameExists) {
        _showSnackBar('Username already exists! Please choose another.', Colors.red);
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Update user with username
      bool success = await _dbHelper.updateUsername(
        widget.email,
        _usernameController.text.trim(),
      );

      if (success) {
        _showSnackBar('Username created successfully!', Colors.green);

        // Wait a moment for the success message to show
        await Future.delayed(Duration(seconds: 1));

        // Get updated user data
        Map<String, dynamic>? userData = await _dbHelper.getUser(widget.email);

        // Navigate to home screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              userName: widget.fullName,
              userData: userData ?? {},
            ),
          ),
        );
      } else {
        _showSnackBar('Failed to create username. Please try again.', Colors.red);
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
                  SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Create Your Username",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Choose a unique username that others can use to find you.",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40),
                  // Username Field
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: TextFormField(
                      cursorColor: Colors.black,
                      controller: _usernameController,
                      style: TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a username';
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
                      },
                      decoration: InputDecoration(
                        labelText: "Username",
                        labelStyle: TextStyle(color: Colors.black, ),
                        prefixIcon: Icon(Icons.alternate_email, color: Color(0xFF6dbefe)),
                        filled: true,
                        fillColor: Color(0xfff8f8f8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        errorStyle: TextStyle(color: Colors.red),
                        helperText: "3-20 characters, letters, numbers, and underscore only",
                        helperStyle: TextStyle(color: Colors.black, fontSize: 12),
                      ),
                    ),
                  ),
                  SizedBox(height: 40),
                  // Create Username Button
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: GestureDetector(
                      onTap: _isLoading ? null : _createUsername,
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          color: _isLoading ? Colors.grey : Color(0xFF6dbefe),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: _isLoading
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text(
                            "Create Username",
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
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: Text(
                      "Hello ${widget.fullName}! You're almost done. Just create a username and you'll be ready to go.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}