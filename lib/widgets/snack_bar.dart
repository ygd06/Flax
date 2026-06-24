import 'package:flutter/material.dart';

enum AppSnackType { error, success, warning, info }

void showTopSnackBar(BuildContext context, {required String message, AppSnackType type = AppSnackType.error, Duration duration = const Duration(seconds: 3), String? actionLabel, VoidCallback? onAction}) {
  final cfg = _snackConfig(type);
  final overlay = Overlay.of(context);

  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) => SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _AnimatedSnackBody(
            message: message,
            bg: cfg.bg,
            border: cfg.border,
            fg: cfg.fg,
            icon: cfg.icon,
            duration: duration,
            actionLabel: actionLabel,
            onAction: onAction,
            onClose: () {
              if (entry.mounted) entry.remove();
            },
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
}

class _AnimatedSnackBody extends StatefulWidget {
  final String message;
  final Color bg, border, fg;
  final IconData icon;
  final Duration duration;
  final VoidCallback onClose;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _AnimatedSnackBody({required this.message, required this.bg, required this.border, required this.fg, required this.icon, required this.onClose, required this.duration, this.actionLabel, this.onAction});

  @override
  State<_AnimatedSnackBody> createState() => _AnimatedSnackBodyState();
}

class _AnimatedSnackBodyState extends State<_AnimatedSnackBody> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 400), reverseDuration: const Duration(milliseconds: 250));

  late final Animation<double> _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -0.4), // slide in from above
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack));

  @override
  void initState() {
    super.initState();
    _c.forward();

    Future.delayed(widget.duration, () async {
      if (mounted) {
        await _c.reverse();
        if (mounted) widget.onClose();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snack = Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.up,
      onDismissed: (_) => widget.onClose(),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: widget.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: widget.border, width: 1.2),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.fg, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.message,
                  style: TextStyle(color: widget.fg, fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              if (widget.actionLabel != null && widget.onAction != null)
                TextButton(
                  onPressed: widget.onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: widget.fg,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  child: Text(widget.actionLabel!),
                ),
            ],
          ),
        ),
      ),
    );

    return SlideTransition(
      position: _slide,
      child: FadeTransition(opacity: _fade, child: snack),
    );
  }
}

class _SnackCfg {
  final Color bg, border, fg;
  final IconData icon;
  _SnackCfg(this.bg, this.border, this.fg, this.icon);
}

_SnackCfg _snackConfig(AppSnackType type) {
  switch (type) {
    case AppSnackType.success:
      return _SnackCfg(Colors.green.shade50, Colors.green.shade200, Colors.green.shade700, Icons.check_circle_outline);
    case AppSnackType.warning:
      return _SnackCfg(Colors.amber.shade50, Colors.amber.shade200, Colors.amber.shade800, Icons.warning_amber_rounded);
    case AppSnackType.info:
      return _SnackCfg(Colors.blue.shade50, Colors.blue.shade200, Colors.blue.shade700, Icons.info_outline);
    case AppSnackType.error:
      return _SnackCfg(Colors.red.shade50, Colors.red.shade200, Colors.red.shade700, Icons.error_outline);
  }
}
