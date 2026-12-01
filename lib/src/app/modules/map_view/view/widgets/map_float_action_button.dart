import 'package:argiot/src/app/modules/map_view/controller/land_map_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapFloatActionButton extends GetView<LandMapViewController> {
  const MapFloatActionButton({super.key});

  @override
  Widget build(BuildContext context) => ExpandableFab(
    distance: 80,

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
      // FloatingActionButton.small(
      //   heroTag: null,
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   tooltip: 'My location',
      //   onPressed: controller.goToMyLocation,
      //   child: Icon(Icons.my_location, color: Get.theme.primaryColor),
      // ),
      // FloatingActionButton.small(
      //   heroTag: null,
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   tooltip: 'All lands',
      //   onPressed: controller.showAllLands,
      //   child: Icon(Icons.public, color: Get.theme.primaryColor),
      // ),
      // FloatingActionButton.small(
      //   heroTag: null,
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   tooltip: 'Weather',
      //   onPressed: controller.showWeatherSheet,
      //   child: Icon(Icons.wb_sunny, color: Get.theme.primaryColor),
      // ),
      // FloatingActionButton.small(
      //   heroTag: null,
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   tooltip: 'Refresh',
      //   onPressed: controller.refreshData,
      //   child: Icon(Icons.refresh, color: Get.theme.primaryColor),
      // ),
    ],
  );
}
