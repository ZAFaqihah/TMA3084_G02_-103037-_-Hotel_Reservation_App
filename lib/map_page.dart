import 'dart:async';

import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';

import 'hotel.dart';
import 'hotel_repository.dart';
import 'location_service.dart';

/// The MapTiler key. Pass it when you run or build:
///   flutter run --dart-define-from-file=env.json
/// Never write the real key in this file or commit env.json.
const mapTilerKey = String.fromEnvironment('MAPTILER_KEY');

/// FCSIT, UNIMAS. The map opens here.
const fcsit = LatLng(1.46829, 110.42905);

class MapPage extends StatefulWidget {
  const MapPage({
    super.key,
    required this.repository,
    required this.locationService,
    this.loadTiles = true,
  });

  final HotelRepository repository;
  final LocationService locationService;

  /// Tests set this to false so no map tiles are downloaded.
  final bool loadTiles;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _map = MapController();
  StreamSubscription<List<Hotel>>? _subscription;

  List<Hotel> _hotels = const [];
  LatLng? _me;
  String? _message;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.repository.watchHotels().listen(
      (hotels) {
        if (!mounted) return;
        setState(() => _hotels = hotels);
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => _message = 'Could not load the hotels.');
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _map.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _map.camera;
    final zoom = (camera.zoom + delta).clamp(5.0, 20.0).toDouble();
    _map.move(camera.center, zoom);
  }

  void _rotate() => _map.rotate(_map.camera.rotation + 45.0);

  void _backToFcsit() => _map.move(fcsit, 15.0);

  Future<void> _locateMe() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _message = 'Finding your location...';
    });

    final LocationResult result;
    try {
      result = await widget.locationService.current();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _message = 'Could not read your location. Please try again.';
      });
      return;
    }
    if (!mounted) return;

    switch (result.status) {
      case LocationStatus.denied:
        setState(() {
          _locating = false;
          _message =
              'Location permission is denied. Allow location in '
              'Settings to find the nearest hotel.';
        });
      case LocationStatus.serviceOff:
        setState(() {
          _locating = false;
          _message =
              'Location is turned off. Turn it on to find the '
              'nearest hotel.';
        });
      case LocationStatus.granted:
        final here = LatLng(result.latitude!, result.longitude!);
        final nearest = findNearestHotel(
          _hotels,
          here.latitude,
          here.longitude,
        );
        setState(() {
          _me = here;
          _locating = false;
          _message = nearest == null
              ? 'You are here. No hotels found yet.'
              : 'Nearest hotel: ${nearest.hotel.name} '
                    '(${nearest.distanceText} away)';
        });
        _map.move(here, 16.0);
    }
  }

  Widget _mapButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FloatingActionButton.small(
        heroTag: null,
        tooltip: tooltip,
        onPressed: onPressed,
        child: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final me = _me;
    final message = _message;
    final keyMissing = widget.loadTiles && mapTilerKey.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Map')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: fcsit,
              initialZoom: 15.0,
              minZoom: 5.0,
              maxZoom: 20.0,
            ),
            children: [
              if (widget.loadTiles)
                TileLayer(
                  urlTemplate:
                      'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                      '?key=$mapTilerKey',
                  userAgentPackageName: 'com.example.lesson_08_widgets',
                ),
              MarkerLayer(
                rotate: true,
                markers: [
                  Marker(
                    point: fcsit,
                    width: 44,
                    height: 44,
                    child: const Tooltip(
                      message: 'FCSIT, UNIMAS',
                      child: Icon(
                        Icons.location_pin,
                        size: 40,
                        color: Colors.red,
                      ),
                    ),
                  ),
                  for (final hotel in _hotels)
                    Marker(
                      point: LatLng(hotel.latitude, hotel.longitude),
                      width: 44,
                      height: 44,
                      child: Tooltip(
                        message: hotel.name,
                        child: Icon(
                          Icons.hotel,
                          size: 34,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  if (me != null)
                    Marker(
                      point: me,
                      width: 44,
                      height: 44,
                      child: const Tooltip(
                        message: 'You are here',
                        child: Icon(
                          Icons.my_location,
                          size: 34,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (keyMissing)
            Positioned(
              top: 12,
              left: 12,
              right: 72,
              child: Material(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    'MapTiler key missing. Run with '
                    '--dart-define-from-file=env.json',
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 12,
            right: 12,
            child: Column(
              children: [
                _mapButton(
                  icon: Icons.add,
                  tooltip: 'Zoom in',
                  onPressed: () => _zoomBy(1.0),
                ),
                _mapButton(
                  icon: Icons.remove,
                  tooltip: 'Zoom out',
                  onPressed: () => _zoomBy(-1.0),
                ),
                _mapButton(
                  icon: Icons.rotate_right,
                  tooltip: 'Rotate 45 degrees',
                  onPressed: _rotate,
                ),
                _mapButton(
                  icon: Icons.school,
                  tooltip: 'Back to FCSIT',
                  onPressed: _backToFcsit,
                ),
                _mapButton(
                  icon: Icons.my_location,
                  tooltip: 'Locate me',
                  onPressed: _locating ? null : _locateMe,
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: message == null
                  ? const SizedBox.shrink(key: ValueKey('no-message'))
                  : Card(
                      key: ValueKey(message),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline),
                            const SizedBox(width: 8),
                            Expanded(child: Text(message)),
                            IconButton(
                              tooltip: 'Dismiss',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _message = null),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
