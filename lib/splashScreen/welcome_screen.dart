import 'package:flutter/material.dart';
import '../loginscreen/login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Softer dark background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                "assets/img/logo.png",
                width: 302, // Slightly larger for better presence
                height: 305,
              ),

              SizedBox(height: 10),

              // App Name
              Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Image.asset(
                  "assets/img/logo1.png",
                  width: 139, // Slightly larger
                  height: 54,
                ),
              ),
              SizedBox(height: 20),

              // Description
              Text(
                "Stay organized and make every day productive. Plan, track, and achieve your daily goals with ease",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black, // Consistent secondary text color
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 60),

              // Get Started Button
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Color(0xFF5B67CA), // Grey color that matches your HomeScreen
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "Get Started",
                      style: TextStyle(
                        color: Color(0xffffffff),
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                    ),
                  ),
                )
              ),
              SizedBox(height: 20),

              // Optional: Add a subtle decorative element
              Container(
                width: 100,
                height: 4,
                decoration: BoxDecoration(
                  color: Color(0xff6C63FF).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}