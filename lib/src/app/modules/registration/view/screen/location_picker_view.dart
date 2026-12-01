import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/registration/controller/land_picker_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../../core/app_colors.dart';
import '../../../../../core/app_images.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/safe_google_map.dart';

class LandPickerView extends StatefulWidget {
  const LandPickerView({super.key});

  @override
  State<LandPickerView> createState() => _LandPickerViewState();
}

class _LandPickerViewState extends State<LandPickerView> {
  LandPickerController controller = Get.find();
  @override
  void initState() {
    final args = Get.arguments;
    if (args != null && args['land'] != null) {
      var argument = Get.arguments['land'].toList();
      controller.landPolylin.addAll(argument);
    }
    if (args != null && args['crop'] != null) {
      controller.croppolyiline.value = Get.arguments['crop'];
    }
    // Reset sibling-crop overlays so a previous session can't leak in.
    controller.priviesCropCoordinates.clear();
    controller.priviesCropNames.clear();
    if (args != null && args['priviese_crop'] != null) {
      controller.priviesCropCoordinates.value = Get.arguments['priviese_crop'];
    }
    if (args != null && args['priviese_crop_names'] != null) {
      controller.priviesCropNames.value = Get.arguments['priviese_crop_names'];
    }
    if (args != null && args['zoom'] != null) {
      controller.zoom.value = Get.arguments['zoom'];
    }

    controller.getCurrentLocation();
    super.initState();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(
      titleText: 'Select Location',
      actions: [
        IconButton(icon: const Icon(Icons.info_outline), onPressed: infoImage),
      ],
    ),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }
      final mapType = controller.mapType.value;
      final cameraPosition = controller.cameraPosition.value;
      final selectedLocation = controller.selectedLocation.value;
      final landPolylin = List<LatLng>.of(controller.landPolylin);
      final priviesCropCoordinates = List<List<LatLng>?>.of(
        controller.priviesCropCoordinates,
      );
      final polylinePoints = List<LatLng>.of(controller.polylinePoints);
      final otherNames = List<String>.of(controller.priviesCropNames);

      // Sibling crops on the same land — each gets its own color + label.
      final otherPolygons = <Polygon>{};
      final otherMarkers = <Marker>{};
      for (var i = 0; i < priviesCropCoordinates.length; i++) {
        final points = priviesCropCoordinates[i];
        if (points == null || points.isEmpty) continue;
        final color = AppColors.cropPalette[i % AppColors.cropPalette.length];
        otherPolygons.add(
          Polygon(
            consumeTapEvents: false,
            polygonId: PolygonId('other_crop_$i'),
            points: points,
            fillColor: color.withAlpha(50),
            strokeColor: color,
            geodesic: true,
            strokeWidth: 4,
          ),
        );
        otherMarkers.add(
          Marker(
            markerId: MarkerId('other_crop_$i'),
            position: points.first,
            infoWindow: InfoWindow(
              title: i < otherNames.length ? otherNames[i] : 'Crop ${i + 1}',
            ),
          ),
        );
      }

      return Stack(
        children: [
          SafeGoogleMap(
            mapBuilder: (context, mapKey) => GoogleMap(
              key: mapKey,
              mapType: mapType,
              initialCameraPosition: cameraPosition,
              onMapCreated: (GoogleMapController mapController) {
                controller.mapController = mapController;
              },
              onTap: controller.onMapTap,
              scrollGesturesEnabled: true,

              markers: {
                if (selectedLocation != null)
                  Marker(
                    markerId: const MarkerId('select'),
                    position: selectedLocation,
                  ),
                ...otherMarkers,
              },
              polygons: {
                if (landPolylin.isNotEmpty)
                  Polygon(
                    consumeTapEvents: false,
                    polygonId: const PolygonId("test"),
                    points: landPolylin,
                    fillColor: Colors.green.withAlpha(50),
                    strokeColor: Colors.green,
                    geodesic: true,
                    strokeWidth: 4,
                  ),
                ...otherPolygons,
              },
              polylines: {
                Polyline(
                  polylineId: const PolylineId("drawn_path"),
                  color: Colors.red,
                  width: 4,
                  points: polylinePoints,
                ),
                if (polylinePoints.isNotEmpty)
                  Polyline(
                    polylineId: const PolylineId("end"),
                    color: Colors.grey,
                    width: 3,
                    points: [polylinePoints.first, polylinePoints.last],
                    patterns: [PatternItem.dash(10), PatternItem.gap(10)],
                  ),
              },
              myLocationEnabled: true,

              myLocationButtonEnabled: false,
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 60,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.confirmSelection,
                        child: const Text('confirm_location'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 220,
            child: FloatingActionButton(
              heroTag: "current_location",
              backgroundColor: Get.theme.primaryColor,
              onPressed: controller.getCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 150,
            child: FloatingActionButton(
              heroTag: "clear_polyline",
              backgroundColor: Colors.red,
              onPressed: controller.clearPolyline,
              child: const Icon(Icons.clear),
            ),
          ),
        ],
      );
    }),
    floatingActionButtonLocation: ExpandableFab.location,
    floatingActionButton: ExpandableFab(
      distance: 80,
      margin: const EdgeInsets.only(bottom: 100),
      type: ExpandableFabType.fan,
      pos: ExpandableFabPos.left,
      openButtonBuilder: FloatingActionButtonBuilder(
        size: 56.0,
        builder: (context, onPressed, progress) => FloatingActionButton(
          heroTag: null,
          elevation: 0,
          backgroundColor: Colors.white,
          onPressed: onPressed,
          child: const Icon(Icons.menu, color: Colors.black),
        ),
      ),

      closeButtonBuilder: FloatingActionButtonBuilder(
        size: 56.0,
        builder: (context, onPressed, progress) => FloatingActionButton(
          heroTag: null,
          backgroundColor: Colors.white,
          onPressed: onPressed,
          child: Icon(Icons.close, color: Get.theme.primaryColor),
        ),
      ),

      children: [
        FloatingActionButton.small(
          heroTag: null,
          backgroundColor: Get.theme.primaryColor,
          elevation: 0,
          onPressed: () => controller.changeMapType(MapType.hybrid),
          child: const Icon(Icons.layers),
        ),
        FloatingActionButton.small(
          heroTag: null,
          backgroundColor: Get.theme.primaryColor,
          elevation: 0,
          onPressed: () => controller.changeMapType(MapType.normal),
          child: const Icon(Icons.map),
        ),
        FloatingActionButton.small(
          heroTag: null,
          backgroundColor: Get.theme.primaryColor,
          elevation: 0,
          onPressed: () => controller.changeMapType(MapType.satellite),
          child: const Icon(Icons.satellite_alt),
        ),
      ],
    ),
  );

  infoImage() => Get.defaultDialog(
    title: "mark_your_land_boundaries",
    content: Image.asset(
      AppImages.landMark,
      width: 350,
      height: 250,
      fit: BoxFit.fill,
    ),
    radius: 10.0,
    actions: [
      TextButton(
        onPressed: () {
          Get.back();
        },
        child: const Text("close"),
      ),
    ],
  );
}
