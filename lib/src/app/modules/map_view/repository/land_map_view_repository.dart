import 'dart:convert';
import 'package:argiot/src/app/modules/map_view/model/crop_details.dart';
import 'package:argiot/src/app/modules/map_view/model/land_map_data.dart';
import 'package:argiot/src/app/controller/app_controller.dart';
import 'package:argiot/src/app/modules/dashboad/model/weather_data.dart';
import 'package:argiot/src/app/modules/task_management/model/schedule_land.dart';
import 'package:argiot/src/app/service/http/http_service.dart';
import 'package:get/get.dart';

class LandMapViewRepository {
  final HttpService _httpService = Get.find<HttpService>();
  final AppDataController appDeta = Get.put(AppDataController());

  Future<List<ScheduleLand>> fetchLandsAndCrops() async {
    try {
      final response = await _httpService.get('/land-and-crop-details/');

      if (response.statusCode == 200) {
        final List<dynamic> landsJson = json.decode(response.body)['lands'];
        return landsJson.map((json) => ScheduleLand.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load lands and crops');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<CropDetails> fetcCropDetails(int land, int crop) async {
    try {
      final response = await _httpService.get('/crop_summary/$land/$crop/');

      if (response.statusCode == 200) {
        return CropDetails.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load crop summary');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<WeatherData> getWeatherData(double lat, double lon) async {
    var weatherBaseUrllatlatlonlonappidweatherApiKey =
        '${appDeta.weatherBaseUrl}?lat=$lat&lon=$lon&appid=${appDeta.weatherApiKey}';
    final response = await _httpService.getRaw(
      weatherBaseUrllatlatlonlonappidweatherApiKey,
    );
    return WeatherData.fromJson(json.decode(response.body));
  }

  Future<LandMapData> fetchLandsAndCropMap(int landId) async {
    try {
      final response = await _httpService.get(
        '/lands/geo-marks/?land_id=$landId',
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = json.decode(response.body);
        if (list.isEmpty) {
          throw Exception('No map data found for this land');
        }
        return LandMapData.fromJson(list.first);
      } else {
        throw Exception('Failed to load lands and crops');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// All farmer lands with boundary polygons (no land_id filter).
  Future<List<LandMapData>> fetchAllLandsGeoMarks() async {
    try {
      final response = await _httpService.get('/lands/geo-marks/');
      if (response.statusCode == 200) {
        final List<dynamic> list = json.decode(response.body);
        return list.map((e) => LandMapData.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load all lands');
      }
    } catch (e) {
      rethrow;
    }
  }
}
