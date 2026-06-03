import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import 'auth_start_page.dart';
import 'camera_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color buttonBlue = Color(0xFF315DBB);
  static const Color textBlue = Color(0xFF17345F);
  static const Color borderBlue = Color(0xFF2F67D6);
  static const Color errorRed = Color(0xFFFF4D4D);
  static const Color softGrey = Color(0xFFE7E9EF);
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _phoneRegex = RegExp(r'^[0-9+\-\s]{8,18}$');

  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final phoneC = TextEditingController();
  final passwordC = TextEditingController(text: '********');

  String savedName = 'Jane';
  String savedEmail = 'jane123@gmail.com';
  String savedPhone = '0821-3456-7890';
  String? savedAvatarPath;

  String? nameError;
  String? emailError;
  String? phoneError;
  String? passwordError;

  bool isEditing = false;
  bool hasCustomAvatar = false;
  bool logoutLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfileFromSession();
    _syncControllers();
    _refreshProfileFromBackend();

    nameC.addListener(_handleNameChanged);
    emailC.addListener(_handleEmailChanged);
    phoneC.addListener(_handlePhoneChanged);
    passwordC.addListener(_handlePasswordChanged);
  }

  Future<void> _refreshProfileFromBackend() async {
    try {
      final userData = await AuthService.getProfile();

      // Ambil profile_photo dari response
      String? profilePhoto = userData['profile_photo'] as String?;

      // Buat URL sendiri jika tidak ada profile_photo_url
      String? photoUrl;
      if (profilePhoto != null && profilePhoto.isNotEmpty) {
        photoUrl = '${AuthService.baseUrl}/storage/$profilePhoto';
      }

      setState(() {
        savedName = userData['name'] ?? savedName;
        savedEmail = userData['email'] ?? savedEmail;
        savedPhone = userData['phone'] ?? savedPhone;

        if (photoUrl != null && photoUrl.isNotEmpty) {
          savedAvatarPath = photoUrl;
          hasCustomAvatar = true;
        }
        // JANGAN set hasCustomAvatar = false jika tidak ada foto

        _syncControllers();
      });
    } catch (e) {
      print('Error refreshing profile: $e');
    }
  }

  void _loadProfileFromSession() {
    final user = AuthService.currentSession?.user;
    if (user == null) return;

    savedName = user['name']?.toString() ?? 'Jane';
    savedEmail = user['email']?.toString() ?? 'jane123@gmail.com';
    savedPhone = user['phone']?.toString() ?? '';

    // Gunakan profile_photo_url yang sudah disediakan backend
    final photoUrl = user['profile_photo_url'] as String?;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      savedAvatarPath = photoUrl;
      hasCustomAvatar = true;
    } else {
      savedAvatarPath = null;
      hasCustomAvatar = false;
    }
  }

  String _readUserValue(
    Map<String, dynamic> user,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = user[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return fallback;
  }

  void _syncControllers() {
    nameC.text = savedName;
    emailC.text = savedEmail;
    phoneC.text = savedPhone;
    passwordC.text = '********';
  }

  void _handleNameChanged() {
    if (nameError == null) return;
    setState(() {
      nameError = nameC.text.trim().isEmpty ? 'Name is required' : null;
    });
  }

  void _handleEmailChanged() {
    if (emailError == null) return;
    setState(() {
      emailError = _validateEmail(emailC.text.trim());
    });
  }

  void _handlePhoneChanged() {
    if (phoneError == null) return;
    setState(() {
      phoneError = _validatePhone(phoneC.text.trim());
    });
  }

  void _handlePasswordChanged() {
    if (passwordError == null) return;
    setState(() {
      passwordError = _validatePassword(passwordC.text);
    });
  }

  String? _validateEmail(String email) {
    if (email.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(email)) {
      return 'Please provide a valid email address';
    }
    return null;
  }

  String? _validatePhone(String phone) {
    if (phone.isEmpty) return 'Phone number is required';
    if (!_phoneRegex.hasMatch(phone)) return 'Phone number is invalid';
    return null;
  }

  String? _validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password != '********' && password.length < 6) {
      return 'Password minimum 6 characters';
    }
    return null;
  }

  bool _validateFields() {
    setState(() {
      nameError = nameC.text.trim().isEmpty ? 'Name is required' : null;
      emailError = _validateEmail(emailC.text.trim());
      phoneError = _validatePhone(phoneC.text.trim());
      passwordError = _validatePassword(passwordC.text);
    });
    return nameError == null &&
        emailError == null &&
        phoneError == null &&
        passwordError == null;
  }

  Future<void> _saveChanges() async {
    FocusScope.of(context).unfocus();
    if (!_validateFields()) return;

    final confirmed = await _showSaveConfirmation();
    if (confirmed != true || !mounted) return;

    setState(() {
      logoutLoading = true;
    });

    try {
      // Panggil API update profile
      final updatedUser = await AuthService.updateProfile(
        name: nameC.text.trim(),
        email: emailC.text.trim(),
        phone: phoneC.text.trim(),
      );

      // Update local data dengan response dari server
      savedName = updatedUser['name'] ?? savedName;
      savedEmail = updatedUser['email'] ?? savedEmail;
      savedPhone = updatedUser['phone'] ?? savedPhone;

      final photoUrl = updatedUser['profile_photo_url'] as String?;
      if (photoUrl != null && photoUrl.isNotEmpty) {
        savedAvatarPath = photoUrl;
        hasCustomAvatar = true;
      }

      setState(() {
        isEditing = false;
        _syncControllers();
        logoutLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Profile updated successfully',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            backgroundColor: Color(0xFF39C777),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        logoutLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to update profile: ${e.toString()}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<bool?> _showSaveConfirmation() {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.08),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 260,
                padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      offset: const Offset(0, 12),
                      blurRadius: 22,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Confirm save changes?',
                      style: TextStyle(
                        color: textBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Color(0xFF70ED7A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        child: const Text(
                          'SAVE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    if (logoutLoading) return;
    setState(() => logoutLoading = true);

    try {
      await AuthService.logout();
    } catch (_) {
      AuthService.currentSession = null;
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthStartPage()),
      (route) => false,
    );
  }

  void _enterEditMode() {
    setState(() {
      isEditing = true;
      nameError = null;
      emailError = null;
      phoneError = null;
      passwordError = null;
      _syncControllers();
    });
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Profile Picture',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textBlue,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: buttonBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.camera_alt, color: buttonBlue, size: 24),
                ),
                title: const Text(
                  'Camera',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _openCamera();
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: buttonBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.photo_library, color: buttonBlue, size: 24),
                ),
                title: const Text(
                  'Gallery',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openCamera() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          onImageCaptured: (file) async {
            try {
              final updatedUser = await AuthService.updateProfilePhoto(
                file.path,
              );

              final photoUrl = updatedUser['profile_photo_url'] as String?;

              setState(() {
                savedAvatarPath = photoUrl ?? file.path;
                hasCustomAvatar = true;
              });
              // Force rebuild
              setState(() {});
            } catch (e) {
              print('Error: $e');
            }
          },
        ),
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null && mounted) {
      try {
        // Upload foto ke backend
        final updatedUser = await AuthService.updateProfilePhoto(
          pickedFile.path,
        );

        final photoUrl = updatedUser['profile_photo_url'] as String?;

        setState(() {
          savedAvatarPath = photoUrl ?? pickedFile.path;
          hasCustomAvatar = true;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile photo updated successfully'),
              backgroundColor: Color(0xFF39C777),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update photo: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _changePhoto() => _showImagePickerDialog();

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'J';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  void _goBack() {
    if (isEditing) {
      FocusScope.of(context).unfocus();
      setState(() {
        isEditing = false;
        nameError = null;
        emailError = null;
        phoneError = null;
        passwordError = null;
        _syncControllers();
      });
      return;
    }
    widget.onBack?.call();
  }

  @override
  void dispose() {
    nameC.removeListener(_handleNameChanged);
    emailC.removeListener(_handleEmailChanged);
    phoneC.removeListener(_handlePhoneChanged);
    passwordC.removeListener(_handlePasswordChanged);
    nameC.dispose();
    emailC.dispose();
    phoneC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _ProfileTopBar(onBack: _goBack),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isEditing ? _buildEditProfile() : _buildProfileView(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView() {
    return LayoutBuilder(
      key: const ValueKey('profile_view'),
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(34, 12, 34, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  ProfileAvatar(
                    size: 112,
                    initials: _initials(savedName),
                    hasCustomAvatar: hasCustomAvatar,
                    avatarPath: savedAvatarPath,
                  ),
                  const SizedBox(height: 17),
                  Text(
                    savedName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: textBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    savedEmail,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF6D7890),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: _enterEditMode,
                      icon: const Icon(Icons.edit_square, size: 14),
                      label: const Text('Edit Profile'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 43,
                    child: OutlinedButton(
                      onPressed: logoutLoading ? null : _logout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: errorRed,
                        side: const BorderSide(color: errorRed, width: 1.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      child: logoutLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: errorRed,
                              ),
                            )
                          : const Text('LOG OUT'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditProfile() {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      key: const ValueKey('profile_edit'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(26, 4, 26, bottomInset + 26),
      child: Column(
        children: [
          ProfileAvatar(
            size: 98,
            initials: _initials(nameC.text),
            hasCustomAvatar: hasCustomAvatar,
            avatarPath: savedAvatarPath,
            showCameraBadge: true,
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _changePhoto,
            icon: const Icon(Icons.camera_alt, size: 11),
            label: const Text('Change Photo'),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFF1F3FA),
              foregroundColor: textBlue,
              minimumSize: const Size(96, 27),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ),
          const SizedBox(height: 17),
          ProfileTextField(
            label: 'Name',
            controller: nameC,
            errorText: nameError,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          ProfileTextField(
            label: 'Email',
            controller: emailC,
            errorText: emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          ProfileTextField(
            label: 'Phone Number',
            controller: phoneC,
            errorText: phoneError,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          ProfileTextField(
            label: 'Password',
            controller: passwordC,
            errorText: passwordError,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _saveChanges(),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'Save Changes',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: NavigationToolbar(
        leading: InkWell(
          onTap: onBack,
          borderRadius: BorderRadius.circular(24),
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2E3748),
              size: 16,
            ),
          ),
        ),
        middle: const Text(
          'Profile',
          style: TextStyle(
            color: _ProfilePageState.textBlue,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        trailing: const SizedBox(width: 48),
        centerMiddle: true,
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.size,
    required this.initials,
    this.hasCustomAvatar = false,
    this.showCameraBadge = false,
    this.avatarPath,
  });
  final double size;
  final String initials;
  final bool hasCustomAvatar;
  final bool showCameraBadge;
  final String? avatarPath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (hasCustomAvatar && avatarPath != null && avatarPath!.isNotEmpty)
          CircleAvatar(
            radius: size / 2,
            backgroundImage: avatarPath!.startsWith('http')
                ? NetworkImage(avatarPath!)
                : FileImage(File(avatarPath!)) as ImageProvider,
            onBackgroundImageError: (_, __) {
              // Fallback if image error - tampilkan inisial
            },
          )
        else if (hasCustomAvatar)
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF99D7FF), Color(0xFF315DBB)],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * .28,
                fontWeight: FontWeight.w900,
              ),
            ),
          )
        else
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: _ProfilePageState.softGrey,
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: size * .22,
                  child: Container(
                    width: size * .38,
                    height: size * .38,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -size * .05,
                  child: Container(
                    width: size * .76,
                    height: size * .46,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (showCameraBadge)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: size * .32,
              height: size * .32,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .12),
                    offset: const Offset(0, 2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                color: Color(0xFF2E3748),
                size: 15,
              ),
            ),
          ),
      ],
    );
  }
}

class ProfileTextField extends StatelessWidget {
  const ProfileTextField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
  });
  final String label;
  final TextEditingController controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _ProfilePageState.textBlue,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 42,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            textInputAction: textInputAction,
            onSubmitted: onSubmitted,
            style: const TextStyle(
              color: _ProfilePageState.textBlue,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(
                  color: hasError
                      ? _ProfilePageState.errorRed
                      : _ProfilePageState.borderBlue,
                  width: 1.25,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(
                  color: hasError
                      ? _ProfilePageState.errorRed
                      : _ProfilePageState.borderBlue,
                  width: 1.25,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(
                  color: hasError
                      ? _ProfilePageState.errorRed
                      : _ProfilePageState.borderBlue,
                  width: 1.55,
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9E9),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Container(
                  width: 15,
                  height: 15,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD61F2C),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    errorText!,
                    style: const TextStyle(
                      color: Color(0xFFD61F2C),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
