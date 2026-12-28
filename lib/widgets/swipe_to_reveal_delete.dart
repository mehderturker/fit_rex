import 'package:flutter/material.dart';

class SwipeToRevealDelete extends StatefulWidget {
  final Widget child;
  final VoidCallback onDelete;
  final double borderRadius;

  const SwipeToRevealDelete({
    super.key,
    required this.child,
    required this.onDelete,
    this.borderRadius = 16,
  });

  @override
  State<SwipeToRevealDelete> createState() => _SwipeToRevealDeleteState();
}

class _SwipeToRevealDeleteState extends State<SwipeToRevealDelete> {
  static const double _revealWidth = 78;
  double _offset = 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        children: [
          if (_offset < -1)
            Positioned.fill(
              child: Container(
                alignment: Alignment.centerRight,
                color: const Color(0xFF7A1E26),
                child: SizedBox(
                  width: _revealWidth,
                  height: double.infinity,
                  child: InkWell(
                    onTap: () {
                      setState(() => _offset = 0);
                      widget.onDelete();
                    },
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            color: Colors.white, size: 20),
                        SizedBox(height: 2),
                        Text('Sil',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          GestureDetector(
            onHorizontalDragUpdate: (details) {
              setState(() {
                _offset = (_offset + details.delta.dx).clamp(-_revealWidth, 0.0);
              });
            },
            onHorizontalDragEnd: (_) {
              setState(() {
                _offset = _offset < -_revealWidth / 2 ? -_revealWidth : 0;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              transform: Matrix4.translationValues(_offset, 0, 0),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
