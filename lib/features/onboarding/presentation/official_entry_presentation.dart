import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_os/core/services/local_system_handoff.dart';
import 'package:life_os/features/onboarding/presentation/cosmic_dawn_splash.dart';

/// Keeps the admitted app mounted across Android entries. Presentation has no
/// session authority and leaves both the app lock and private module locks active.
class OfficialEntryPresentation extends StatefulWidget {
  const OfficialEntryPresentation({
    required this.child,
    this.nativeLifecycle = false,
    super.key,
  });

  static const duration = Duration(milliseconds: 5000);
  final Widget? child;
  final bool nativeLifecycle;

  @override
  State<OfficialEntryPresentation> createState() =>
      _OfficialEntryPresentationState();
}

/// Identifies a visual reveal for the currently mounted application.
class OfficialEntryReveal extends InheritedWidget {
  const OfficialEntryReveal({
    required this.epoch,
    required super.child,
    super.key,
  });

  final int? epoch;

  static int? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OfficialEntryReveal>()?.epoch;

  @override
  bool updateShouldNotify(OfficialEntryReveal oldWidget) =>
      epoch != oldWidget.epoch;
}

class _OfficialEntryPresentationState extends State<OfficialEntryPresentation>
    with WidgetsBindingObserver {
  static const _host = MethodChannel('lifeos.official_local_entry');
  Timer? _timer;
  Stopwatch? _visible;
  bool _didReportEnd = false;
  bool _background = false;
  bool _prepareFrame = false;
  bool _presenting = true;
  int _entry = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.nativeLifecycle) {
      _host.setMethodCallHandler((call) async {
        switch (call.method) {
          case 'background':
            didChangeAppLifecycleState(AppLifecycleState.hidden);
          case 'foreground':
            didChangeAppLifecycleState(AppLifecycleState.resumed);
          default:
            throw MissingPluginException();
        }
      });
    }
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _background =
        lifecycle == AppLifecycleState.hidden ||
        lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.detached;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      LocalSystemHandoff.clear();
      if (_background) setState(() => _background = false);
      return;
    }
    if (_background ||
        (state != AppLifecycleState.hidden &&
            state != AppLifecycleState.paused)) {
      return;
    }
    final expectedHandoff = LocalSystemHandoff.consumeBackground();
    _timer?.cancel();
    _timer = null;
    _visible = null;
    _didReportEnd = false;
    setState(() {
      _background = true;
      _prepareFrame = false;
      if (!expectedHandoff) {
        _entry++;
        _presenting = true;
      }
    });
  }

  void _armAfterPainting() {
    if (_prepareFrame || _timer != null || _background || !_presenting) return;
    _prepareFrame = true;
    final entry = _entry;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _background || _entry != entry || !_presenting) return;
      _prepareFrame = false;
      if (widget.nativeLifecycle) {
        _visible = Stopwatch()..start();
        debugPrint('LIFE_OS_ENTRY_FRAME entry=$entry');
      }
      _timer = Timer(OfficialEntryPresentation.duration, () {
        _timer = null;
        if (mounted && !_background && _entry == entry) {
          setState(() => _presenting = false);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (widget.nativeLifecycle) _host.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    LocalSystemHandoff.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _armAfterPainting();
    final covered = _presenting || widget.child == null;
    final visible = _visible;
    if (!covered && visible != null && !_didReportEnd) {
      _didReportEnd = true;
      final entry = _entry;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _background || _entry != entry) return;
        debugPrint(
          'LIFE_OS_ENTRY_END entry=$entry visibleMs=${visible.elapsedMilliseconds}',
        );
        visible.stop();
      });
    }
    return Stack(
      alignment: Alignment.topLeft,
      fit: StackFit.expand,
      children: [
        if (widget.child case final child?)
          Offstage(
            offstage: covered,
            child: ExcludeFocus(
              excluding: covered,
              child: TickerMode(
                enabled: !covered,
                child: OfficialEntryReveal(
                  epoch: covered || _background ? null : _entry,
                  child: child,
                ),
              ),
            ),
          ),
        if (covered)
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(useMaterial3: true),
            home: CosmicDawnSplash(key: ValueKey(_entry)),
          ),
      ],
    );
  }
}
