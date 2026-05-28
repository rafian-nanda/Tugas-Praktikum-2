import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/movie_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 2; // Profile tab selected

  final List<Widget> _pages = const [
    HomePage(),
    MoviePage(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF1A1A1A),
        unselectedItemColor: const Color(0xFF666666),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.movie),
            label: 'Movie',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color black = Color(0xFF1A1A1A);
    const Color darkGray = Color(0xFF333333);
    const Color mediumGray = Color(0xFF666666);
    const Color lightGray = Color(0xFFE0E0E0);
    const Color bgGray = Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bgGray,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Container(
              padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Welcome to',
                    style: TextStyle(fontSize: 15, color: mediumGray, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Praktikum PAB 2026',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: black, letterSpacing: 0.3),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: lightGray,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '1462300064',
                      style: TextStyle(fontSize: 14, color: darkGray, letterSpacing: 1.2, fontFeatures: [FontFeature.tabularFigures()]),
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Avatar
                  Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      color: bgGray,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: darkGray,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Rafian Nanda Putra',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: black),
                  ),
                  const SizedBox(height: 24),
                  // Info items
                  _ProfileInfoItem(icon: Icons.person_pin_outlined, text: 'NBI 1462300064'),
                  const Divider(height: 1, color: lightGray),
                  _ProfileInfoItem(icon: Icons.school_outlined, text: 'PAB 2026'),
                  const Divider(height: 1, color: lightGray),
                  _ProfileInfoItem(icon: Icons.email_outlined, text: 'pab2023@gmail.com'),
                  const Divider(height: 1, color: lightGray),
                  _ProfileInfoItem(icon: Icons.location_on_outlined, text: 'Surabaya'),
                  const SizedBox(height: 28),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tombol Masuk ditekan!'), behavior: SnackBarBehavior.floating),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                      child: const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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

class _ProfileInfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ProfileInfoItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    const Color darkGray = Color(0xFF333333);
    const Color mediumGray = Color(0xFF666666);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Icon(icon, color: mediumGray, size: 22),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: darkGray,
            ),
          ),
        ],
      ),
    );
  }
}
