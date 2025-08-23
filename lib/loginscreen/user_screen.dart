import 'package:flutter/material.dart';
import '../Database/database_file.dart';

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
  bool _hasExistingUsername = false;
  String _currentUsername = '';

  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _checkExistingUsername();
  }

  Future<void> _checkExistingUsername() async {
    try {
      Map<String, dynamic>? userData = await _dbHelper.getUser(widget.email);
      if (userData != null && userData['username'] != null) {
        setState(() {
          _hasExistingUsername = true;
          _currentUsername = userData['username'];
          _usernameController.text = _currentUsername;
        });
      }
    } catch (e) {
      print('Error checking existing username: $e');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _createOrUpdateUsername() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String newUsername = _usernameController.text.trim();

      // Check if username already exists (but not the current user's username)
      bool usernameExists = await _dbHelper.usernameExists(newUsername);

      if (usernameExists && newUsername != _currentUsername) {
        _showSnackBar('Username already exists! Please choose another.', Colors.red);
        setState(() {
          _isLoading = false;
        });
        return;
      }

      bool success;
      if (_hasExistingUsername) {
        // Update existing username
        success = await _dbHelper.updateUsernameByIdentifier(widget.email, newUsername);
      } else {
        // Create new username
        success = await _dbHelper.updateUsername(widget.email, newUsername);
      }

      if (success) {
        String message = _hasExistingUsername ? 'Username updated successfully!' : 'Username created successfully!';
        _showSnackBar(message, Colors.green);

        // Wait a moment for the success message to show
        await Future.delayed(Duration(seconds: 1));

        // Go back to previous screen
        Navigator.pop(context);
      } else {
        String errorMessage = _hasExistingUsername ? 'Failed to update username. Please try again.' : 'Failed to create username. Please try again.';
        _showSnackBar(errorMessage, Colors.red);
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
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F7FA),
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _hasExistingUsername ? "Update Your Username" : "Create Your Username",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          _hasExistingUsername
                              ? "Change your username to something new and unique."
                              : "Choose a unique username that others can use to find you.",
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
                  // Current Username Display (if exists)
                  if (_hasExistingUsername)
                    Padding(
                      padding: const EdgeInsets.only(left: 15.0, right: 15.0, bottom: 20),
                      child: Container(
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue.shade600),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Current Username",
                                    style: TextStyle(
                                      color: Colors.blue.shade600,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    _currentUsername,
                                    style: TextStyle(
                                      color: Colors.blue.shade800,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                        labelText: _hasExistingUsername ? "New Username" : "Username",
                        labelStyle: TextStyle(color: Colors.black),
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
                  // Create/Update Username Button
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: GestureDetector(
                      onTap: _isLoading ? null : _createOrUpdateUsername,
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
                            _hasExistingUsername ? "Update Username" : "Create Username",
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
                      _hasExistingUsername
                          ? "You can change your username anytime from the settings."
                          : "Hello ${widget.fullName}! Creating a username is optional but recommended for easier account access.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  if (!_hasExistingUsername) ...[
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Skip for now",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}