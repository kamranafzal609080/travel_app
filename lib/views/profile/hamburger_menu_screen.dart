import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/views/auth/sign_in_screen.dart';
import 'package:travel_app/services/auth_service.dart';
import 'package:travel_app/services/user_service.dart';
import 'package:travel_app/models/user_model.dart';
import 'my_profile_screen.dart';

class HamburgerMenuScreen extends StatefulWidget {
  const HamburgerMenuScreen({super.key});

  @override
  State<HamburgerMenuScreen> createState() => _HamburgerMenuScreenState();
}

class _HamburgerMenuScreenState extends State<HamburgerMenuScreen> {
  static const Color kBackgroundBlue = Color(0xFF008EFC);
  final UserService _userService = UserService();
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  UserModel? _userModel;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    if (_currentUser == null) return;
    try {
      final user = await _userService.getUserProfile(_currentUser.uid);
      if (mounted) {
        setState(() {
          _userModel = user;
        });
      }
    } catch (e) {
      // Silently fail or log
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final double scale = size.width / 375.0;

    return Scaffold(
      backgroundColor: kBackgroundBlue,
      body: SafeArea(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Decorative phone previews stack - right side, behind content
            Positioned(
              top: 140 * scale,
              right: -48 * scale,
              child: SizedBox(
                width: 160 * scale,
                child: Image.asset(
                  'assets/images/hamburger_menu.jpg',
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),
            ),

            // Main content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12 * scale),

                  // Profile section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16 * scale),
                        child: (_userModel?.profileImage.isNotEmpty ?? false)
                            ? Image.network(
                                _userModel!.profileImage,
                                width: 60 * scale,
                                height: 60 * scale,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                'assets/images/profile_64.jpg',
                                width: 60 * scale,
                                height: 60 * scale,
                                fit: BoxFit.cover,
                              ),
                      ),
                      SizedBox(width: 14 * scale),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _userModel?.name ?? _currentUser?.displayName ?? 'User',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17 * scale,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4 * scale),
                          Text(
                            _userModel?.email ?? _currentUser?.email ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12.5 * scale,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: 48 * scale),

                  // Menu items
                  _MenuItem(
                    icon: Icons.person_outline,
                    label: 'My Profile',
                    scale: scale,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyProfileScreen(),
                        ),
                      ).then((_) => _loadUserProfile());
                    },
                  ),
                  _MenuItem(
                    icon: Icons.notifications_none,
                    label: 'Notification',
                    scale: scale,
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.map_outlined,
                    label: 'My Recent Trips',
                    scale: scale,
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.location_on_outlined,
                    label: 'Added Address',
                    scale: scale,
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'My wallet',
                    scale: scale,
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.people_outline,
                    label: 'Invite Friends',
                    scale: scale,
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.help_outline,
                    label: 'Help & Support',
                    scale: scale,
                    onTap: () {},
                  ),

                  const Spacer(),

                  // Sign Out
                  Padding(
                    padding: EdgeInsets.only(bottom: 32 * scale),
                    child: InkWell(
                      onTap: () async {
                        await AuthService().signOut();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const SignInScreen()),
                            (route) => false,
                          );
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.logout,
                            color: Colors.white,
                            size: 22 * scale,
                          ),
                          SizedBox(width: 14 * scale),
                          Text(
                            'Sign Out',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15 * scale,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final double scale;
  final VoidCallback onTap;

  const _MenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12 * scale),
        child: Row(
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 22 * scale,
            ),
            SizedBox(width: 16 * scale),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15 * scale,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
