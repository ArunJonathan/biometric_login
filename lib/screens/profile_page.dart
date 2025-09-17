import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // User details
  String username = '';
  String email = '';
  String gender = '';
  String department = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Load user details from SharedPreferences
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? 'User';
      email = prefs.getString('email') ?? 'N/A';
      gender = prefs.getString('gender') ?? 'N/A';
      department = prefs.getString('department') ?? 'N/A';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.asset('assets/logo.jpeg', height: 100)),
            const SizedBox(height: 30),

            _buildProfileRow('Username', username),
            const SizedBox(height: 10),

            _buildProfileRow('Email', email),
            const SizedBox(height: 10),

            _buildProfileRow('Gender', gender),
            const SizedBox(height: 10),

            _buildProfileRow('Department', department),
          ],
        ),
      ),
    );
  }

  // Helper method to style each profile field row
  Widget _buildProfileRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
