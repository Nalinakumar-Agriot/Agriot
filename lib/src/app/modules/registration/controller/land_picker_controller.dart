import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../service/utils/utils.dart';

class LandPickerController extends GetxController {
  var isLoading = true.obs;
  var cameraPosition = const CameraPosition(target: LatLng(0, 0), zoom: 14).obs;
  var selectedLocation = Rxn<LatLng>();
  var address = ''.obs;
  var landPolylin = <LatLng>[].obs;
  final RxList<List<LatLng>?> priviesCropCoordinates = <List<LatLng>?>[].obs;
  final RxList<String> priviesCropNames = <String>[].obs;
  var zoom = false.obs;
  var croppolyiline = <LatLng>[].obs;
  var polylinePoints = <LatLng>[].obs;
  Rx<MapType> mapType = MapType.satellite.obs;
  GoogleMapController? mapController;

  Future<void> getCurrentLocation() async {
    isLoading.value = true;

    LatLng pos;

    if (landPolylin.isNotEmpty || croppolyiline.isNotEmpty) {
      if (croppolyiline.isNotEmpty) {
        polylinePoints.value = croppolyiline;
      }
      pos = zoom.value ? croppolyiline.first : landPolylin.first;
    } else {
      Position position = await Geolocator.getCurrentPosition();
      pos = LatLng(position.latitude, position.longitude);
    }

    // Move camera using controller
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(target: pos, zoom: 17)),
      );
    }

    // Update the observable if needed
    cameraPosition.value = CameraPosition(target: pos, zoom: 17);

    isLoading.value = false;
  }

  void onMapTap(LatLng tappedPoint) {
    // Check if tapped point is inside the main polygon
    if (landPolylin.isEmpty || _isPointInPolygon(tappedPoint, landPolylin)) {
      selectedLocation.value = tappedPoint;
      polylinePoints.add(tappedPoint);
      update();
    } else {
      showError("You cannot mark outside the land boundary");
    }
  }

  void clearPolyline() {
    polylinePoints.clear();
    update();
  }

  void confirmSelection() {
    if (polylinePoints.isEmpty || polylinePoints.length < 3) {
      showWarning("Please check: Invalid land boundary");
      return;
    }
    Get.back(result: convertLatLngListToList(polylinePoints));
  }

  /// Ray-casting algorithm to check if a point is inside polygon
  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int j = 0; j < polygon.length - 1; j++) {
      if (_rayCastIntersect(point, polygon[j], polygon[j + 1])) {
        intersectCount++;
      }
    }
    return (intersectCount % 2) == 1; // odd = inside, even = outside
  }

  void changeMapType(MapType type) {
    mapType.value = type;
  }

  bool _rayCastIntersect(LatLng point, LatLng vertA, LatLng vertB) {
    double px = point.longitude;
    double py = point.latitude;
    double ax = vertA.longitude;
    double ay = vertA.latitude;
    double bx = vertB.longitude;
    double by = vertB.latitude;

    if ((ay > py && by > py) || (ay < py && by < py) || (ax < px && bx < px)) {
      return false;
    }

    double m = (by - ay) / (bx - ax);
    double x = (py - ay) / m + ax;
    return x > px;
  }
}
