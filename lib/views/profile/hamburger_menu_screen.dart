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
  State<HamburgerMenuScreen> createState() =>
      _HamburgerMenuScreenState();
}

class _HamburgerMenuScreenState
    extends State<HamburgerMenuScreen> {
  static const Color kBackgroundBlue =
  Color(0xFF0797F5);

  final UserService _userService =
  UserService();

  final User? _currentUser =
      FirebaseAuth.instance.currentUser;

  UserModel? _userModel;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    if (_currentUser == null) return;

    try {
      final user =
      await _userService.getUserProfile(
        _currentUser.uid,
      );

      if (mounted) {
        setState(() {
          _userModel = user;
        });
      }
    } catch (e) {
      // Silently fail
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final scale = size.width / 375.0;

    return Scaffold(
      backgroundColor: kBackgroundBlue,

      body: SafeArea(
        child: ClipRect(
          child: Stack(
            children: [
              // ==================================================
              // RIGHT SIDE DECORATIVE PHONE PREVIEW
              // ==================================================

              Positioned(
                top: 115 * scale,
                right: -75 * scale,

                child: SizedBox(
                  width: 220 * scale,

                  child: Transform.rotate(
                    angle: -0.07,

                    child: Image.asset(
                      'assets/images/hamburger_menu.jpg',

                      width: 220 * scale,

                      fit: BoxFit.contain,
                      alignment:
                      Alignment.topRight,
                    ),
                  ),
                ),
              ),

              // ==================================================
              // MAIN MENU
              // ==================================================

              Padding(
                padding: EdgeInsets.only(
                  left: 24 * scale,
                  right: 24 * scale,
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    // ==================================================
                    // TOP PROFILE
                    // ==================================================

                    SizedBox(
                      height: 38 * scale,
                    ),

                    Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.center,

                      children: [
                        // Profile image
                        ClipRRect(
                          borderRadius:
                          BorderRadius.circular(
                            10 * scale,
                          ),

                          child:
                          (_userModel
                              ?.profileImage
                              .isNotEmpty ??
                              false)
                              ? Image.network(
                            _userModel!
                                .profileImage,

                            width:
                            42 * scale,

                            height:
                            42 * scale,

                            fit:
                            BoxFit.cover,

                            errorBuilder:
                                (
                                context,
                                error,
                                stackTrace,
                                ) {
                              return Image
                                  .asset(
                                'assets/images/profile_64.jpg',

                                width:
                                42 *
                                    scale,

                                height:
                                42 *
                                    scale,

                                fit:
                                BoxFit.cover,
                              );
                            },
                          )
                              : Image.asset(
                            'assets/images/profile_64.jpg',

                            width:
                            42 * scale,

                            height:
                            42 * scale,

                            fit:
                            BoxFit.cover,
                          ),
                        ),

                        SizedBox(
                          width: 12 * scale,
                        ),

                        // Name + Email
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [
                            Text(
                              _userModel?.name ??
                                  _currentUser
                                      ?.displayName ??
                                  'User',

                              maxLines: 1,

                              overflow:
                              TextOverflow.ellipsis,

                              style: TextStyle(
                                color:
                                Colors.white,

                                fontSize:
                                14 * scale,

                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),

                            SizedBox(
                              height: 4 * scale,
                            ),

                            Text(
                              _userModel?.email ??
                                  _currentUser
                                      ?.email ??
                                  '',

                              maxLines: 1,

                              overflow:
                              TextOverflow.ellipsis,

                              style: TextStyle(
                                color: Colors.white
                                    .withOpacity(
                                  0.75,
                                ),

                                fontSize:
                                10 * scale,

                                fontWeight:
                                FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // ==================================================
                    // MENU
                    // ==================================================

                    SizedBox(
                      height: 48 * scale,
                    ),

                    _MenuItem(
                      icon:
                      Icons.person_outline,
                      label: 'My Profile',
                      scale: scale,

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const MyProfileScreen(),
                          ),
                        ).then(
                              (_) =>
                              _loadUserProfile(),
                        );
                      },
                    ),

                    _MenuItem(
                      icon:
                      Icons.notifications_none,
                      label: 'Notification',
                      scale: scale,
                      onTap: () {},
                    ),

                    _MenuItem(
                      icon:
                      Icons.map_outlined,
                      label: 'My Recent Trips',
                      scale: scale,
                      onTap: () {},
                    ),

                    _MenuItem(
                      icon:
                      Icons.location_on_outlined,
                      label: 'Added Address',
                      scale: scale,
                      onTap: () {},
                    ),

                    _MenuItem(
                      icon:
                      Icons.account_balance_wallet_outlined,
                      label: 'My wallet',
                      scale: scale,
                      onTap: () {},
                    ),

                    _MenuItem(
                      icon:
                      Icons.people_outline,
                      label: 'Invite Friends',
                      scale: scale,
                      onTap: () {},
                    ),

                    _MenuItem(
                      icon:
                      Icons.help_outline,
                      label: 'Help & Support',
                      scale: scale,
                      onTap: () {},
                    ),

                    const Spacer(),

                    // ==================================================
                    // SIGN OUT
                    // ==================================================

                    Padding(
                      padding:
                      EdgeInsets.only(
                        bottom: 34 * scale,
                      ),

                      child: InkWell(
                        borderRadius:
                        BorderRadius.circular(
                          8,
                        ),

                        onTap: () async {
                          await AuthService()
                              .signOut();

                          if (context.mounted) {
                            Navigator
                                .pushAndRemoveUntil(
                              context,

                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                const SignInScreen(),
                              ),

                                  (route) =>
                              false,
                            );
                          }
                        },

                        child: Padding(
                          padding:
                          EdgeInsets.symmetric(
                            vertical:
                            6 * scale,
                          ),

                          child: Row(
                            mainAxisSize:
                            MainAxisSize.min,

                            children: [
                              Icon(
                                Icons.logout,
                                color:
                                Colors.white,
                                size:
                                20 * scale,
                              ),

                              SizedBox(
                                width:
                                14 * scale,
                              ),

                              Text(
                                'Sign Out',

                                style:
                                TextStyle(
                                  color:
                                  Colors.white,

                                  fontSize:
                                  13 * scale,

                                  fontWeight:
                                  FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// MENU ITEM
// ================================================================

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

      borderRadius:
      BorderRadius.circular(8),

      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 8.5 * scale,
        ),

        child: Row(
          children: [
            // Icon
            SizedBox(
              width: 24 * scale,

              child: Icon(
                icon,

                color:
                Colors.white,

                size:
                18 * scale,
              ),
            ),

            SizedBox(
              width: 12 * scale,
            ),

            // Text
            Text(
              label,

              style: TextStyle(
                color:
                Colors.white,

                fontSize:
                11.5 * scale,

                fontWeight:
                FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}