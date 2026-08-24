import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/theme_manager.dart';
import 'package:travel_app/models/user_model.dart';
import 'package:travel_app/services/user_service.dart';
import 'package:travel_app/views/my_trip/my_trip_packages_screen.dart';
import 'package:travel_app/views/saved/saved_screen.dart';
import 'package:travel_app/views/profile/hamburger_menu_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationEnabled = true;
  bool _emailNotificationEnabled = false;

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
      final user = await _userService.getUserProfile(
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
    final themeManager = ThemeManager();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      bottomNavigationBar: _bottomNavigation(),

      body: SafeArea(
        child: Column(
          children: [
            // ====================================================
            // HEADER
            // ====================================================

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 15,
              ),

              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

                children: [
                  // Profile image
                  CircleAvatar(
                    radius: 22,

                    backgroundImage:
                    (_userModel?.profileImage
                        .isNotEmpty ??
                        false)
                        ? NetworkImage(
                      _userModel!.profileImage,
                    )
                        : const AssetImage(
                      'assets/images/profile_64.jpg',
                    ),

                    backgroundColor:
                    colorScheme.surface,
                  ),

                  // Title
                  Text(
                    'Settings',

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  // Menu
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const HamburgerMenuScreen(),
                        ),
                      ).then(
                            (_) => _loadUserProfile(),
                      );
                    },

                    child: Container(
                      width: 40,
                      height: 40,

                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius:
                        BorderRadius.circular(12),

                        border: Border.all(
                          color:
                          theme.dividerColor,
                        ),
                      ),

                      child: Icon(
                        Icons.grid_view_rounded,
                        size: 20,
                        color:
                        colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 50,
            ),

            // ====================================================
            // SETTINGS OPTIONS
            // ====================================================

            Expanded(
              child: ListView(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 24,
                ),

                children: [
                  // Notification
                  _buildToggleRow(
                    'Notification',
                    _notificationEnabled,
                        (value) {
                      setState(() {
                        _notificationEnabled =
                            value;
                      });
                    },
                  ),

                  _buildDivider(),

                  // Dark Mode
                  _buildToggleRow(
                    'Dark Mode',
                    themeManager.isDarkMode,
                        (value) {
                      themeManager.toggleTheme(
                        value,
                      );

                      // Rebuild screen immediately
                      setState(() {});
                    },
                  ),

                  _buildDivider(),

                  // Email Notification
                  _buildToggleRow(
                    'Email Notification',
                    _emailNotificationEnabled,
                        (value) {
                      setState(() {
                        _emailNotificationEnabled =
                            value;
                      });
                    },
                  ),

                  _buildDivider(),

                  // About App
                  _buildArrowRow(
                    'About App',
                  ),

                  _buildDivider(),

                  // Share App
                  _buildArrowRow(
                    'Share App',
                  ),

                  _buildDivider(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TOGGLE ROW
  // ============================================================

  Widget _buildToggleRow(
      String title,
      bool value,
      ValueChanged<bool> onChanged,
      ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),

      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children: [
          Text(
            title,

            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),

          Switch.adaptive(
            value: value,

            onChanged: onChanged,

            activeThumbColor:
            AppColors.primaryBlue,

            activeTrackColor:
            AppColors.primaryBlue
                .withOpacity(0.3),

            inactiveThumbColor:
            theme.brightness ==
                Brightness.dark
                ? Colors.grey.shade400
                : Colors.grey.shade500,

            inactiveTrackColor:
            theme.brightness ==
                Brightness.dark
                ? Colors.grey.shade800
                : Colors.grey.shade300,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ARROW ROW
  // ============================================================

  Widget _buildArrowRow(
      String title,
      ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
      ),

      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children: [
          Text(
            title,

            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),

          Icon(
            Icons.chevron_right,
            color: colorScheme.onSurface
                .withOpacity(0.55),
            size: 20,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DIVIDER
  // ============================================================

  Widget _buildDivider() {
    return Divider(
      color: Theme.of(context)
          .dividerColor
          .withOpacity(0.7),

      thickness: 1,

      height: 1,
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  Widget _bottomNavigation() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final items = [
      [
        Icons.home_outlined,
        'Home',
      ],
      [
        Icons.luggage_outlined,
        'My Trip',
      ],
      [
        Icons.bookmark_border,
        'Saved',
      ],
      [
        Icons.settings_outlined,
        'Settings',
      ],
    ];

    return SafeArea(
      top: false,

      child: Container(
        height: 70,

        decoration: BoxDecoration(
          color:
          theme.scaffoldBackgroundColor,

          border: Border(
            top: BorderSide(
              color: theme.dividerColor,
            ),
          ),
        ),

        child: Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceAround,

          children:
          List.generate(
            items.length,
                (index) {
              final selected =
                  index == 3;

              return GestureDetector(
                onTap: () {
                  if (index == 0) {
                    Navigator.popUntil(
                      context,
                          (route) =>
                      route.isFirst,
                    );
                  }

                  else if (index == 1) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const MyTripPackagesScreen(),
                      ),
                    );
                  }

                  else if (index == 2) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const SavedScreen(),
                      ),
                    );
                  }
                },

                child: SizedBox(
                  width: 65,

                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [
                      Icon(
                        items[index][0]
                        as IconData,

                        size: 21,

                        color: selected
                            ? AppColors
                            .primaryBlue
                            : colorScheme
                            .onSurface
                            .withOpacity(
                          0.45,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        items[index][1]
                        as String,

                        style: TextStyle(
                          fontSize: 9,

                          color: selected
                              ? AppColors
                              .primaryBlue
                              : colorScheme
                              .onSurface
                              .withOpacity(
                            0.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}