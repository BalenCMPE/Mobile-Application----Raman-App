import 'dart:math';

// The direction of the Kaaba, in degrees clockwise from north.
double qiblaBearing(double latitude, double longitude) {
  const kaabaLatitude = 21.4225 * pi / 180;
  const kaabaLongitude = 39.8262 * pi / 180;

  final lat = latitude * pi / 180;
  final diff = kaabaLongitude - longitude * pi / 180;

  final angle = atan2(
    sin(diff),
    cos(lat) * tan(kaabaLatitude) - sin(lat) * cos(diff),
  );
  return (angle * 180 / pi + 360) % 360;
}
