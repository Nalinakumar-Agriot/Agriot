import 'package:argiot/src/app/modules/home/views/widgets/notification_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:ui'; // Required for BackdropFilter glass effect
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_images.dart';
import '../../../../controller/app_controller.dart';
import '../../../../routes/app_routes.dart';
import '../../controller/user_profile_controller.dart';

class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  ProfileAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60); // Slightly taller for premium breathing room

  final UserProfileController controller = Get.put(UserProfileController());

  @override
  Widget build(BuildContext context) => PreferredSize(
    preferredSize: preferredSize,
    child: ClipRRect(
      child: BackdropFilter(
        // Frosted glass premium blur effect
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AppBar(
          leading: Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Icons.menu_rounded,
                color: Get.theme.primaryColor,
                size: 26,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          automaticallyImplyLeading: false,
          iconTheme: IconThemeData(color: Get.theme.primaryColor),
          // Ultra-clean backdrop with a hint of tint matching the canvas background
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          toolbarHeight: 60,
          actionsPadding: const EdgeInsets.all(0),
          title: SizedBox(
            width: 120,
            child: Container(
              padding: const EdgeInsets.only(left: 4),
              height: 38,
              child: Image.asset(AppImages.logo, fit: BoxFit.fitHeight),
            ),
          ),
          actions: [
            _buildActionWrapper(
              icon: NotificationIconButton(),
              onPressed: () => Get.toNamed(Routes.notification),
            ),
            _buildActionWrapper(
              icon: Icon(
                Icons.account_circle_outlined,
                color: Get.theme.primaryColor,
                size: 22,
              ),
              onPressed: () => Get.toNamed(Routes.profile),
            ),
            const SizedBox(width: 16), // Padding at the end of actions track
          ],
        ),
      ),
    ),
  );

  // Consistent action container matching the dashboard's modern dropdown styling
  Widget _buildActionWrapper({
    required Widget icon,
    required VoidCallback onPressed,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(14),
      child: Container(child: icon),
    ),
  );

  void showLanguageDialog() {
    Locale currentLocale = Get.locale ?? const Locale('en', 'US');
    String selectedValue = currentLocale.languageCode;
    AppDataController appData = Get.find();

    // Premium modern bottom sheet or beautifully rounded custom dialog box
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'choose_language',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),
                _buildLanguageOption(
                  title: 'English',
                  value: 'en',
                  selectedValue: selectedValue,
                  onTap: (val) => _handleLanguageChange(val, setState, appData),
                ),
                const SizedBox(height: 8),
                _buildLanguageOption(
                  title: 'தமிழ்',
                  value: 'ta',
                  selectedValue: selectedValue,
                  onTap: (val) => _handleLanguageChange(val, setState, appData),
                ),
                const SizedBox(height: 8),
                _buildLanguageOption(
                  title: 'हिंदी',
                  value: 'hi',
                  selectedValue: selectedValue,
                  onTap: (val) => _handleLanguageChange(val, setState, appData),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required String title,
    required String value,
    required String selectedValue,
    required ValueChanged<String> onTap,
  }) {
    final bool isSelected = value == selectedValue;
    return InkWell(
      onTap: () => onTap(value),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? Get.theme.primaryColor.withValues(alpha: 0.06)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Get.theme.primaryColor.withValues(alpha: 0.3)
                : const Color(0xFFF1F5F9),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Get.theme.primaryColor
                    : const Color(0xFF475569),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: Get.theme.primaryColor,
                size: 20,
              )
            else
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFCBD5E1),
                    width: 1.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _handleLanguageChange(
    String value,
    StateSetter setState,
    AppDataController appData,
  ) {
    setState(() => value);
    Locale locale;
    switch (value) {
      case 'ta':
        locale = const Locale('ta', 'IN');
        break;
      case 'hi':
        locale = const Locale('hi', 'IN');
        break;
      case 'en':
      default:
        locale = const Locale('en', 'US');
        break;
    }

    Get.updateLocale(locale);
    appData.appLanguage.value = locale;
    Get.offAllNamed(Routes.home);
  }
}
