import 'dart:math' as math;
import 'lat_lng.dart';

class Distance {
  final double radius;

  const Distance([this.radius = 6371000.0]);

  double distance(LatLng p1, LatLng p2) {
    final sinLat = math.sin((p2.latitudeInRad - p1.latitudeInRad) / 2);
    final sinLng = math.sin((p2.longitudeInRad - p1.longitudeInRad) / 2);
    final a = sinLat * sinLat +
        math.cos(p1.latitudeInRad) *
            math.cos(p2.latitudeInRad) *
            sinLng *
            sinLng;
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radius * c;
  }

  LatLng offset(LatLng from, double distanceInMeter, double bearingInDegree) {
    final bearingInRad = bearingInDegree * math.pi / 180;
    final h = distanceInMeter / radius;

    final lat = math.asin(math.sin(from.latitudeInRad) * math.cos(h) +
        math.cos(from.latitudeInRad) * math.sin(h) * math.cos(bearingInRad));

    final lng = from.longitudeInRad +
        math.atan2(
            math.sin(bearingInRad) * math.sin(h) * math.cos(from.latitudeInRad),
            math.cos(h) - math.sin(from.latitudeInRad) * math.sin(lat));

    return LatLng(lat * 180 / math.pi, lng * 180 / math.pi);
  }
}
