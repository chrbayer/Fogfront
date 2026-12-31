import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'camera.dart';

/// Tells next to the mouse pointer what is on a field once the pointer rests
/// there. Fingers never see it.
class FieldHint extends StatefulWidget {
  const FieldHint({
    super.key,
    required this.camera,
    required this.describe,
    required this.child,
  });

  final MapCamera camera;
  final String? Function(int pos) describe;
  final Widget child;

  @override
  State<FieldHint> createState() => _FieldHintState();
}

class _FieldHintState extends State<FieldHint> {
  static const _rest = Duration(milliseconds: 450);

  Timer? _timer;
  Offset _at = Offset.zero;
  int? _field;
  String? _text;

  @override
  void initState() {
    super.initState();
    widget.camera.addListener(_hide);
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.camera.removeListener(_hide);
    super.dispose();
  }

  void _hide() {
    _timer?.cancel();
    _field = null;
    if (_text != null) setState(() => _text = null);
  }

  void _moved(Offset at) {
    final field = widget.camera.posAt(at);
    if (field == _field) return;
    _hide();
    _field = field;
    if (field == null) return;
    _timer = Timer(_rest, () {
      final text = widget.describe(field);
      if (text == null || text.isEmpty) return;
      setState(() {
        _at = at;
        _text = text;
      });
    });
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onHover: (e) => _moved(e.localPosition),
    onExit: (_) => _hide(),
    child: Listener(
      // Whoever clicks has read enough.
      onPointerDown: (_) => _hide(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_text case final text?)
            IgnorePointer(
              child: CustomSingleChildLayout(
                delegate: _Beside(_at),
                child: Material(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      text,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Below and to the right of the pointer, or on the other side if there is no
/// room.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside(this.at);
  final Offset at;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: constraints.maxWidth.clamp(0, 280),
        maxHeight: constraints.maxHeight,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    at.dx + 16 + childSize.width > size.width
        ? (at.dx - 8 - childSize.width).clamp(0, double.infinity)
        : at.dx + 16,
    at.dy + 20 + childSize.height > size.height
        ? (at.dy - 8 - childSize.height).clamp(0, double.infinity)
        : at.dy + 20,
  );

  @override
  bool shouldRelayout(_Beside old) => old.at != at;
}
