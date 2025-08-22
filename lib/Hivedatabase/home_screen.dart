import 'package:flutter/material.dart';
import '../loginscreen/Change_password_screen.dart';
import '../loginscreen/login_screen.dart';
import 'add_task.dart';
import 'database_helper.dart';
import 'task_list_screen.dart';
// Add this import

class HomeScreen extends StatefulWidget {
  final String userName;
  final Map<String, dynamic>? userData; // Optional: for additional user data

  const HomeScreen({
    Key? key,
    required this.userName,
    this.userData,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;
  late String displayName;

  @override
  void initState() {
    super.initState();
    _initializeDisplayName();
    _initializeApp();
  }

  void _initializeDisplayName() {
    // Extract first name if it's a full name, otherwise use the whole name
    displayName = widget.userName;
    if (displayName.contains(' ')) {
      displayName = displayName.split(' ')[0]; // Get first name only
    }
  }

  Future<void> _initializeApp() async {
    try {
      await DatabaseHelper.initializeDatabase();
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error initializing database: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(
        onTaskAdded: () => setState(() {}),
      ),
    );
  }

  void _navigateToTaskList(String category, String categoryTitle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskListScreen(
          category: category,
          categoryTitle: categoryTitle,
          onTaskUpdated: () => setState(() {}),
        ),
      ),
    );
  }

  void _showUserMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFF4A5568),
                    child: Text(
                      displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    widget.userName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  SizedBox(height: 20),
                  ListTile(
                    leading: Icon(Icons.lock_outline, color: Color(0xFF4A5568)),
                    title: Text('Change Password'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangePasswordScreen(
                            userIdentifier: widget.userName,
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.logout, color: Colors.red),
                    title: Text('Logout', style: TextStyle(color: Colors.red)),
                    onTap: () {
                      Navigator.pop(context);
                      _showLogoutConfirmation();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                    (route) => false, // Clear all routes
              );
            },
            child: Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 30),
              _buildTaskTitle(),
              SizedBox(height: 20),
              _buildTaskGrid(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: Color(0xFF4299E1),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, $displayName',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            Text(
              "Let's make this day productive",
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF718096),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: _showUserMenu,
          child: CircleAvatar(
            radius: 25,
            backgroundColor: Color(0xFF4A5568),
            child: Text(
              displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskTitle() {
    return Text(
      'My Task',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2D3748),
      ),
    );
  }

  Widget _buildTaskGrid() {
    return Expanded(
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.85,
        children: [
          _buildTaskContainer(
            title: 'Completed',
            count: '${DatabaseHelper.getTaskCountByCategory('completed')} Task',
            color: Color(0xFF63B3ED),
            icon: Icons.monitor,
            onTap: () => _navigateToTaskList('completed', 'Completed Tasks'),
          ),
          _buildTaskContainer(
            title: 'Pending',
            count: '${DatabaseHelper.getTaskCountByCategory('pending')} Task',
            color: Color(0xFF9F7AEA),
            icon: Icons.access_time,
            onTap: () => _navigateToTaskList('pending', 'Pending Tasks'),
          ),
          _buildTaskContainer(
            title: 'Cancelled',
            count: '${DatabaseHelper.getTaskCountByCategory('cancelled')} Task',
            color: Color(0xFFFC8181),
            icon: Icons.cancel,
            onTap: () => _navigateToTaskList('cancelled', 'Cancelled Tasks'),
          ),
          _buildTaskContainer(
            title: 'On Going',
            count: '${DatabaseHelper.getTaskCountByCategory('ongoing')} Task',
            color: Color(0xFF68D391),
            icon: Icons.credit_card,
            onTap: () => _navigateToTaskList('ongoing', 'On Going Tasks'),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskContainer({
    required String title,
    required String count,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
              Spacer(),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                count,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}