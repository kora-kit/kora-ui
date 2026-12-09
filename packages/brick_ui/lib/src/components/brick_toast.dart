import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:brick_ui/src/components/brick_status_banner.dart';
import 'package:brick_ui/src/theme/brick_dark_zone.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_toast_faces.dart';

enum BrickToastPosition { top, bottom }

class BrickToast extends StatelessWidget {
  const new({
    required this.message,
    this.icon,
    this.tone = BrickTone.neutral,
    this.onTap,
    this.island = false,
    this.live = false,
    super.key,
  });

  final String message;
  final IconData? icon;
  final BrickTone tone;
  final VoidCallback? onTap;
  final bool island;
  final bool live;

  static OverlayEntry? _entry;
  static GlobalKey<_ToastHostState>? _host;

  static void show(
    BuildContext context, {
    required String message,
    IconData? icon,
    BrickTone tone = BrickTone.neutral,
    BrickToastPosition position = BrickToastPosition.top,
    Duration? duration,
    bool live = false,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    final motion = context.brick.motion;
    _removeNow();
    final key = GlobalKey<_ToastHostState>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastHost(
        key: key,
        position: position,
        hold: duration ?? motion.celebrate * 3,
        onGone: () => _remove(entry),
        toast: BrickToast(
          message: message,
          icon: icon,
          tone: tone,
          island: position == BrickToastPosition.top,
          live: live,
        ),
      ),
    );
    _entry = entry;
    _host = key;
    overlay.insert(entry);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ),
    );
  }

  static void dismiss() => _host?.currentState?.leave();

  static void _removeNow() {
    final entry = _entry;
    if (entry != null) _remove(entry);
  }

  static void _remove(OverlayEntry entry) {
    if (entry.mounted) entry.remove();
    entry.dispose();
    if (identical(_entry, entry)) {
      _entry = null;
      _host = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final face = island
        ? BrickDarkZone(
            child: _IslandFace(
              message: message,
              icon: icon,
              tone: tone,
              live: live,
            ),
          )
        : _ClassicFace(message: message, icon: icon, tone: tone);
    return GestureDetector(onTap: onTap, child: face);
  }
}

class _ToastHost extends StatefulWidget {
  const new({
    required this.position,
    required this.hold,
    required this.onGone,
    required this.toast,
    super.key,
  });

  final BrickToastPosition position;
  final Duration hold;
  final VoidCallback onGone;
  final BrickToast toast;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  );
  Timer? _timer;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null || _leaving) return;
    final motion = context.brick.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.value = 1;
    } else {
      _controller.animateWith(SpringSimulation(motion.springy, 0, 1, 0));
    }
    final accessible = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    _timer = Timer(accessible ? widget.hold * 2 : widget.hold, leave);
  }

  Future<void> leave() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    final motion = context.brick.motion;
    await _controller.animateTo(
      0,
      duration: motion.standard,
      curve: motion.exit,
    );
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final media = MediaQuery.of(context);
    final top = widget.position == BrickToastPosition.top;
    final gap = tokens.spacing.sm;
    final travel = tokens.spacing.xxxl + (top ? media.padding.top : 0);
    final toast = Semantics(
      container: true,
      liveRegion: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final value = _controller.value;
          return Opacity(
            opacity: value.clamp(0, 1).toDouble(),
            child: Transform.translate(
              offset: Offset(0, (1 - value) * (top ? -travel : travel)),
              child: child,
            ),
          );
        },
        child: BrickToast(
          message: widget.toast.message,
          icon: widget.toast.icon,
          tone: widget.toast.tone,
          island: widget.toast.island,
          live: widget.toast.live,
          onTap: leave,
        ),
      ),
    );
    return Positioned(
      left: tokens.spacing.page,
      right: tokens.spacing.page,
      top: top ? media.padding.top + gap : null,
      bottom: top ? null : media.padding.bottom + media.viewInsets.bottom + gap,
      child: Center(
        child: Material(type: MaterialType.transparency, child: toast),
      ),
    );
  }
}
