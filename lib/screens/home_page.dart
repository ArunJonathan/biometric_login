import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/secure_storage_service.dart';
import 'course_modules_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String username = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? 'User';
    });
  }

  Future<void> _logout(BuildContext context) async {
    try {
      // DON'T sign out from Firebase - keep session for biometric login
      // Only clear local UI state if needed
      
      debugPrint('Logout: Navigating to login, Firebase session preserved for biometric');

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.green,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome $username',
                style: const TextStyle(fontSize: 14, color: Colors.white),
              ),
              const Text(
                'DgMentor',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.person, color: Colors.white),
              onPressed: () {
                Navigator.pushNamed(context, '/profile');
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () async => _logout(context),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: Image.asset('assets/logo.jpeg', height: 100)),
            const SizedBox(height: 24),

            // Search box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search),
                  hintText: 'Search Courses...',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Courses section
            const Text(
              'COURSES',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildCard('Finclusion', 'assets/finclusion.jpg'),
                const SizedBox(width: 12),
                _buildCard('E Business', 'assets/ebusiness.png'),
              ],
            ),
            const SizedBox(height: 24),

            // Playbooks section
            const Text(
              'PLAYBOOKS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildCard('Reading', ''),
                const SizedBox(width: 12),
                _buildCard('Social', ''),
              ],
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.email), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: ''),
          ],
          onTap: (index) {
            switch (index) {
              case 0:
                Navigator.pushReplacementNamed(context, '/home');
                break;
              case 1:
                Navigator.pushNamed(context, '/messages');
                break;
              case 2:
                Navigator.pushNamed(context, '/email');
                break;
              case 3:
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Playbook screen coming soon')),
                );
                break;
              case 4:
                Navigator.pushNamed(context, '/notifications');
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildCard(String title, String imagePath) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (title == 'Finclusion' || title == 'E Business') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ModulesPage(courseTitle: title),
              ),
            );
          }
        },
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Expanded(
                child: imagePath.isNotEmpty
                    ? Image.asset(imagePath, fit: BoxFit.contain)
                    : const Icon(Icons.image, size: 60, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}