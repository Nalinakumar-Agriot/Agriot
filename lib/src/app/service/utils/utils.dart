import 'dart:ui';
 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../controller/app_controller.dart'; 
import '../../modules/my_documents/model/my_document_model.dart';
import '../../modules/my_documents/view/screens/document_preview_view.dart'; 
import 'enums.dart';

AppDataController appData = Get.find();
 

double kelvinToCelsius(final double kelvin) => kelvin - 273.15;
 String generateGoogleMapsUrl(double latitude, double longitude) =>
    "https://www.google.com/maps?q=$latitude,$longitude&z=15"; 

String capitalizeFirstLetter(final String input) =>
    input.isEmpty ? input : input[0].toUpperCase() + input.substring(1);

String? getYoutubeThumbnailUrl(
  String? videoId, {
  String quality = 'hqdefault',
}) =>
    videoId == null ? null : 'https://img.youtube.com/vi/$videoId/$quality.jpg';

extension IterableUtils<E> on Iterable<E> {
  Iterable<T> whereMap<T>(T? Function(E e) transform) sync* {
    for (final e in this) {
      final result = transform(e);
      if (result != null) yield result;
    }
  }
}
  String? validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return null;
    final emailRegex = RegExp(r'^[\w.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
    return emailRegex.hasMatch(email) ? null : 'Enter a valid email address.';
  }

  String? validatePincode(String? value) {
    final pincode = (value ?? '').trim();
    if (pincode.isEmpty) return 'Enter a valid Pincode (6 digits).';
    if (pincode.length != 6) return 'Pincode must be 6 digits.';
    return null;
  }

Future<void> openUrl(url) async {
  if (!await launchUrl(url)) {
    throw Exception('Could not launch $url');
  }
}

Future<void> makePhoneCall(final String phoneNumber) async {
  final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    throw 'Could not launch $uri';
  }
}
 String fileNameFromPath(String url) {
    final path = url.split('?').first.split('#').first;
    final segments = path.split(RegExp(r'[/\\]'));
    final last = segments.isNotEmpty ? segments.last : '';
    return last.isEmpty ? 'Document' : last;
  }
  String resolveMediaUrl(String pathOrUrl) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    final base = appData.baseUrlWithoutAPi.value;
    if (pathOrUrl.startsWith('/')) return '$base$pathOrUrl';
    return '$base/$pathOrUrl';
  }

 
  void openDocument(String pathOrUrl, {String? type}) {
    final url = resolveMediaUrl(pathOrUrl);
    if (Uri.tryParse(url)?.hasScheme != true) {
      Get.snackbar(
        'Error',
        'Could not open document',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    var ext = extensionFromUrl(url);
    if (ext.isEmpty &&
        (type ?? '').toLowerCase().contains('pdf')) {
      ext = '.pdf';
    }

    Get.to(
      () => DocumentPreviewView(
        document: MyDocument(
          id: -1,
          title: (type != null && type.isNotEmpty)
              ? type
              : fileNameFromPath(url),
          category: fileNameFromPath(url),
          fileUrl: url,
          fileType: ext,
          fileSizeDisplay: ext.isEmpty
              ? 'FILE'
              : ext.replaceFirst('.', '').toUpperCase(),
        ),
      ),
    );
  }

  
Future<Uint8List> getBytesFromUrl(String url, {int width = 100}) async {
  final codec = await instantiateImageCodec(Uint8List(0), targetWidth: width);
  final frameInfo = await codec.getNextFrame();
  final byteData = await frameInfo.image.toByteData(
    format: ImageByteFormat.png,
  );
  return byteData!.buffer.asUint8List();
}

String getMonthName(int month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return months[month - 1];
}
 
TaskTypes getTaskStatus(int task) {
  switch (task) {
    case 1:
      return TaskTypes.waiting;
    case 2:
      return TaskTypes.completed;
    case 3:
      return TaskTypes.inProgress;
    case 4:
      return TaskTypes.pending;
    case 5:
      return TaskTypes.cancelled;
    default:
      return TaskTypes.all;
  }
}

DocTypes getDocumentTypes(int task) {
  switch (task) {
    case 1:
      return DocTypes.expense;
    case 2:
      return DocTypes.sales;
    case 3:
      return DocTypes.inventory;
    case 4:
      return DocTypes.payouts;
    default:
      return DocTypes.land;
  }
}

int getTaskId(TaskTypes task) {
  switch (task) {
    case TaskTypes.waiting:
      return 1;
    case TaskTypes.completed:
      return 2;
    case TaskTypes.inProgress:
      return 3;
    case TaskTypes.pending:
      return 4;
    case TaskTypes.cancelled:
      return 5;
    default:
      return 0;
  }
}

String getTaskName(TaskTypes task) {
  switch (task) {
    case TaskTypes.waiting:
      return "Waiting";
    case TaskTypes.completed:
      return "Completed";
    case TaskTypes.inProgress:
      return "In Progress";
    case TaskTypes.pending:
      return "Pending";
    case TaskTypes.cancelled:
      return "Cancelled";
    default:
      return "All";
  }
}

extension RoleTypeExtension on RoleType {
  String get name {
    switch (this) {
      case RoleType.employee:
        return 'Employee';
      case RoleType.subAdmin:
        return 'Sub Admin';
      case RoleType.manager:
        return 'Manager';
    }
  }

  int get id {
    switch (this) {
      case RoleType.employee:
        return 1;
      case RoleType.subAdmin:
        return 2;
      case RoleType.manager:
        return 3;
    }
  }
}

extension GenderTypeExtension on GenderType {
  String get name {
    switch (this) {
      case GenderType.male:
        return 'Male';
      case GenderType.female:
        return 'Female';
      case GenderType.transgender:
        return 'TransGender';
    }
  }

  int get id {
    switch (this) {
      case GenderType.male:
        return 1;

      case GenderType.female:
        return 2;
      case GenderType.transgender:
        return 3;
    }
  }
}

/// Calculate polygon area in square feet from LatLng points
/// import 'dart:math';

double calculatePolygonAreaAcre({required List<LatLng?> points}) {
  if (points.length < 3) return 0.0;

  const earthRadiusMeters = 6371000.0; // Earth's radius in meters
  double area = 0.0;

  for (int i = 0; i < points.length; i++) {
    LatLng p1 = points[i]!;
    LatLng p2 = points[(i + 1) % points.length]!;

    double lat1 = p1.latitude * pi / 180;
    double lon1 = p1.longitude * pi / 180;
    double lat2 = p2.latitude * pi / 180;
    double lon2 = p2.longitude * pi / 180;

    area += (lon2 - lon1) * (2 + sin(lat1) + sin(lat2));
  }

  area = area * earthRadiusMeters * earthRadiusMeters / 2.0;

  double areaMeters = area.abs();

  // ✅ Convert m² → acres
  // 1 acre = 4046.8564224 m²
  double areaAcres = areaMeters / 4046.8564224;

  return double.parse(areaAcres.toStringAsFixed(2));
}


// void showLandArea() {
//   double areaSqFt = calculatePolygonAreaSqFt(landpolyline);
//   print("Land Area: ${areaSqFt.toStringAsFixed(2)} sq.ft");
// }


Future<Map<String, String?>> getAddressFromLatLng({required double latitude, required double longitude}) async {
  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

    if (placemarks.isNotEmpty) {
      final place = placemarks.first;

      final address =
          '${place.name ?? ''}, ${place.street ?? ''}, ${place.locality ?? ''}, ${place.subAdministrativeArea ?? ''}, ${place.administrativeArea ?? ''}, ${place.country ?? ''}';
      final pincode = place.postalCode;

      return {
        'address': address,
        'pincode': pincode,
      };
    } else {
      return {
        'address': null,
        'pincode': null,
      };
    }
  } catch (e) {
    return {
      'address': null,
      'pincode': null,
    };
  }
}
Future<String> getFormattedAppVersion() async {
  final info = await PackageInfo.fromPlatform();
  return 'V${info.version} (Build ${info.buildNumber})';
}


List<List<double>> convertLatLngToWebMercator(List<List<double>> latLngList) {
  const R = 6378137.0;

  return latLngList.map((coord) {
    double lat = coord[0];
    double lng = coord[1];

    double x = R * radians(lng);
    double y = R * log(tan(pi / 4 + radians(lat) / 2));

    return [x, y];
  }).toList();
}

double radians(double deg) => deg * pi / 180;

List<LatLng> parseLatLngListFromString(List<dynamic> data) {
  try {
    List<LatLng> latLngList = data.map((item) {
      if (item is List && item.length == 2) {
        return LatLng(item[0], item[1]);
      } else {
        throw const FormatException("Invalid LatLng format");
      }
    }).toList();

    return latLngList;
  } catch (e) {
    return [];
  }
}

List<LatLng> parseLngListFromString(List<dynamic> data) {
  try {
    List<LatLng> latLngList = data.map((item) {
      if (item is Map && item.length == 2) {
        return LatLng(item['lat'], item['lng']);
      } else {
        throw const FormatException("Invalid LatLng format");
      }
    }).toList();

    return latLngList;
  } catch (e) {
    return [];
  }
}

List<LatLng> parseLatLngMapFromString(List<dynamic> data) {
  try {
    List<LatLng> latLngList = data.map((item) {
      if (item is Map) {
        return LatLng(item['lat'], item['lng']);
      } else {
        throw const FormatException("Invalid LatLng format");
      }
    }).toList();
    return latLngList;
  } catch (e) {
    return [];
  }
}

List<List<double>> convertLatLngListToList(List<LatLng> latLngList) =>
    latLngList.map((latLng) => [latLng.latitude, latLng.longitude]).toList();

List<Map<String, double>> convertLatLngListToMap(List<LatLng?> latLngList) =>
    latLngList
        .map((latLng) => {'lat': latLng!.latitude, 'lng': latLng.longitude})
        .toList();

  String extensionFromUrl(String url) {
    final path = url.split('?').first.split('#').first;
    final dot = path.lastIndexOf('.');
    if (dot <= 0 || dot == path.length - 1) return '';
    return path.substring(dot).toLowerCase();
  }
  
 
 

 