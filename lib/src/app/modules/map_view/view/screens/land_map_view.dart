import 'package:argiot/src/app/modules/map_view/controller/land_map_view_controller.dart';
import 'package:argiot/src/app/modules/map_view/view/widgets/map_float_action_button.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../service/utils/utils.dart';
import '../../../../widgets/input_card_style.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/safe_google_map.dart';
import '../../../task_management/model/schedule_crop.dart';
import '../../../task_management/model/schedule_land.dart';

class LandMapView extends GetView<LandMapViewController> {
  const LandMapView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CustomAppBar(titleText: 'Land details'),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }

      return Stack(
        children: [
          SafeGoogleMap(
            mapBuilder: (context, mapKey) => GoogleMap(
              key: mapKey,
              mapType: controller.mapType.value,
              initialCameraPosition: controller.cameraPosition.value,
              onMapCreated: (GoogleMapController mapController) {
                controller.mapController = mapController;
                if (controller.pendingBounds != null) {
                  controller.mapController!.animateCamera(
                    CameraUpdate.newLatLngBounds(controller.pendingBounds!, 60),
                  );
                  controller.pendingBounds = null;
                }
              },
              markers: controller.markers,
              polygons: controller.polygons,
              onTap: (LatLng position) {
                // Handle map tap if needed
              },
            ),
          ),

          Positioned(
            top: 8,
            right: 0,
            left: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(child: _buildLandDropdown()),
                  const SizedBox(width: 10),
                  Expanded(child: _buildCropDropdown()),
                ],
              ),
            ),
          ),
        ],
      );
    }),
    floatingActionButtonLocation: ExpandableFab.location,
    floatingActionButton: const MapFloatActionButton(),
  );

  Widget _buildLandDropdown() => Obx(
    () => InputCardStyle(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SearchableDropdown<ScheduleLand>(
        value: controller.selectedLand.value,
        displayItem: (v) => capitalizeFirstLetter(v.name),
        items: controller.lands
            .map(
              (land) => DropdownMenuItem(
                value: land,
                child: Text(capitalizeFirstLetter(land.name)),
              ),
            )
            .toList(),
        onChanged: controller.selectLand,
        decoration: const InputDecoration(
          labelText: 'land',
          border: InputBorder.none,
        ),
      ),
    ),
  );

  Widget _buildCropDropdown() => Obx(
    () => InputCardStyle(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SearchableDropdown<ScheduleCrop>(
        value: controller.selectedCrop.value,
        displayItem: (v) => v == controller.allCrop ? 'all' : v.name,
        items: [
          DropdownMenuItem(value: controller.allCrop, child: const Text("all")),
          ...controller.cropsForSelectedLand.map(
            (crop) => DropdownMenuItem(value: crop, child: Text(crop.name)),
          ),
        ],
        onChanged: controller.selectCrop,
        decoration: const InputDecoration(
          labelText: 'crop',
          border: InputBorder.none,
        ),
      ),
    ),
  );
}
