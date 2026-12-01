import 'dart:async';

import 'package:flutter/material.dart';

/// Wraps a [GoogleMap] so that only one map platform view is ever alive.
///
/// The Android google_maps_flutter implementation natively kills the app
/// ("Lost connection to device", no Dart exception) when:
///  * two GoogleMap widgets are mounted at the same time (e.g. pushing a map
///    route while a map preview is still on screen), or
///  * a map platform view is created while a route transition is running.
///
/// SafeGoogleMap keeps a global, most-recently-requested owner of a single
/// "map session" and fixes both cases:
///  * when a new SafeGoogleMap mounts it takes over the session and every
///    other instance is immediately replaced with a placeholder, so its
///    platform view is disposed before the new map is created;
///  * the actual GoogleMap is created only after [creationDelay] so it never
///    happens during a route transition;
///  * every activation gets a unique map key so the platform view is always
///    freshly created;
///  * when the owner is popped/disposed, the previous instance (still
///    mounted below in the route stack) is granted the session again.
///
/// Call [SafeGoogleMap.quiesceAll] right before pushing another route that
/// contains a map, so the current map is disposed early.
class SafeGoogleMap extends StatefulWidget {
  const SafeGoogleMap({
    super.key,
    required this.mapBuilder,
    this.placeholder,
    this.creationDelay = const Duration(milliseconds: 400),
  });

  /// Builds the actual GoogleMap. The provided [mapKey] must be passed to
  /// the GoogleMap widget — it uniquely identifies this map activation.
  final Widget Function(BuildContext context, Key mapKey) mapBuilder;

  /// Shown while no map may be mounted (before creation / after revoke).
  final Widget? placeholder;

  /// How long to wait after the map is granted the session before creating
  /// the platform view (lets route transitions settle).
  final Duration creationDelay;

  /// Immediately revokes every mounted map. Call before pushing a route
  /// that contains its own map so the old platform view is disposed
  /// before the transition starts.
  static void quiesceAll() => SafeGoogleMapState._schedulePump();

  @override
  State<SafeGoogleMap> createState() => SafeGoogleMapState();
}

class SafeGoogleMapState extends State<SafeGoogleMap> {
  static final List<SafeGoogleMapState> _queue = <SafeGoogleMapState>[];
  static SafeGoogleMapState? _owner;
  static int _mapSeq = 0;
  static bool _pumpScheduled = false;

  bool _granted = false;
  bool _showMap = false;
  int _mapId = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _queue.add(this);
    _schedulePump();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _queue.remove(this);
    if (_owner == this) _owner = null;
    _schedulePump();
    super.dispose();
  }

  static void _schedulePump() {
    if (_pumpScheduled) return;
    _pumpScheduled = true;
    // setState during build is illegal, so always run the pump after the
    // current frame has been rendered.
    WidgetsBinding.instance.addPostFrameCallback((_) => _pump());
  }

  static void _pump() {
    _pumpScheduled = false;
    _queue.removeWhere((s) => !s.mounted);
    final next = _queue.isEmpty ? null : _queue.last;
    final previous = _owner;
    _owner = next;
    if (previous != null && previous != next && previous.mounted) {
      previous._revoke();
    }
    next?._grant();
  }

  void _revoke() {
    if (!_showMap && !_granted) return;
    _timer?.cancel();
    _granted = false;
    if (_showMap) {
      _showMap = false;
      setState(() {});
    }
  }

  void _grant() {
    if (_granted) return;
    _granted = true;
    _mapId = ++_mapSeq;
    _timer?.cancel();
    _timer = Timer(widget.creationDelay, () {
      if (!mounted || !_granted || _owner != this) return;
      setState(() => _showMap = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_showMap) {
      return widget.placeholder ??
          const ColoredBox(color: Color(0xFFF1F5F9), child: SizedBox.expand());
    }
    return widget.mapBuilder(context, ValueKey<int>(_mapId));
  }
}
