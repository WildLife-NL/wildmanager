import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:wildlifenl_detection_components/wildlifenl_detection_components.dart';

import '../config/app_config.dart';
import '../models/detection.dart';

const int _minRadiusMeters = 1;
const int _maxRadiusMeters = 50000;

const int _detectionApiMaxRadiusMeters = 1000;

Future<List<Detection>> _fetchDetectionsSingle({
  required HttpDetectionReadApi api,
  required LatLng center,
  required int radius,
  required DateTime start,
  required DateTime end,
  DetectionType? typeFilter,
}) async {
  final raw = await api.getDetectionsByFilter(
    start: start,
    end: end,
    latitude: center.latitude,
    longitude: center.longitude,
    radius: radius,
  );
  var list = <Detection>[];
  for (final map in raw) {
    final d = Detection.fromJson(map);
    if (d == null) continue;
    if (typeFilter != null && d.type != typeFilter) continue;
    list.add(d);
  }
  return list;
}

Future<List<Detection>> fetchDetections({
  required LatLng center,
  required int radiusMeters,
  required DateTime start,
  required DateTime end,
  DetectionType? typeFilter,
}) async {
  final requestedRadius = radiusMeters.clamp(
    _minRadiusMeters,
    _maxRadiusMeters,
  );
  final baseUrl = AppConfig.loginBaseUrl;
  debugPrint(
    '[Detections] fetch: center=(${center.latitude}, ${center.longitude}) radius=${requestedRadius}m start=$start end=$end baseUrl=$baseUrl',
  );
  if (baseUrl.isEmpty) {
    debugPrint('[Detections] baseUrl leeg – controleer .env DEV_BASE_URL');
    return [];
  }

  final api = HttpDetectionReadApi(baseUrl: baseUrl);

  if (requestedRadius > _detectionApiMaxRadiusMeters) {
    debugPrint(
      '[Detections] Skipped: zoom in to a radius of '
      '${_detectionApiMaxRadiusMeters}m or less',
    );
    return [];
  }

  final list = await _fetchDetectionsSingle(
    api: api,
    center: center,
    radius: requestedRadius,
    start: start,
    end: end,
    typeFilter: typeFilter,
  );
  debugPrint('[Detections] API retourneerde ${list.length} detections');
  return list;
}
