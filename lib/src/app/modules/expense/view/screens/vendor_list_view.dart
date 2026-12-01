import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../controller/vendor_controller.dart';
import '../../model/vendor_model.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';

class VendorListView extends GetView<VendorController> {
  const VendorListView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Vendors', showBackButton: true),
    body: Column(
      children: [
        _buildSearchBar(),
        Expanded(child: _buildVendorList()),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => Get.toNamed('/vendor-add'),
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );

  Widget _buildSearchBar() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    child: TextField(
      onChanged: controller.onSearchChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Search vendors...',
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBBBBBB)),
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: Color(0xFF9CA3AF),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    ),
  );

  Widget _buildVendorList() => Obx(() {
    if (controller.isLoading.value && controller.vendors.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.error.value.isNotEmpty && controller.vendors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 12),
            Text(controller.error.value),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => controller.fetchVendors(refresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (controller.vendors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store_rounded,
              size: 80,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Vendors Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >=
            scrollInfo.metrics.maxScrollExtent - 200) {
          controller.loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => controller.fetchVendors(refresh: true),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: controller.vendors.length + 1,
          itemBuilder: (context, index) {
            if (index == controller.vendors.length) {
              if (controller.isLoadingMore.value) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return const SizedBox.shrink();
            }
            return _buildVendorCard(controller.vendors[index]);
          },
        ),
      ),
    );
  });

  Widget _buildVendorCard(Vendor vendor) => GestureDetector(
    onTap: () => Get.toNamed('/vendor-detail', arguments: vendor),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: AppStyle.decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.store_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.vendorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF262D4A),
                      ),
                    ),
                    if (vendor.businessName.isNotEmpty)
                      Text(
                        vendor.businessName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7B8D99),
                        ),
                      ),
                  ],
                ),
              ),
              // Icon(Icons.chevron_right, color: Colors.grey[400], size: 22),
            ],
          ),
          const SizedBox(height: 6),
          // const Divider(height: 1, color: Color(0xFFF0F0F0)),
          // const SizedBox(height: 10),
          if (vendor.mobileNumber.isNotEmpty)
            _buildInfoRow(Icons.phone_outlined, vendor.mobileNumber),
          if (vendor.shopName.isNotEmpty)
            _buildInfoRow(Icons.store_mall_directory_outlined, vendor.shopName),
          if (vendor.state.isNotEmpty)
            _buildInfoRow(
              Icons.location_on_outlined,
              '${vendor.district}, ${vendor.state} - ${vendor.pincode}',
            ),
          if (vendor.gstNumber.isNotEmpty)
            _buildInfoRow(
              Icons.receipt_long_outlined,
              'GST: ${vendor.gstNumber}',
            ),
        ],
      ),
    ),
  );

  Widget _buildInfoRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: Color(0xFF5A6B7C)),
          ),
        ),
      ],
    ),
  );
}
