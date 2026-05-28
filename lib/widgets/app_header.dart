import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget {
  final double horizontalPadding;
  final bool canPop;

  const AppHeader({
    super.key,
    required this.horizontalPadding,
    this.canPop = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 12.0,
      ),
      child: Row(
        children: [
          if (canPop)
            GestureDetector(
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: const Icon(
                Icons.arrow_back,
                color: Color(0xFF1A1A1A),
                size: 24,
              ),
            ),
          if (canPop) const SizedBox(width: 12),
          const Text(
            'CINEFRAME',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
