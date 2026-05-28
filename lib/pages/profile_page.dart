// profile_page.dart
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color black = Color(0xFF1A1A1A);
  static const Color darkGray = Color(0xFF333333);
  static const Color mediumGray = Color(0xFF666666);
  static const Color lightGray = Color(0xFFE0E0E0);
  static const Color bgGray = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGray,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final mobile = constraints.maxWidth < 600;
          final desktop = constraints.maxWidth >= 900;
          final pad = mobile ? 20.0 : 32.0;
          final imgSize = mobile ? 180.0 : 200.0;

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: pad, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: desktop ? 420 : (mobile ? constraints.maxWidth : 480)),
                child: Container(
                  padding: EdgeInsets.fromLTRB(mobile ? 24 : 32, mobile ? 36 : 44, mobile ? 24 : 32, mobile ? 32 : 36),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: desktop ? 0.08 : 0.05), blurRadius: desktop ? 30 : 20, offset: const Offset(0, 4))]),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Welcome to', style: TextStyle(fontSize: 15, color: mediumGray, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 4),
                    Text('Praktikum PAB 2023', style: TextStyle(fontSize: mobile ? 20 : 22, fontWeight: FontWeight.w600, color: black, letterSpacing: 0.3)),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: lightGray, borderRadius: BorderRadius.circular(20)),
                      child: const Text('1462300064', style: TextStyle(fontSize: 14, color: darkGray, letterSpacing: 1.2, fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                    SizedBox(height: mobile ? 28 : 32),
                    Container(
                      width: imgSize, height: imgSize,
                      decoration: const BoxDecoration(color: bgGray, shape: BoxShape.circle),
                      child: ClipOval(child: Padding(padding: const EdgeInsets.all(16),
                        child: Image.asset('assets/images/student.jpeg', fit: BoxFit.contain,
                          errorBuilder: (_, e, s) => const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.image_outlined, size: 48, color: darkGray),
                            SizedBox(height: 8),
                            Text('Letakkan gambar di\nassets/images/student.png', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: mediumGray)),
                          ]))),
                      )),
                    ),
                    SizedBox(height: mobile ? 24 : 28),
                    Text('Rafian Nanda Putra', style: TextStyle(fontSize: mobile ? 22 : 24, fontWeight: FontWeight.w600, color: black)),
                    SizedBox(height: mobile ? 24 : 28),
                    SizedBox(
                      width: double.infinity, height: 48,
                      child: ElevatedButton(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tombol Masuk ditekan!'), behavior: SnackBarBehavior.floating)),
                        style: ElevatedButton.styleFrom(backgroundColor: black, foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 2),
                        child: const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    SizedBox(height: mobile ? 32 : 36),
                  ]),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
