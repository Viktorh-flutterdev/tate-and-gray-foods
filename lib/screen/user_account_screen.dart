import 'package:flutter/material.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/models/user_model.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_error_dialog.dart';
import 'package:grey_food_app/widget/custom_text_field.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _nameController = TextEditingController();
  final _authService = AuthService();
  bool _isSaving = false;
  bool _hasLoadedInitialName = false;
  String _email = '';
  String _phone = '';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _authService.updateName(_nameController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name updated')),
      );
    } on Exception catch (_) {
      if (!mounted) return;
      showAppErrorDialog(
        context,
        title: 'Update failed',
        message: 'Something went wrong. Please try again',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildReadOnlyField(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.inputBorder.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(value, style: AppTextStyles.menuListItem),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, bottom: 20),
            color: AppColors.primaryPurple,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text('User Profile', style: AppTextStyles.screenHeading),
                Positioned(
                  left: 4,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SafeArea(
              top: false,
              child: StreamBuilder<AppUser?>(
                stream: _authService.getUserStream(),
                builder: (context, snapshot) {
                  final user = snapshot.data;

                  // Only copy the fetched name into the controller ONCE.
                  // After that, the field belongs to whatever the user is typing.
                  if (user != null && !_hasLoadedInitialName) {
                    _nameController.text = user.name;
                    _hasLoadedInitialName = true;
                    _email = user.email;
                    _phone = user.phoneNumber;
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Name', style: AppTextStyles.balanceLabel.copyWith(fontSize: 13)),
                        const SizedBox(height: 8),
                        CustomTextField(hint: 'Full name', controller: _nameController),

                        const SizedBox(height: 20),
                        Text('Email', style: AppTextStyles.balanceLabel.copyWith(fontSize: 13)),
                        const SizedBox(height: 8),
                        _buildReadOnlyField(_email),

                        const SizedBox(height: 20),
                        Text('Phone number', style: AppTextStyles.balanceLabel.copyWith(fontSize: 13)),
                        const SizedBox(height: 8),
                        _buildReadOnlyField(_phone),

                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryPurple,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                                  )
                                : Text('Save Changes', style: AppTextStyles.authButton),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}