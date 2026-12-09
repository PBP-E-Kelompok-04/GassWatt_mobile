import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class DashboardHeader extends StatefulWidget {
  const DashboardHeader({super.key, this.compact = false});

  final bool compact;

  @override
  State<DashboardHeader> createState() => _DashboardHeaderState();
}

class _DashboardHeaderState extends State<DashboardHeader> {
  late final Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = context.read<AuthState>().fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    return FutureBuilder<Map<String, dynamic>>(
      future: _profileFuture,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final username =
            auth.username ?? profile?['username']?.toString() ?? 'Nama User';
        final pfp = profile?['pfp']?.toString();
        final avatarUrl = pfp == null || pfp.isEmpty
            ? null
            : Uri.parse(auth.apiBaseUrl).resolve(pfp).toString();
        final email =
            profile?['email']?.toString() ??
            (snapshot.hasError
                ? 'Gagal memuat profil'
                : snapshot.connectionState == ConnectionState.waiting
                ? 'Memuat profil...'
                : 'Email tidak tersedia');

        return _DashboardHeaderContent(
          username: username,
          email: email,
          avatarUrl: avatarUrl,
          compact: widget.compact,
          hasError: snapshot.hasError,
        );
      },
    );
  }
}

class _DashboardHeaderContent extends StatelessWidget {
  const _DashboardHeaderContent({
    required this.username,
    required this.email,
    required this.avatarUrl,
    required this.compact,
    required this.hasError,
  });

  final String username;
  final String email;
  final String? avatarUrl;
  final bool compact;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = this.avatarUrl;
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(compact ? 6 : 8),
                    decoration: const BoxDecoration(
                      color: Color(0xFF198754),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.eco_outlined,
                      color: Colors.white,
                      size: compact ? 20 : 22,
                    ),
                  ),
                  SizedBox(width: compact ? 7 : 10),
                  Text(
                    'GassWatt',
                    style: TextStyle(
                      fontSize: compact ? 16 : 20,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0E4D2D),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: compact ? 16 : 20,
                    backgroundColor: const Color(0xFFD8E1D9),
                    backgroundImage: avatarUrl == null
                        ? null
                        : NetworkImage(avatarUrl),
                    child: avatarUrl == null
                        ? Icon(
                            Icons.person,
                            color: const Color(0xFF198754),
                            size: compact ? 20 : 24,
                          )
                        : null,
                  ),
                  SizedBox(width: compact ? 6 : 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        username,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: compact ? 11 : 13,
                          color: const Color(0xFF0E4D2D),
                        ),
                      ),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: compact ? 9 : 11,
                          color: hasError ? Colors.red : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
