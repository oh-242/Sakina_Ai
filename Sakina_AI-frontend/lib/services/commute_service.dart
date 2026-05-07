import 'dart:async';
import 'package:geolocator/geolocator.dart';

class CommuteResult {
  final double commuteHoursThisWeek;

  CommuteResult({required this.commuteHoursThisWeek});
}

class CommuteService {
  bool _hasPermission = false;
  double _commuteMinutes = 0;
  StreamSubscription<Position>? _positionStream;
  DateTime? _lastTransitStart;
  bool _isTracking = false;

  final double _transitSpeedMps = 8.0; // ~30 km/h threshold for vehicle

  bool get isPermissionGranted => _hasPermission;

  Future<bool> requestPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    _hasPermission = permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
    return _hasPermission;
  }

  Future<bool> hasPermission() async {
    if (_hasPermission) return true;
    return requestPermissions();
  }

  void startTracking() {
    if (_isTracking) return;
    _isTracking = true;

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 50,
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: settings).listen(
      (Position position) {
        _processPosition(position);
      },
      onError: (error) {
        _isTracking = false;
      },
    );
  }

  void stopTracking() {
    _isTracking = false;
    _positionStream?.cancel();
    _positionStream = null;
    _lastTransitStart = null;
  }

  void _processPosition(Position position) {
    final speed = position.speed;
    final now = DateTime.now();

    if (speed > _transitSpeedMps) {
      _lastTransitStart ??= now;
    } else {
      if (_lastTransitStart != null) {
        final transitDuration = now.difference(_lastTransitStart!).inMinutes;
        if (transitDuration > 2) {
          _commuteMinutes += transitDuration.toDouble();
        }
        _lastTransitStart = null;
      }
    }
  }

  Future<CommuteResult> getCommuteThisWeek() async {
    if (!await hasPermission()) {
      return CommuteResult(commuteHoursThisWeek: 0);
    }

    return CommuteResult(
      commuteHoursThisWeek: _commuteMinutes / 60.0,
    );
  }
}
