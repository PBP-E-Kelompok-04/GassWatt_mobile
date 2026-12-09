import 'package:flutter/material.dart';

const _green = Color(0xFF168B61);
const _darkGreen = Color(0xFF073F31);

AppBar appBar(String title) => AppBar(
  title: Text(
    title,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
  ),
  backgroundColor: _green,
  foregroundColor: Colors.white,
  elevation: 0,
);

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.userName,
    this.userEmail,
    this.onDark = false,
    this.onSignIn,
    this.onSignUp,
  });

  final String? userName;
  final String? userEmail;
  final bool onDark; // true kalau background gelap (halaman About)
  final VoidCallback? onSignIn;
  final VoidCallback? onSignUp;

  @override
  Widget build(BuildContext context) {
    final textColor = onDark ? Colors.white : _darkGreen;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _green,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'GassWatt',
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          if (userName != null) ...[
            const CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFFD8EFD1),
              child: Icon(Icons.person, color: _green),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName!,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (userEmail != null)
                  Text(
                    userEmail!,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ] else ...[
            _PillButton(label: 'Sign in', solid: false, onTap: onSignIn),
            const SizedBox(width: 8),
            _PillButton(label: 'Sign up', solid: true, onTap: onSignUp),
          ],
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.solid, this.onTap});

  final String label;
  final bool solid;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF1A8A5A);
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: solid ? green : Colors.white,
          border: Border.all(color: green, width: 1.5),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: solid ? Colors.white : green,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
