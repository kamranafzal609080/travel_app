import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/user_model.dart';
import 'package:travel_app/services/user_service.dart';
import 'package:travel_app/widgets/primary_button.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final UserService _userService = UserService();
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  
  UserModel? _userModel;
  bool _isLoading = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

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
          if (user != null) {
            _nameController.text = user.name;
            _phoneController.text = user.phone;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_userModel == null) return;

    setState(() => _isLoading = true);

    try {
      await _userService.updateNameAndPhone(
        _userModel!.uid,
        _nameController.text.trim(),
        _phoneController.text.trim(),
      );
      
      await _loadUserProfile();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: $e')),
        );
      }
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (_userModel == null) return;

    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image == null) return;

      setState(() => _isLoading = true);

      final String downloadUrl = await _userService.uploadProfileImage(
        _userModel!.uid,
        File(image.path),
      );

      setState(() {
        _userModel = _userModel!.copyWith(profileImage: downloadUrl);
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.blackText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: AppColors.blackText,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  // Large circular profile image
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFFF6E5),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.orangeAccent, width: 2),
                              image: DecorationImage(
                                image: (_userModel?.profileImage.isNotEmpty ?? false)
                                    ? NetworkImage(_userModel!.profileImage) as ImageProvider
                                    : const AssetImage('assets/images/profile_64.jpg'),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 5,
                          right: 5,
                          child: GestureDetector(
                            onTap: _pickAndUploadImage,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.orangeAccent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, color: Colors.white, size: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Fields
                  _profileField(
                    context: context,
                    label: 'Name',
                    controller: _nameController,
                    icon: Icons.person_outline,
                  ),
                  _profileField(
                    context: context,
                    label: 'Email',
                    value: _userModel?.email ?? '',
                    icon: Icons.mail_outline,
                    readOnly: true,
                  ),
                  _profileField(
                    context: context,
                    label: 'Phone Number',
                    controller: _phoneController,
                    icon: Icons.phone_outlined,
                  ),

                  const SizedBox(height: 50),

                  // Update Button
                  PrimaryButton(
                    text: 'Update',
                    onPressed: _updateProfile,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _profileField({
    required BuildContext context,
    required String label,
    String? value,
    TextEditingController? controller,
    required IconData icon,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackText,
                ),
              ),
              if (!readOnly)
                const Icon(
                  Icons.edit,
                  color: AppColors.orangeAccent,
                  size: 16,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: AppColors.greyBorder, width: 1),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.secondaryGrey, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: controller != null
                      ? TextField(
                          controller: controller,
                          readOnly: readOnly,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackText,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        )
                      : Text(
                          value ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackText,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
