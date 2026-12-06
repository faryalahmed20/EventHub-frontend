import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/controller/profileController.dart';
import 'package:eventhub/views/notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final profileController = ProfileController();

  bool isEditing = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _startEditing() {
    nameController.text = profileController.fullName;

    final savedPhone = profileController.phone.trim();

    phoneController.text = savedPhone.startsWith('+92')
        ? savedPhone.substring(3)
        : savedPhone;

    profileController.saveError = '';

    setState(() {
      isEditing = true;
    });
  }

  void _cancelEditing() {
    FocusScope.of(context).unfocus();

    setState(() {
      isEditing = false;
    });
  }

  Future<void> _saveChanges() async {
    final newName = nameController.text.trim();
    final digits = phoneController.text.trim();

    final fullPhone = digits.isEmpty ? '' : '+92$digits';

    final hasChanges =
        newName != profileController.fullName ||
        fullPhone != profileController.phone;

    final success = await profileController.saveProfile(
      newName: newName,
      newPhone: fullPhone,
    );

    if (!mounted || !success) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isEditing = false;
    });

    if (hasChanges) {
      Get.snackbar('Success', 'Profile updated.');
    }
  }

  String _getInitials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));

    if (words.first.isEmpty) return '?';

    final first = words.first.characters.first;

    if (words.length == 1) return first.toUpperCase();

    return '$first${words[1].characters.first}'.toUpperCase();
  }

  Widget _stat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        Text(
          value,
          style: GoogleFonts.sora(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 10,
            color: AppColors.captionText,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuStyle = GoogleFonts.dmSans(fontSize: 12, color: AppColors.primary);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<ProfileController>(
          init: profileController,
          global: false,
          builder: (controller) {
            if (controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (controller.loadError.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        controller.loadError,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: controller.getProfile,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  CircleAvatar(
                    radius: 29,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      _getInitials(controller.fullName),
                      style: GoogleFonts.sora(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    controller.fullName,
                    style: GoogleFonts.sora(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  Text(
                    controller.email,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      color: AppColors.captionText,
                    ),
                  ),

                  if (controller.phone.isNotEmpty)
                    Text(
                      controller.phone,
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: AppColors.captionText,
                      ),
                    ),

                  if (isEditing)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: nameController,
                            enabled: !profileController.isSaving,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              border: OutlineInputBorder(),
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextField(
                            controller: phoneController,
                            enabled: !profileController.isSaving,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            decoration: InputDecoration(
                              labelText: 'Phone number',
                              hintText: '3001234567',
                              floatingLabelBehavior: FloatingLabelBehavior.always,
                              prefixText: '+92 ',
                              prefixStyle: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),

                          if (profileController.saveError.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              profileController.saveError,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],

                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed:
                                    profileController.isSaving ? null : _cancelEditing,
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed:
                                    profileController.isSaving ? null : _saveChanges,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                child: Text(
                                  profileController.isSaving ? 'Saving...' : 'Save',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    TextButton.icon(
                      onPressed: _startEditing,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Profile'),
                    ),

                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _stat(Icons.calendar_today, '1', 'Bookings'),
                        _stat(Icons.star_border, '4.8', 'Rating'),
                        _stat(Icons.wallet_outlined, 'Rs. 0', 'Wallet'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 17, color: AppColors.primary),
                        const SizedBox(width: 23),
                        Expanded(child: Text('My Bookings', style: menuStyle)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                    child: Row(
                      children: [
                        Icon(Icons.star_border, size: 17, color: AppColors.primary),
                        const SizedBox(width: 23),
                        Expanded(child: Text('My Events', style: menuStyle)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  InkWell(
                    onTap: () => Get.to(() => NotificationsScreen()),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                      child: Row(
                        children: [
                          Icon(Icons.notifications_none, size: 17, color: AppColors.primary),
                          const SizedBox(width: 23),
                          Expanded(child: Text('Notifications', style: menuStyle)),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red),
                            child: const Text('2', style: TextStyle(fontSize: 8, color: Colors.white)),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                    child: Row(
                      children: [
                        Icon(Icons.credit_card, size: 17, color: AppColors.primary),
                        const SizedBox(width: 23),
                        Expanded(child: Text('Payment Methods', style: menuStyle)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                    child: Row(
                      children: [
                        Icon(Icons.brightness_6_outlined, size: 17, color: AppColors.primary),
                        const SizedBox(width: 23),
                        Expanded(child: Text('Dark Mode: Off', style: menuStyle)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                    child: Row(
                      children: [
                        Icon(Icons.help_outline, size: 17, color: AppColors.primary),
                        const SizedBox(width: 23),
                        Expanded(child: Text('Help & Support', style: menuStyle)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),
                  Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.only(start: 16, end: 24),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 17, color: AppColors.primary),
                        const SizedBox(width: 23),
                        Expanded(child: Text('About EventHub', style: menuStyle)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.border, height: 1),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        'Logout',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}


