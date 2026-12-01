import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/app_colors.dart';
import '../../../../controller/module_management_controller.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../service/http/http_service.dart';
import '../../../../widgets/page_loading.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/app/modules/auth/controller/auth_controller.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import '../../controller/profile_controller.dart';
import '../../model/profile_model.dart';
import '../widgets/profile_switch_section.dart';

/// Mirrors the backend login vocabulary: deactivated/suspended accounts.
bool _isAccountInactive(String status) => const {
  '1',
  'inactive',
  'suspended',
  'suspended locked',
  'locked',
}.contains(status.trim().toLowerCase());

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  ModuleManagementController get moduleController =>
      Get.find<ModuleManagementController>();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Profile', showBackButton: true),
    body: Obx(() {
      if (controller.isLoading.value) return const PageLoading();

      final profile = controller.profile.value;
      if (profile == null) {
        return const Center(child: Text('no_profile_data_available'));
      }

      // Farmer account deactivated → end the session immediately.
      if (_isAccountInactive(profile.status)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.currentRoute != Routes.login) {
            showError(
              'Your account has been deactivated. Please contact support.',
            );
            Get.put(AuthController()).logout();
          }
        });
        return const PageLoading();
      }

      return RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            controller.fetchProfile(),
            controller.fetchSubscription(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 5),
              _buildProfileHeader(profile),
              const SizedBox(height: 8),
              const ProfileSwitchSection(),
              const SizedBox(height: 8),
              if (!moduleController.isManager) _buildSubscriptionSection(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    }),

    bottomNavigationBar: _buildLogoutButton(),
  );

  Widget _buildProfileHeader(ProfileModel profile) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE8ECF2)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 6,
          offset: Offset(0, 4),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          height: 60,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF97316), Color(0xFFEAB308), Color(0xFF00855D)],

              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Color(0x26000000), blurRadius: 10),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: profile.profile.isNotEmpty
                            ? Image.network(
                                profile.profile.startsWith('http')
                                    ? profile.profile
                                    : '${Get.find<HttpService>().baseUrlIWithodAPi}${profile.profile}',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildInitials(profile.name),
                              )
                            : _buildInitials(profile.name),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!moduleController.isManager)
                    GestureDetector(
                      onTap: () => moduleController.isManager
                          ? _showManagerEditDialog(profile)
                          : Get.toNamed('/profile/edit'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primaryLight),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Edit',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              // const SizedBox(height: 3),
              Text(
                profile.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  // Text(
                  //   'ID: ${profile.farmerId}',
                  //   style: const TextStyle(
                  //     fontSize: 12,
                  //     color: AppColors.textSecondary,
                  //   ),
                  // ),
                  // const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      moduleController.isManager
                          ? profile.designation.isNotEmpty
                                ? profile.designation.toUpperCase()
                                : 'MANAGER'
                          : 'INDIVIDUAL',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (moduleController.isManager) ...[
                _buildInfoRow(
                  Icons.badge_outlined,
                  'ROLE',
                  profile.role.isNotEmpty ? profile.role : 'Manager',
                ),
                const Divider(height: 1, color: Color(0xFFE8ECF2)),
                _buildInfoRow(
                  Icons.email_outlined,
                  'EMAIL',
                  profile.email.isNotEmpty ? profile.email : 'Not provided',
                ),
                const Divider(height: 1, color: Color(0xFFE8ECF2)),
                _buildInfoRow(
                  Icons.location_on_outlined,
                  'ADDRESS',
                  profile.address.isNotEmpty ? profile.address : 'Not provided',
                ),
              ] else ...[
                _buildInfoRow(
                  Icons.location_on_outlined,
                  'REGIONAL LOCATION',
                  '${profile.districtName}, ${profile.stateName}',
                ),
              ],
              if (!moduleController.isManager) ...[
                const Divider(height: 1, color: Color(0xFFE8ECF2)),
                _buildInfoRow(
                  Icons.landscape,
                  'ACTIVE ACREAGE',
                  profile.activeAcreage,
                ),
              ],
              const Divider(height: 1, color: Color(0xFFE8ECF2)),
              _buildInfoRow(Icons.phone, 'PHONE CONTACT', profile.mobileNumber),
              const Divider(height: 1, color: Color(0xFFE8ECF2)),
              _buildInfoRow(
                Icons.calendar_today,
                moduleController.isManager ? 'DATE JOINED' : 'DATE REGISTERED',
                moduleController.isManager && profile.dateOfJoining.isNotEmpty
                    ? profile.dateOfJoining
                    : profile.dateRegistered,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> _showManagerEditDialog(ProfileModel profile) => Get.dialog<void>(
    _ManagerEditDialog(profile: profile, controller: controller),
  );

  Widget _buildInitials(String name) {
    final initials = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      color: AppColors.primary,
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.05,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // const Spacer(),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor ?? const Color(0xFF1A1A2E),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _buildSubscriptionSection() {
    final sub = controller.subscription.value;
    if (sub == null) {
      // No active plan: still offer history + upgrade (web shows "Buy Plan").
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8ECF2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'No Active Subscription',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Subscribe to a package to unlock farm, land and crop limits.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              _buildSubscriptionActions(),
            ],
          ),
        ),
      );
    }

    final farmUnlimited = _isUnlimited(sub.maxAcreSupport);
    final landUnlimited = _isUnlimited(sub.myLand);
    final cropUnlimited = _isUnlimited(sub.myCrop);
    final userUnlimited = _isUnlimited(sub.myUsers);
    final farmTotal = _parseLimit(sub.maxAcreSupport);
    final farmUsed = _usedLimit(
      farmTotal,
      sub.balanceAcreLimit,
      unlimited: farmUnlimited,
    );
    final landTotal = _parseLimit(sub.myLand);
    final landUsed = _usedLimit(
      landTotal,
      sub.balanceLandLimit,
      unlimited: landUnlimited,
    );
    final cropTotal = _parseLimit(sub.myCrop);
    final cropUsed = _usedLimit(
      cropTotal,
      sub.balanceCropLimit,
      unlimited: cropUnlimited,
    );
    final userTotal = _parseLimit(sub.myUsers);
    final userUsed = _usedLimit(
      userTotal,
      sub.balanceUserLimit,
      unlimited: userUnlimited,
    );

    final isActive = sub.subscriptionStatus == 'active';
    final isPaid = sub.paymentStatus == 'paid';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8ECF2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header Gradient Banner ───
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sub.packageName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${sub.startDate}  to  ${sub.endDate}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      sub.subscriptionStatus.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.white : AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Body Content ───
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Monthly Amount & Payment Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoBadge(
                        'Monthly Amount',
                        '₹${sub.monthlyAmount}',
                        Icons.currency_rupee,
                        AppColors.primary,
                      ),
                      if (sub.paymentStatus.isNotEmpty)
                        _buildInfoBadge(
                          'Payment Status',
                          sub.paymentStatus.toUpperCase(),
                          Icons.payment_rounded,
                          isPaid ? AppColors.primary : AppColors.danger,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFE8ECF2)),
                  const SizedBox(height: 16),

                  // Limit Progress Indicators with Modern Cards
                  _buildLimitProgressRow(
                    'Farm Acres Limit',
                    farmUsed.toDouble(),
                    farmTotal.toDouble(),
                    Icons.eco_rounded,
                    unlimited: farmUnlimited,
                  ),
                  const SizedBox(height: 14),
                  _buildLimitProgressRow(
                    'Land Limit',
                    landUsed.toDouble(),
                    landTotal.toDouble(),
                    Icons.landscape_rounded,
                    unlimited: landUnlimited,
                  ),
                  const SizedBox(height: 14),
                  _buildLimitProgressRow(
                    'Crop Limit',
                    cropUsed.toDouble(),
                    cropTotal.toDouble(),
                    Icons.grass_rounded,
                    unlimited: cropUnlimited,
                  ),
                  const SizedBox(height: 14),
                  _buildLimitProgressRow(
                    'Employee Limit',
                    userUsed.toDouble(),
                    userTotal.toDouble(),
                    Icons.badge_rounded,
                    unlimited: userUnlimited,
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFE8ECF2)),
                  const SizedBox(height: 12),
                  _buildSubscriptionActions(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionActions() => Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => Get.toNamed(Routes.subscriptionHistory),
          icon: const Icon(Icons.history, size: 16, color: AppColors.primary),
          label: const Text(
            'History',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: FilledButton.icon(
          onPressed: () => Get.toNamed(Routes.subscriptionPlans),
          icon: const Icon(Icons.upgrade_rounded, size: 16),
          label: const Text(
            'Upgrade',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildInfoBadge(
    String label,
    String value,
    IconData icon,
    Color color,
  ) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
      const SizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildLimitProgressRow(
    String label,
    double used,
    double total,
    IconData icon, {
    bool unlimited = false,
  }) {
    final safeTotal = total > 0 ? total : 1;
    final progress = unlimited ? 0.0 : (used / safeTotal).clamp(0.0, 1.0);
    final reached = !unlimited && total > 0 && used >= total;
    final progressColor = reached ? AppColors.danger : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE8ECF2).withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: progressColor),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ],
              ),
              Text(
                unlimited
                    ? '${used.toInt()} / Unlimited'
                    : '${used.toInt()} / ${total.toInt()}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: reached ? AppColors.danger : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (unlimited)
            const Text(
              'No restriction',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.border.withValues(alpha: 0.5),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
          if (reached) ...[
            const SizedBox(height: 4),
            const Text(
              '⚠️ Limit reached',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _isUnlimited(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized.isEmpty ||
        normalized == 'unlimited' ||
        normalized == 'null';
  }

  double _parseLimit(String value) => double.tryParse(value.trim()) ?? 0;

  double _usedLimit(double total, String balance, {required bool unlimited}) {
    if (unlimited) return 0;
    return (total - (double.tryParse(balance.trim()) ?? 0)).clamp(
      0,
      total > 0 ? total : 1,
    );
  }

  Widget _buildLogoutButton() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
          label: const Text('logout'),
          onPressed: () => _showLogoutConfirmation(controller),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: Color(0xFFEF4444)),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ),
  );

  void _showLogoutConfirmation(ProfileController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Get.theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Colorful Top Icon with a glowing background effect
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.danger.withValues(alpha: 0.2),
                      AppColors.danger.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.logout_rounded,
                    size: 32,
                    color: AppColors.danger,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'logout'.tr.capitalizeFirst ?? 'Logout',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // Middle Text / Message
              Text(
                'logout_confirmation'.tr,
                style: TextStyle(
                  fontSize: 14,
                  color: Get.theme.textTheme.bodyMedium?.color?.withValues(
                    alpha: 0.7,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  // Cancel Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: Get.isDarkMode
                              ? Colors.grey[700]!
                              : Colors.grey[300]!,
                        ),
                      ),
                      child: Text(
                        'cancel'.tr.capitalizeFirst ?? 'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Get.theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Confirm (Logout) Button with Gradient
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.danger,
                            AppColors.danger.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.danger.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                          controller.logout();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'logout'.tr.capitalizeFirst ?? 'Logout',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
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
    );
  }
}

// ── Manager edit dialog: owns its controllers and disposes them in
// State.dispose() so they outlive the route's exit animation. ──
class _ManagerEditDialog extends StatefulWidget {
  final ProfileModel profile;
  final ProfileController controller;

  const _ManagerEditDialog({required this.profile, required this.controller});

  @override
  State<_ManagerEditDialog> createState() => _ManagerEditDialogState();
}

class _ManagerEditDialogState extends State<_ManagerEditDialog> {
  late final TextEditingController name;
  late final TextEditingController email;
  late final TextEditingController mobile;
  late final TextEditingController address;
  late final TextEditingController gender;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.profile.name);
    email = TextEditingController(text: widget.profile.email);
    mobile = TextEditingController(text: widget.profile.mobileNumber);
    address = TextEditingController(text: widget.profile.address);
    gender = TextEditingController(text: widget.profile.gender);
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    mobile.dispose();
    address.dispose();
    gender.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit Manager Profile'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _editField(name, 'Full name'),
          _editField(email, 'Email', keyboardType: TextInputType.emailAddress),
          _editField(
            mobile,
            'Mobile number',
            keyboardType: TextInputType.phone,
          ),
          _editField(gender, 'Gender'),
          _editField(address, 'Address', maxLines: 3),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: Get.back, child: const Text('Cancel')),
      Obx(
        () => FilledButton(
          onPressed: widget.controller.isSubmitting.value
              ? null
              : () async {
                  final saved = await widget.controller.updateManagerProfile({
                    'name': name.text.trim(),
                    'email': email.text.trim(),
                    'mobile_number': mobile.text.trim(),
                    'gender': gender.text.trim(),
                    'address': address.text.trim(),
                  });
                  if (saved && Get.isDialogOpen == true) Get.back();
                },
          child: widget.controller.isSubmitting.value
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ),
    ],
  );
}

Widget _editField(
  TextEditingController controller,
  String label, {
  TextInputType? keyboardType,
  int maxLines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      isDense: true,
    ),
  ),
);
