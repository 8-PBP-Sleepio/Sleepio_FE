import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import 'auth_start_page.dart';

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
  final ImagePicker _imagePicker = ImagePicker();
  final List<File> selectedPostPhotos = <File>[];

  String savedName = 'Jane';
  String savedEmail = 'jane123@gmail.com';
  String savedPhone = '';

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
    unawaited(_refreshProfileFromServer());

    nameC.addListener(_handleNameChanged);
    emailC.addListener(_handleEmailChanged);
    phoneC.addListener(_handlePhoneChanged);
    passwordC.addListener(_handlePasswordChanged);
  }

  void _loadProfileFromSession() {
    final user = AuthService.currentSession?.user;
    if (user == null) return;

    _applyProfileData(user);
  }

  Future<void> _refreshProfileFromServer() async {
    try {
      final profile = await AuthService.fetchProfile();
      if (!mounted) return;

      setState(() {
        _applyProfileData(profile);
        if (!isEditing) _syncControllers();
      });
    } catch (_) {
      // Keep local session values when profile refresh is unavailable.
    }
  }

  void _applyProfileData(Map<String, dynamic> user) {
    savedName = _readUserValue(user, const ['name', 'username'], savedName);
    savedEmail = _readUserValue(user, const ['email'], savedEmail);
    savedPhone = _readUserValue(user, const [
      'phone',
      'phone_number',
      'no_hp',
    ], savedPhone);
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
      return 'Please provide a valid email address (e.g., name@domain.com)';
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

    try {
      final profile = await AuthService.updateProfile(
        name: nameC.text.trim(),
        email: emailC.text.trim(),
        phone: phoneC.text.trim(),
        password: passwordC.text == '********' ? null : passwordC.text,
      );

      if (!mounted) return;

      setState(() {
        _applyProfileData(profile);
        isEditing = false;
        _syncControllers();
      });
    } on AuthException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: errorRed,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(18),
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Profile updated',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF39C777),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(18),
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<bool?> _showSaveConfirmation() {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Save profile confirmation',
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
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        child: const Text(
                          'SAVE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .3,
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
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }

  Future<bool?> _showLogoutConfirmation() {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Logout confirmation',
      barrierColor: Colors.black.withValues(alpha: 0.08),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 276,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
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
                      'Are you sure you want to log out?',
                      textAlign: TextAlign.center,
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
                        color: Color(0xFFFFE4E4),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: errorRed,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textBlue,
                              side: const BorderSide(
                                color: Color(0xFFD6DCE8),
                                width: 1.2,
                              ),
                              minimumSize: const Size(0, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            child: const Text(
                              'CANCEL',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .3,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: errorRed,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size(0, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            child: const Text(
                              'LOG OUT',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    if (logoutLoading) return;

    final confirmed = await _showLogoutConfirmation();
    if (confirmed != true || !mounted) return;

    setState(() {
      logoutLoading = true;
    });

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

  void _changePhoto() {
    setState(() {
      hasCustomAvatar = true;
    });
  }

  Future<void> _takePostPhoto() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (pickedFile == null || !mounted) return;

    _addPostPhotos([File(pickedFile.path)]);
  }

  Future<void> _pickPostPhotosFromGallery() async {
    final pickedFiles = await _imagePicker.pickMultiImage(imageQuality: 85);

    if (pickedFiles.isEmpty || !mounted) return;

    _addPostPhotos(pickedFiles.map((file) => File(file.path)));
  }

  void _addPostPhotos(Iterable<File> photos) {
    final existingPaths = selectedPostPhotos.map((file) => file.path).toSet();
    final newPhotos = photos
        .where((photo) => existingPaths.add(photo.path))
        .toList();

    if (newPhotos.isEmpty) return;

    setState(() {
      selectedPostPhotos.addAll(newPhotos);
    });
  }

  void _removePostPhoto(int index) {
    setState(() {
      selectedPostPhotos.removeAt(index);
    });
  }

  void _showPostPhotoSourceSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final preferredHeight = (media.size.height * 0.38)
            .clamp(230.0, 300.0)
            .toDouble();
        final maxHeight = media.size.height - media.padding.top - 24;
        final sheetHeight = preferredHeight > maxHeight
            ? maxHeight
            : preferredHeight;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            width: double.infinity,
            height: sheetHeight,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Color(0xFFF6F6F7),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4D4D6),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                    _PhotoActionButton(
                      icon: Icons.photo_camera_outlined,
                      label: 'Take Photo',
                      height: 28,
                      iconSize: 11,
                      fontSize: 9,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _takePostPhoto();
                      },
                    ),
                    const SizedBox(height: 8),
                    _PhotoActionButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Add Photos From Gallery',
                      height: 28,
                      iconSize: 11,
                      fontSize: 9,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _pickPostPhotosFromGallery();
                      },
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

  void _postSelectedPhotos() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${selectedPostPhotos.length} photo${selectedPostPhotos.length == 1 ? '' : 's'} selected',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF39C777),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(18),
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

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
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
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
                        elevation: 2,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildPhotoComposer(),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 43,
                    child: OutlinedButton(
                      onPressed: logoutLoading ? null : _logout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: errorRed,
                        disabledForegroundColor: errorRed.withValues(
                          alpha: 0.55,
                        ),
                        side: const BorderSide(color: errorRed, width: 1.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .2,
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

  Widget _buildPhotoComposer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selectedPostPhotos.isEmpty) ...[
          _PhotoActionButton(
            icon: Icons.photo_camera_outlined,
            label: 'Take Photo',
            onPressed: _takePostPhoto,
          ),
          const SizedBox(height: 9),
          _PhotoActionButton(
            icon: Icons.photo_library_outlined,
            label: 'Add Photos From Gallery',
            onPressed: _pickPostPhotosFromGallery,
          ),
        ] else ...[
          const Text(
            'PHOTOS',
            style: TextStyle(
              color: textBlue,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 74,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: selectedPostPhotos.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (index == selectedPostPhotos.length) {
                  return _AddMorePhotoTile(onTap: _showPostPhotoSourceSheet);
                }

                return _SelectedPhotoTile(
                  image: selectedPostPhotos[index],
                  onRemove: () => _removePostPhoto(index),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton(
              onPressed: _postSelectedPhotos,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonBlue,
                foregroundColor: Colors.white,
                elevation: 3,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'Post',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .2,
                ),
              ),
            ),
          ),
        ],
      ],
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
              textStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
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
                elevation: 3,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'Save Changes',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .2,
                ),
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

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.height = 36,
    this.iconSize = 14,
    this.fontSize = 11,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double height;
  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: iconSize),
        label: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _ProfilePageState.buttonBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    );
  }
}

class _SelectedPhotoTile extends StatelessWidget {
  const _SelectedPhotoTile({required this.image, required this.onRemove});

  final File image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 4,
            right: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(image, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      offset: const Offset(0, 1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.close, size: 12, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMorePhotoTile extends StatelessWidget {
  const _AddMorePhotoTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: const Color(0xFFBBC5D2),
            radius: 7,
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  color: Color(0xFF6E7888),
                  size: 18,
                ),
                SizedBox(height: 6),
                Text(
                  'ADD MORE',
                  style: TextStyle(
                    color: Color(0xFF6E7888),
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dashWidth = 4.5;
      const dashGap = 3.5;

      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.size,
    required this.initials,
    this.hasCustomAvatar = false,
    this.showCameraBadge = false,
  });

  final double size;
  final String initials;
  final bool hasCustomAvatar;
  final bool showCameraBadge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (hasCustomAvatar)
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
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
            clipBehavior: Clip.antiAlias,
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
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.center,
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
                      height: 1.22,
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
