import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:argiot/src/app/modules/map_view/model/crop_details.dart';
import 'package:argiot/src/app/modules/map_view/model/crop_map_data.dart';
import 'package:argiot/src/app/modules/map_view/model/land_map_data.dart';
import 'package:argiot/src/app/modules/map_view/repository/land_map_view_repository.dart';
import 'package:argiot/src/app/controller/app_controller.dart';
import 'package:argiot/src/app/modules/dashboad/model/weather_data.dart';
import 'package:argiot/src/app/modules/task_management/model/schedule_crop.dart';
import 'package:argiot/src/app/modules/task_management/model/schedule_land.dart';
import 'package:argiot/src/app/widgets/title_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../../../service/utils/utils.dart';
import '../../../service/utils/pop_messages.dart';
import '../../../routes/app_routes.dart';

class LandMapViewController extends GetxController {
  // Variables
  final LandMapViewRepository _repository = LandMapViewRepository();
  final AppDataController appDeta = Get.find();
  final ScheduleCrop allCrop = ScheduleCrop(id: 0, name: "All");

  RxBool isLoading = true.obs;
  RxBool isRefreshing = false.obs;
  RxList<ScheduleLand> lands = <ScheduleLand>[].obs;
  RxList<LatLng> landpolyline = <LatLng>[].obs;
  Rxn<ScheduleLand> selectedLand = Rxn<ScheduleLand>();
  Rxn<ScheduleCrop> selectedCrop = Rxn<ScheduleCrop>();
  Rx<MapType> mapType = MapType.satellite.obs;
  Rx<CameraPosition> cameraPosition = const CameraPosition(
    target: LatLng(12.9716, 77.5946),
    zoom: 14,
  ).obs;

  final Rx<CropDetails?> cropDetails = Rx<CropDetails?>(null);
  final Rx<WeatherData?> weatherData = Rx<WeatherData?>(null);
  Rx<LandMapData?> landMapDetails = Rx<LandMapData?>(null);
  final RxInt landId = 0.obs;
  final RxInt cropId = 0.obs;

  GoogleMapController? mapController;
  LatLngBounds? pendingBounds;
  final polygons = <Polygon>{}.obs;
  final markers = <Marker>{}.obs;

  final List<Color> cropColors = [
    Colors.red,
    Colors.amber,
    Colors.indigo,
    Colors.pink,
    Colors.cyan,
    Colors.lime,
    Colors.deepOrange,
    Colors.deepPurple,
  ];

  final Map<int, Color> cropColorMap = {};

  // Getters
  List<ScheduleCrop> get cropsForSelectedLand =>
      selectedLand.value?.crops ?? [];

  // Lifecycle
  @override
  void onInit() {
    super.onInit();
    landId.value = Get.arguments?['landId'] ?? 0;
    cropId.value = Get.arguments?['cropId'] ?? 0;
    fetchLandsAndCrops();
  }

  // Methods
  Future<void> selectLand(ScheduleLand? land) async {
    selectedLand.value = land;
    selectedCrop.value = allCrop;
    await fetchLandsAndCropMap();
    selectCrop(allCrop);
  }

  void selectCrop(ScheduleCrop? crop) {
    selectedCrop.value = crop ?? allCrop;
    zoomCrop();
  }

  void changeMapType(MapType type) {
    mapType.value = type;
  }

  // Smart FAB actions
  Future<void> goToMyLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        showError('Location services are disabled');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        showError('Location permission denied');
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final latLng = LatLng(position.latitude, position.longitude);
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    } catch (_) {
      showError('Unable to get current location');
    }
  }

  Future<void> showAllLands() async {
    try {
      isLoading(true);
      final result = await _repository.fetchAllLandsGeoMarks();
      final allPoints = <LatLng>[];
      final polySet = <Polygon>{};
      for (var i = 0; i < result.length; i++) {
        final land = result[i];
        final points = parseLatLngListFromString(land.geoMarks ?? []);
        if (points.isEmpty) continue;
        allPoints.addAll(points);
        final color = cropColors[i % cropColors.length];
        polySet.add(
          Polygon(
            polygonId: PolygonId('all_land_${land.landId}'),
            points: points,
            fillColor: color.withAlpha(50),
            strokeColor: color,
            strokeWidth: 2,
            consumeTapEvents: true,
            onTap: () {
              final match = lands.firstWhereOrNull((l) => l.id == land.landId);
              if (match != null) selectLand(match);
            },
          ),
        );
      }
      polygons.assignAll(polySet);
      markers.clear();
      landpolyline.value = allPoints;
      if (allPoints.isNotEmpty) {
        updateCameraToPolygon(allPoints);
      }
    } catch (_) {
      showError('Failed to load all lands');
    } finally {
      isLoading(false);
    }
  }

  Future<void> showWeatherSheet() async {
    double? lat;
    double? lon;
    if (landpolyline.isNotEmpty) {
      lat =
          landpolyline.map((p) => p.latitude).reduce((a, b) => a + b) /
          landpolyline.length;
      lon =
          landpolyline.map((p) => p.longitude).reduce((a, b) => a + b) /
          landpolyline.length;
    } else {
      lat = cameraPosition.value.target.latitude;
      lon = cameraPosition.value.target.longitude;
    }
    Get.dialog(
      const Dialog(
        child: SizedBox(
          height: 100,
          width: 100,
          child: Center(child: CircularProgressIndicator(strokeWidth: 6)),
        ),
      ),
    );
    try {
      await fetchWeatherData(lat, lon);
    } catch (_) {
      // ignore: empty_catches
    } finally {
      if (Get.isDialogOpen ?? false) Get.back();
    }
    final data = weatherData.value;
    if (data == null) {
      showError('Weather data not available');
      return;
    }
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TitleText(
              selectedLand.value != null
                  ? capitalizeFirstLetter(selectedLand.value!.name)
                  : 'Current Area',
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _weatherTile(
                  Icons.thermostat,
                  '${kelvinToCelsius(data.temperature).toStringAsFixed(1)}°C',
                ),
                _weatherTile(Icons.cloud, data.condition),
                _weatherTile(Icons.water_drop, '${data.humidity}%'),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _weatherTile(IconData icon, String value) => Column(
    children: [
      Icon(icon, color: Get.theme.primaryColor, size: 28),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ],
  );

  void updateCameraToPolygon(List<LatLng> polygon) {
    if (polygon.isEmpty) return;

    var bounds = boundsFromLatLngList(polygon);

    if (mapController == null) {
      pendingBounds = bounds;
      return;
    }

    mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    double x0 = list.first.latitude, x1 = list.first.latitude;
    double y0 = list.first.longitude, y1 = list.first.longitude;
    for (LatLng latLng in list) {
      if (latLng.latitude > x1) x1 = latLng.latitude;
      if (latLng.latitude < x0) x0 = latLng.latitude;
      if (latLng.longitude > y1) y1 = latLng.longitude;
      if (latLng.longitude < y0) y0 = latLng.longitude;
    }
    return LatLngBounds(northeast: LatLng(x1, y1), southwest: LatLng(x0, y0));
  }

  Future<void> fetchLandsAndCrops() async {
    try {
      isLoading(true);
      final result = await _repository.fetchLandsAndCrops();
      lands.assignAll(result);

      if (result.isNotEmpty) {
        // Preselect the land passed via arguments (farm/crop profile
        // navigation), falling back to the first land.
        selectedLand.value = landId.value != 0
            ? result.firstWhereOrNull((land) => land.id == landId.value) ??
                  result.first
            : result.first;
        await fetchLandsAndCropMap();

        // Preselect the crop passed via arguments, else show all crops.
        var initialCrop = allCrop;
        if (cropId.value != 0) {
          initialCrop =
              cropsForSelectedLand.firstWhereOrNull(
                (c) => c.id == cropId.value,
              ) ??
              allCrop;
        }
        selectCrop(initialCrop);
      }
    } finally {
      isLoading(false);
    }
  }

  void _assignCropColors(List<CropMapData> crops) {
    cropColorMap.clear();
    for (int i = 0; i < crops.length; i++) {
      if (crops[i].cropId != null) {
        cropColorMap[crops[i].cropId!] = cropColors[i % cropColors.length];
      }
    }
  }

  Color getLandColor(int landId) => Colors.green;

  Color getCropColor(int cropId) => cropColorMap[cropId] ?? Colors.orange;

  Future<void> fetchLandsAndCropsDetails(int cropId) async {
    try {
      final result = await _repository.fetcCropDetails(
        selectedLand.value!.id,
        cropId,
      );
      cropDetails.value = result;
    } finally {
      // Handle completion if needed
    }
  }

  Future<Set<Marker>> buildCropMarkers(List<CropMapData> crops) async {
    final markers = <Marker>{};

    for (final crop in crops) {
      if (crop.geoMarks == null || crop.geoMarks!.isEmpty) continue;

      // find center of polygon
      final cropPoints = crop.geoMarks!
          .map((e) => LatLng(e[0].toDouble(), e[1].toDouble()))
          .toList();

      final center = LatLng(
        cropPoints.map((e) => e.latitude).reduce((a, b) => a + b) /
            cropPoints.length,
        cropPoints.map((e) => e.longitude).reduce((a, b) => a + b) /
            cropPoints.length,
      );

      BitmapDescriptor icon = BitmapDescriptor.defaultMarker;

      final imageUrl = crop.cropImage?.trim();
      if (imageUrl != null && imageUrl.isNotEmpty) {
        final imageBytes = await _loadCropMarkerBytes(imageUrl);
        if (imageBytes != null) {
          // ignore: deprecated_member_use
          icon = BitmapDescriptor.fromBytes(imageBytes);
        }
      }

      markers.add(
        Marker(
          markerId: MarkerId("crop_${crop.cropId}"),
          position: center,
          draggable: true,
          icon: icon,
          infoWindow: InfoWindow(
            title: crop.cropName ?? "Crop",
            // snippet: "Tap for details",
          ),
          onTap: () {
            cropDetailsSheet(crop);
          },
        ),
      );
    }
    return markers;
  }

  Future<Uint8List?> _loadCropMarkerBytes(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final codec = await ui.instantiateImageCodec(
        response.bodyBytes,
        targetWidth: 120,
        targetHeight: 120,
      );
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } on Exception {
      return null;
    }
  }

  Future fetchLandsAndCropMap() async {
    if (selectedLand.value == null) return;

    try {
      final result = await _repository.fetchLandsAndCropMap(
        selectedLand.value!.id,
      );
      landMapDetails.value = result;

      if (result.crops != null) {
        _assignCropColors(result.crops!);
      }

      // land polygon
      landpolyline.value = parseLatLngListFromString(
        result.geoMarks ?? [],
      ).toList();

      // update polygons reactively
      final polySet = <Polygon>{
        if (landpolyline.isNotEmpty)
          Polygon(
            polygonId: PolygonId("land_${selectedLand.value!.id}"),
            points: landpolyline,
            fillColor: getLandColor(selectedLand.value!.id).withAlpha(50),
            strokeColor: getLandColor(selectedLand.value!.id),
            strokeWidth: 3,
            consumeTapEvents: true,
            onTap: () {
              _showLandDetailsSheet();
            },
          ),
        if (result.crops != null)
          ...result.crops!
              .where(
                (crop) => crop.geoMarks != null && crop.geoMarks!.isNotEmpty,
              )
              .map((crop) {
                final cropPoints = crop.geoMarks!
                    .map((e) => LatLng(e[0].toDouble(), e[1].toDouble()))
                    .toList();

                return Polygon(
                  polygonId: PolygonId("crop_${crop.cropId}"),
                  points: cropPoints,
                  fillColor: getCropColor(crop.cropId!).withAlpha(120),
                  strokeColor: getCropColor(crop.cropId!),
                  strokeWidth: 2,
                  consumeTapEvents: true,
                  onTap: () => cropDetailsSheet(crop),
                );
              }),
      };
      polygons.assignAll(polySet);
      markers.assignAll(await buildCropMarkers(result.crops ?? []));
      // ignore: empty_catches
    } catch (e) {}
    return;
  }

  void _showLandDetailsSheet() {
    if (selectedLand.value == null) return;
    final crops = landMapDetails.value?.crops ?? [];

    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        constraints: const BoxConstraints(maxHeight: 680),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        decoration: const BoxDecoration(
          color: Color(0xfff7f9fc),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff1565c0), Color(0xff42a5f5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.landscape_rounded,
                      color: Colors.white,
                      size: 31,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          capitalizeFirstLetter(selectedLand.value!.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff17212b),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${crops.length} crop${crops.length == 1 ? '' : 's'} planted',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: Get.back,
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _buildLandStatCard(
                      Icons.supervisor_account_rounded,
                      'Manager',
                      landMapDetails.value?.manager ?? 'Not assigned',
                      const Color(0xff6a1b9a),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildLandStatCard(
                      Icons.grass_rounded,
                      'Crops',
                      crops.length.toString(),
                      const Color(0xff2e7d32),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildCropInfoCard(
                icon: Icons.info_outline_rounded,
                title: 'Land information',
                children: [
                  _buildCropInfoItem(
                    Icons.terrain_rounded,
                    'Soil type',
                    landMapDetails.value?.solitType ?? '',
                    const Color(0xff795548),
                  ),
                  _buildCropInfoItem(
                    Icons.map_rounded,
                    'Land status',
                    'Active',
                    const Color(0xff1976d2),
                  ),
                ],
              ),
              if (crops.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildCropInfoCard(
                  icon: Icons.eco_rounded,
                  title: 'Crops on this land',
                  children: [
                    ...crops.map(
                      (crop) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 2),
                        leading: CircleAvatar(
                          backgroundColor: getCropColor(
                            crop.cropId ?? 0,
                          ).withAlpha(35),
                          child: Icon(
                            Icons.eco_rounded,
                            size: 19,
                            color: getCropColor(crop.cropId ?? 0),
                          ),
                        ),
                        title: Text(
                          capitalizeFirstLetter(crop.cropName ?? 'crop'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          crop.cropType?.isEmpty == false
                              ? crop.cropType!
                              : 'Crop type not available',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                        ),
                        onTap: () {
                          Get.back();
                          if (crop.geoMarks != null &&
                              crop.geoMarks!.isNotEmpty) {
                            cropDetailsSheet(crop);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    Get.toNamed(
                      Routes.farmProfile,
                      arguments: selectedLand.value!.id,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff2e7d32),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text(
                    'Open Farm Profile',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandStatCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(12, 13, 10, 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(8),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 25),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xff17212b),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void zoomCrop() {
    final crops = landMapDetails.value?.crops;
    if (crops == null || crops.isEmpty) {
      updateCameraToPolygon(landpolyline);
      return;
    }
    final crop = cropId.value != 0
        ? crops.firstWhere(
            (c) => c.cropId == cropId.value,
            orElse: () => CropMapData(),
          )
        : crops.firstWhere(
            (c) => c.cropId == selectedCrop.value?.id,
            orElse: () => CropMapData(),
          );
    if (crop.geoMarks?.isNotEmpty == true) {
      final poly = crop.geoMarks!
          .map((e) => LatLng(e[0].toDouble(), e[1].toDouble()))
          .toList();
      updateCameraToPolygon(poly);
    } else {
      updateCameraToPolygon(landpolyline);
    }
  }

  Future<void> cropDetailsSheet(CropMapData crop) async {
    Get.dialog(
      const Dialog(
        child: SizedBox(
          height: 100,
          width: 100,
          child: Center(child: CircularProgressIndicator(strokeWidth: 6)),
        ),
      ),
    );

    try {
      final geoMarks = crop.geoMarks;
      final cropId = crop.cropId;
      if (geoMarks == null || geoMarks.isEmpty || cropId == null) {
        showError('Crop details are not available');
        return;
      }

      await Future.wait([
        fetchWeatherData(geoMarks.first[0], geoMarks.first[1]),
        fetchLandsAndCropsDetails(cropId),
      ]);
    } catch (_) {
      showError('Unable to load crop details');
      return;
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }

    final details = cropDetails.value;
    if (details == null) {
      showError('Crop details are not available');
      return;
    }

    Get.bottomSheet(
      Container(
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        decoration: const BoxDecoration(
          color: Color(0xfff7f9fc),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildCropHeaderImage(crop.cropImage),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          capitalizeFirstLetter(details.crop),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff17212b),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          details.type,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: Get.back,
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _buildCropStatCard(
                      Icons.straighten_rounded,
                      'Area',
                      '${details.measurementValue} ${details.measurementUnit}',
                      const Color(0xff1976d2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildCropStatCard(
                      Icons.payments_rounded,
                      'Sales',
                      details.sales.toStringAsFixed(2),
                      const Color(0xff00897b),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildCropStatCard(
                      Icons.receipt_long_rounded,
                      'Expense',
                      details.expense.toStringAsFixed(2),
                      const Color(0xffef6c00),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildCropInfoCard(
                icon: Icons.info_outline_rounded,
                title: 'Crop information',
                children: [
                  _buildCropInfoItem(
                    Icons.terrain_rounded,
                    'Soil type',
                    details.soilType,
                    const Color(0xff795548),
                  ),
                  _buildCropInfoItem(
                    Icons.calendar_month_rounded,
                    'Plantation date',
                    details.plantationDate.toString().split(' ').first,
                    const Color(0xff5e35b1),
                  ),
                  _buildCropInfoItem(
                    Icons.agriculture_rounded,
                    'Harvesting',
                    details.harvestingType,
                    const Color(0xff2e7d32),
                  ),
                ],
              ),
              if (weatherData.value != null) ...[
                const SizedBox(height: 16),
                _buildCropInfoCard(
                  icon: Icons.wb_sunny_rounded,
                  title: 'Current weather',
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.wb_sunny_rounded,
                          color: Color(0xffffa000),
                          size: 30,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            weatherData.value!.condition,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          '${kelvinToCelsius(weatherData.value!.temperature).toStringAsFixed(1)}°C',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xffef6c00),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.water_drop_rounded,
                          color: Colors.blue[400],
                          size: 18,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${weatherData.value!.humidity}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
              if (details.tasks.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildCropInfoCard(
                  icon: Icons.task_alt_rounded,
                  title: 'Recent tasks',
                  children: details.tasks
                      .map(
                        (task) => ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 2,
                          ),
                          leading: const CircleAvatar(
                            radius: 19,
                            backgroundColor: Color(0xfffff3e0),
                            child: Icon(
                              Icons.checklist_rounded,
                              color: Color(0xffef6c00),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            task.activityTypeName ?? 'Task',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            task.description.isEmpty
                                ? 'No description'
                                : task.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildCropHeaderImage(String? imageUrl) {
    final url = imageUrl?.trim() ?? '';
    final fallback = Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff2e7d32), Color(0xff66bb6a)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 30),
    );

    if (url.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return fallback;
        },
      ),
    );
  }

  Widget _buildCropStatCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(10, 12, 8, 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(8),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: Color(0xff17212b),
          ),
        ),
      ],
    ),
  );

  Widget _buildCropInfoCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xffe7edf3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xff2e7d32), size: 21),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: Color(0xff17212b),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  Widget _buildCropInfoItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withAlpha(22),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ),
        Flexible(
          child: Text(
            value.isEmpty ? 'Not available' : value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: Color(0xff263238),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> fetchWeatherData(double lat, double lon) async {
    weatherData.value = await _repository.getWeatherData(lat, lon);
  }

  // Refresh method
  Future<void> refreshData() async {
    isRefreshing(true);
    try {
      await fetchLandsAndCrops();
      if (selectedLand.value != null) {
        await fetchLandsAndCropMap();
      }
      Get.snackbar(
        'Success',
        'Data refreshed successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to refresh data',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isRefreshing(false);
    }
  }
}
