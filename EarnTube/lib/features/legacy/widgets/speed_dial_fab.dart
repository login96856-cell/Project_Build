// dart, flutter, lib/widgets/speed_dial_fab.dart
import 'package:flutter/material.dart';

class SpeedDialAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  SpeedDialAction({required this.icon, required this.label, required this.onTap});
}

class SpeedDialFab extends StatefulWidget {
  final bool open;
  final ValueChanged<bool> onToggle;
  final List<SpeedDialAction> actions;
  const SpeedDialFab({super.key, required this.open, required this.onToggle, required this.actions});

  @override
  State<SpeedDialFab> createState() => _SpeedDialFabState();
}

class _SpeedDialFabState extends State<SpeedDialFab> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void didUpdateWidget(covariant SpeedDialFab old) {
    super.didUpdateWidget(old);
    if (widget.open && !old.open) _ctrl.forward();
    if (!widget.open && old.open) _ctrl.reverse();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.bottomCenter,
      children: [
        if (widget.open)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => widget.onToggle(false),
              child: Container(color: Colors.black54),
            ),
          ),
        Positioned(
          bottom: 90,
          // Opacity(0) still hit-tests its child, so a closed dial would
          // otherwise swallow taps meant for whatever sits behind it.
          child: IgnorePointer(
            ignoring: !widget.open,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < widget.actions.length; i++)
                          _buildAction(widget.actions[i], i),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAction(SpeedDialAction action, int index) {
    final delay = index * 0.08;
    final t = Curves.easeOutBack.transform(
      ((_ctrl.value - delay).clamp(0.0, 1.0 - delay)) / (1.0 - delay).clamp(0.0001, 1.0),
    );
    return Opacity(
      opacity: _ctrl.value.clamp(0.0, 1.0).toDouble(),
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 28),
        child: SizedBox(
          width: 88,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                heroTag: 'speed_dial_${action.label}',
                mini: true,
                onPressed: () {
                  widget.onToggle(false);
                  action.onTap();
                },
                child: Icon(action.icon),
              ),
              const SizedBox(height: 5),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
