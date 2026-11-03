import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

/// Debug helper: every log starts with 🗺️ so you can filter the console.
void _mapLog(String msg) => debugPrint('🗺️ $msg');

class OrderMapCard extends StatefulWidget {
  final LatLng? pickup;
  final String? pickupName;

  final LatLng? drop;
  final String? dropAddress;

  final dynamic route;

  const OrderMapCard({
    super.key,
    this.pickup,
    this.pickupName,
    this.drop,
    this.dropAddress,
    this.route,
  }) : assert(pickup != null || drop != null,
            'OrderMapCard needs at least one location');

  static bool isValid(double? lat, double? lng) {
    final ok = lat != null &&
        lng != null &&
        !(lat == 0 && lng == 0) &&
        lat.abs() <= 90 &&
        lng.abs() <= 180;
    if (!ok) {
      _mapLog('[VALID] ❌ invalid coordinate lat=$lat lng=$lng');
    }
    return ok;
  }

  @override
  State<OrderMapCard> createState() => _OrderMapCardState();
}

class _OrderMapCardState extends State<OrderMapCard> {
  static const Color _pickupColor = Color(0xFFFF6A2B);
  static const Color _dropColor = Color(0xFF1DB954);
  static const Color _arcColor = Color(0xFF111827);
  static const double _curvature = 0.28;

  /// Google Maps often fails / over-zooms when bounds are tiny.
  static const double _minSpanDegrees = 0.008; // ~0.9 km

  GoogleMapController? _controller;

  bool _iconsBuilt = false;
  bool _mapCreated = false;
  bool _cameraIdleOnce = false;
  Timer? _watchdog;

  List<LatLng> _curvePoints = const [];
  Set<Polyline> _polylines = const {};
  Set<Marker> _markers = const {};
  double _distanceKm = 0;

  BitmapDescriptor? _startIcon;
  BitmapDescriptor? _endIcon;

  static const String _mapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f4f5f7"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#6b7280"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"}]},
  {"featureType":"administrative","elementType":"geometry.stroke","stylers":[{"color":"#e5e7eb"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"visibility":"on"},{"color":"#dcebd6"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#eceef1"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#ffe9c9"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#cfe4f6"}]}
]
''';

  bool get _hasPickup => widget.pickup != null;
  bool get _hasDrop => widget.drop != null;
  bool get _hasBoth => _hasPickup && _hasDrop;

  LatLng get _start => widget.pickup!;
  LatLng get _end => widget.drop!;
  LatLng get _focus => widget.pickup ?? widget.drop!;

  @override
  void initState() {
    super.initState();
    _mapLog('[CARD] initState pickup=${widget.pickup} drop=${widget.drop} '
        'hasBoth=$_hasBoth dropAddress=${widget.dropAddress}');

    // Show markers immediately with defaults — don't wait on custom icons.
    _startIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueOrange,
    );
    _endIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueGreen,
    );

    _rebuildGeometry();
    _rebuildMarkers();

    _watchdog = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      if (!_mapCreated) {
        _mapLog('[WATCHDOG] ❌ onMapCreated NOT fired after 6s. '
            'Native map failed to start. Check manifest key / Play services.');
      } else if (!_cameraIdleOnce) {
        _mapLog('[WATCHDOG] ⚠️ map created but camera never went idle. '
            'Tiles are probably not loading (key/billing/network).');
      } else {
        _mapLog('[WATCHDOG] ✅ map created and camera idle, map is healthy.');
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iconsBuilt) {
      _iconsBuilt = true;
      _buildIcons();
    }
  }

  @override
  void didUpdateWidget(covariant OrderMapCard old) {
    super.didUpdateWidget(old);
    final coordsChanged =
        old.pickup != widget.pickup || old.drop != widget.drop;
    final labelsChanged = old.pickupName != widget.pickupName ||
        old.dropAddress != widget.dropAddress;

    if (coordsChanged || labelsChanged) {
      _mapLog('[CARD] didUpdateWidget coords=$coordsChanged '
          'labels=$labelsChanged dropAddress=${widget.dropAddress}');
      if (coordsChanged) {
        _rebuildGeometry();
        _rebuildMarkers();
        _fitBounds();
      } else if (labelsChanged && mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  void _rebuildGeometry() {
    _curvePoints = _buildCurve();
    _distanceKm = _hasBoth ? _haversine(_start, _end) / 1000 : 0;
    _mapLog('[GEOM] curvePoints=${_curvePoints.length} '
        'distanceKm=${_distanceKm.toStringAsFixed(2)}');
    _polylines = _hasBoth
        ? {
            Polyline(
              polylineId: const PolylineId('arc'),
              points: _curvePoints,
              width: 4,
              color: _arcColor,
              patterns: [PatternItem.dot, PatternItem.gap(10)],
              startCap: Cap.roundCap,
              endCap: Cap.roundCap,
              jointType: JointType.round,
            ),
          }
        : <Polyline>{};
  }

  List<LatLng> _buildCurve({int segments = 60}) {
    if (!_hasBoth) return const [];

    final p0 = _start;
    final p2 = _end;
    final dLat = p2.latitude - p0.latitude;
    final dLng = p2.longitude - p0.longitude;
    final midLat = (p0.latitude + p2.latitude) / 2;
    final midLng = (p0.longitude + p2.longitude) / 2;
    final ctrlLat = midLat + (-dLng) * _curvature;
    final ctrlLng = midLng + dLat * _curvature;

    final pts = <LatLng>[];
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final u = 1 - t;
      pts.add(LatLng(
        u * u * p0.latitude + 2 * u * t * ctrlLat + t * t * p2.latitude,
        u * u * p0.longitude + 2 * u * t * ctrlLng + t * t * p2.longitude,
      ));
    }
    return pts;
  }

  double _haversine(LatLng a, LatLng b) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLng = rad(b.longitude - a.longitude);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.latitude)) *
            math.cos(rad(b.latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.min(1.0, math.sqrt(h.toDouble())));
  }

  Future<void> _buildIcons() async {
    try {
      _mapLog('[ICON] building marker icons...');
      final s = await _pin(Icons.warehouse_rounded, _pickupColor);
      final e = await _pin(Icons.home_rounded, _dropColor);
      if (!mounted) {
        _mapLog('[ICON] widget disposed before icons finished');
        return;
      }
      _startIcon = s;
      _endIcon = e;
      setState(_rebuildMarkers);
      _mapLog('[ICON] ✅ icons built, markers=${_markers.length}');
    } catch (e, st) {
      _mapLog('[ICON] ❌ FAILED to build custom icons: $e\n$st');
      // Defaults already set in initState — keep showing those.
      if (!mounted) return;
      setState(_rebuildMarkers);
      _mapLog('[ICON] ↩️ keeping default markers, markers=${_markers.length}');
    }
  }

  void _rebuildMarkers() {
    _markers = {
      if (_hasPickup && _startIcon != null)
        Marker(
          markerId: const MarkerId('start'),
          position: _start,
          icon: _startIcon!,
          anchor: const Offset(0.5, 0.9),
          zIndexInt: 2,
          infoWindow: InfoWindow(
            title: 'Pickup',
            snippet: widget.pickupName ?? 'Warehouse',
          ),
        ),
      if (_hasDrop && _endIcon != null)
        Marker(
          markerId: const MarkerId('end'),
          position: _end,
          icon: _endIcon!,
          anchor: const Offset(0.5, 0.9),
          zIndexInt: 3,
          infoWindow: InfoWindow(
            title: 'Delivery',
            snippet: (widget.dropAddress ?? '').trim().isEmpty
                ? 'Delivery address'
                : widget.dropAddress!.trim(),
          ),
        ),
    };
    _mapLog('[MARKERS] rebuilt count=${_markers.length} '
        'pickup=$_hasPickup drop=$_hasDrop');
  }

  Future<BitmapDescriptor> _pin(IconData icon, Color color) async {
    const double px = 3;
    const double w = 48, h = 60;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(px, px);

    const cx = w / 2;
    const cy = 24.0;

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(cx, h - 5), width: 20, height: 7),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    final tail = Path()
      ..moveTo(cx - 10, cy + 14)
      ..lineTo(cx, h - 6)
      ..lineTo(cx + 10, cy + 14)
      ..close();
    canvas.drawPath(tail, Paint()..color = Colors.white);

    canvas.drawCircle(
      const Offset(cx, cy + 1.5),
      22,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(const Offset(cx, cy), 22, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(cx, cy), 17, Paint()..color = color);

    final tp = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 21,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      )
      ..layout();
    tp.paint(
        canvas, const Offset(cx, cy) - Offset(tp.width / 2, tp.height / 2));

    final img = await recorder
        .endRecording()
        .toImage((w * px).toInt(), (h * px).toInt());
    final ByteData? bytes =
        await img.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) {
      throw StateError('toByteData returned null');
    }
    final Uint8List data = bytes.buffer.asUint8List();

    return BitmapDescriptor.bytes(data, imagePixelRatio: px);
  }

  LatLngBounds _expandedBounds(LatLngBounds raw) {
    var south = raw.southwest.latitude;
    var west = raw.southwest.longitude;
    var north = raw.northeast.latitude;
    var east = raw.northeast.longitude;

    final latSpan = (north - south).abs();
    final lngSpan = (east - west).abs();

    if (latSpan < _minSpanDegrees) {
      final mid = (north + south) / 2;
      south = mid - _minSpanDegrees / 2;
      north = mid + _minSpanDegrees / 2;
    }
    if (lngSpan < _minSpanDegrees) {
      final mid = (east + west) / 2;
      west = mid - _minSpanDegrees / 2;
      east = mid + _minSpanDegrees / 2;
    }

    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  Future<void> _fitBounds() async {
    try {
      if (_controller == null) {
        _mapLog('[FIT] skipped, controller is null (map not created yet)');
        return;
      }

      if (!_hasBoth) {
        _mapLog('[FIT] single point -> zoom 15 on $_focus');
        await _controller
            ?.animateCamera(CameraUpdate.newLatLngZoom(_focus, 15));
        return;
      }

      // Very close points (your log: 0.02 km) need a minimum camera span,
      // otherwise Google Maps over-zooms / fails and the drop pin looks gone.
      if (_distanceKm < 0.15) {
        final mid = LatLng(
          (_start.latitude + _end.latitude) / 2,
          (_start.longitude + _end.longitude) / 2,
        );
        _mapLog('[FIT] points too close (${_distanceKm.toStringAsFixed(3)} km) '
            '-> mid zoom 16');
        await _controller?.animateCamera(CameraUpdate.newLatLngZoom(mid, 16));
        return;
      }

      final pts = <LatLng>[..._curvePoints, _start, _end];
      final lats = pts.map((p) => p.latitude);
      final lngs = pts.map((p) => p.longitude);

      final raw = LatLngBounds(
        southwest: LatLng(lats.reduce(math.min), lngs.reduce(math.min)),
        northeast: LatLng(lats.reduce(math.max), lngs.reduce(math.max)),
      );
      final bounds = _expandedBounds(raw);

      _mapLog('[FIT] fitting bounds sw=${bounds.southwest} '
          'ne=${bounds.northeast}');
      await _controller
          ?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 72));
    } catch (e, st) {
      _mapLog('[FIT] ❌ $e\n$st');
      try {
        await _controller
            ?.animateCamera(CameraUpdate.newLatLngZoom(_focus, 14));
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final panelSpace = context.hp(_hasBoth ? 18 : 11);

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radius(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          clipBehavior: Clip.hardEdge,
          borderRadius: BorderRadius.circular(context.radius(28)),
          child: SizedBox(
            height: context.hp(_hasBoth ? 46 : 38),
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _focus,
                      zoom: _hasBoth ? 14 : 15,
                    ),
                    padding: EdgeInsets.only(bottom: panelSpace),
                    style: _mapStyle,
                    markers: _markers,
                    polylines: _polylines,
                    zoomControlsEnabled: false,
                    myLocationButtonEnabled: false,
                    mapToolbarEnabled: false,
                    compassEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    buildingsEnabled: false,
                    indoorViewEnabled: false,
                    trafficEnabled: false,
                    gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                      Factory<OneSequenceGestureRecognizer>(
                          () => EagerGestureRecognizer()),
                    },
                    onMapCreated: (c) {
                      _mapCreated = true;
                      _mapLog(
                          '[MAP] ✅ onMapCreated fired, native map is alive');
                      _controller = c;
                      // Rebuild markers after native map is ready, then fit.
                      setState(_rebuildMarkers);
                      Future.delayed(
                          const Duration(milliseconds: 350), _fitBounds);
                    },
                    onCameraMoveStarted: () =>
                        _mapLog('[MAP] camera move started'),
                    onCameraIdle: () {
                      if (!_cameraIdleOnce) {
                        _cameraIdleOnce = true;
                        _mapLog('[MAP] ✅ first camera idle, map rendered');
                      }
                    },
                  ),
                ),
                Positioned(
                  top: context.hp(1.6),
                  right: context.wp(3.5),
                  child: _MapControls(
                    onRecenter: () {
                      HapticFeedback.selectionClick();
                      _fitBounds();
                    },
                    onZoomIn: () =>
                        _controller?.animateCamera(CameraUpdate.zoomIn()),
                    onZoomOut: () =>
                        _controller?.animateCamera(CameraUpdate.zoomOut()),
                  ),
                ),
                Positioned(
                  left: context.wp(3),
                  right: context.wp(3),
                  bottom: context.wp(3),
                  child: Builder(
                    builder: (context) {
                      _mapLog(
                        '[PANEL] building info panel '
                        'hasPickup=$_hasPickup hasDrop=$_hasDrop '
                        'dropAddress="${widget.dropAddress}" '
                        'dropAddressEmpty=${(widget.dropAddress ?? '').trim().isEmpty} '
                        'distanceKm=$_distanceKm',
                      );

                      if (!_hasDrop) {
                        _mapLog(
                          '[PANEL] ❌ DELIVERY address row HIDDEN because '
                          'hasDrop=false (widget.drop is null / invalid coords)',
                        );
                      } else if ((widget.dropAddress ?? '').trim().isEmpty) {
                        _mapLog(
                          '[PANEL] ⚠️ DELIVERY row visible but address empty — '
                          'showing placeholder "Delivery address"',
                        );
                      } else {
                        _mapLog(
                          '[PANEL] ✅ DELIVERY address should show: '
                          '"${widget.dropAddress}"',
                        );
                      }

                      return _InfoPanel(
                        pickupName: widget.pickupName ?? 'Warehouse',
                        dropAddress: widget.dropAddress,
                        hasPickup: _hasPickup,
                        hasDrop: _hasDrop,
                        distanceKm: _distanceKm,
                        pickupColor: _pickupColor,
                        dropColor: _dropColor,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapControls extends StatelessWidget {
  final VoidCallback onRecenter;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _MapControls({
    required this.onRecenter,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  Widget _btn(BuildContext context, IconData icon, VoidCallback onTap,
      {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(context.wp(2.6)),
        child: Icon(icon, size: context.sp(19), color: color ?? Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final divider = Container(
      height: 1,
      width: context.wp(6),
      color: Colors.black.withValues(alpha: 0.07),
    );

    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _btn(context, Icons.my_location_rounded, onRecenter,
              color: theme.navy),
          divider,
          _btn(context, Icons.add_rounded, onZoomIn),
          divider,
          _btn(context, Icons.remove_rounded, onZoomOut),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final String pickupName;
  final String? dropAddress;
  final bool hasPickup;
  final bool hasDrop;
  final double distanceKm;
  final Color pickupColor;
  final Color dropColor;

  const _InfoPanel({
    required this.pickupName,
    required this.dropAddress,
    required this.hasPickup,
    required this.hasDrop,
    required this.distanceKm,
    required this.pickupColor,
    required this.dropColor,
  });

  Widget _node(BuildContext context, IconData icon, Color color) => Container(
        width: context.wp(9),
        height: context.wp(9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: context.sp(17), color: color),
      );

  Widget _label(BuildContext context, String label, String value,
      {int lines = 1}) {
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: context.sp(9.5),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: theme.textSecondary,
          ),
        ),
        SizedBox(height: context.hp(0.25)),
        Text(
          value,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(12.5),
            fontWeight: FontWeight.w700,
            height: 1.25,
            color: theme.textPrimary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final raw = (dropAddress ?? '').trim();
    final usingPlaceholder = raw.isEmpty;
    final drop = usingPlaceholder ? 'Delivery address' : raw;

    _mapLog(
      '[INFO] render hasPickup=$hasPickup hasDrop=$hasDrop '
      'rawDropAddress="$dropAddress" showingText="$drop" '
      'usingPlaceholder=$usingPlaceholder',
    );

    if (!hasDrop) {
      _mapLog(
        '[INFO] ❌ reason delivery address not showing: hasDrop=false '
        '(drop LatLng was not passed to OrderMapCard)',
      );
    } else if (usingPlaceholder) {
      _mapLog(
        '[INFO] ⚠️ reason delivery text is placeholder: dropAddress '
        'null/empty after parse',
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3.5),
        vertical: context.hp(1.5),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasPickup)
                  Row(
                    children: [
                      _node(context, Icons.warehouse_rounded, pickupColor),
                      SizedBox(width: context.wp(3)),
                      Expanded(child: _label(context, 'PICKUP', pickupName)),
                    ],
                  ),
                if (hasPickup && hasDrop)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: context.wp(4.2),
                        top: 3,
                        bottom: 3,
                      ),
                      child: Column(
                        children: List.generate(
                          3,
                          (_) => Container(
                            margin: const EdgeInsets.symmetric(vertical: 1.5),
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                              color: theme.textSecondary.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (hasDrop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _node(context, Icons.home_rounded, dropColor),
                      SizedBox(width: context.wp(3)),
                      Expanded(
                        child: _label(context, 'DELIVERY', drop, lines: 2),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (hasPickup && hasDrop && distanceKm > 0) ...[
            SizedBox(width: context.wp(2.5)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(1.1),
              ),
              decoration: BoxDecoration(
                color: theme.navy.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.near_me_rounded,
                      size: context.sp(16), color: theme.navy),
                  SizedBox(height: context.hp(0.4)),
                  Text(
                    distanceKm < 0.1
                        ? '< 0.1 km'
                        : '≈ ${distanceKm.toStringAsFixed(1)} km',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w800,
                      color: theme.navy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
