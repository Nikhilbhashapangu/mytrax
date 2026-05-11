import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SlideToUnlockButton extends StatefulWidget {
  final VoidCallback onUnlock;
  final String text;
  final Color backgroundColor;
  final Color sliderColor;
  final Color textColor;
  final IconData icon;
  final bool enabled;

  const SlideToUnlockButton({
    Key? key,
    required this.onUnlock,
    this.text = 'Slide to unlock',
    this.backgroundColor = const Color(0xFFFFC107),
    this.sliderColor = Colors.white,
    this.textColor = Colors.black,
    this.icon = Icons.lock_open,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<SlideToUnlockButton> createState() => _SlideToUnlockButtonState();
}

class _SlideToUnlockButtonState extends State<SlideToUnlockButton>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0;
  bool _unlocked = false;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  static const double sliderSize = 50;
  static const double containerHeight = 60;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _resetAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
    )..addListener(() {
        setState(() {
          _dragPosition = _resetAnimation.value;
        });
      });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (!widget.enabled || _unlocked) return;

    setState(() {
      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details, double maxDrag) {
    if (!widget.enabled || _unlocked) return;

    
    if (_dragPosition > maxDrag * 0.8) {
      
      setState(() {
        _dragPosition = maxDrag;
        _unlocked = true;
      });

      
      HapticFeedback.mediumImpact();

      
      Future.delayed(Duration(milliseconds: 200), () {
        widget.onUnlock();
        
        Future.delayed(Duration(milliseconds: 300), () {
          if (mounted) {
            setState(() {
              _unlocked = false;
              _dragPosition = 0;
            });
          }
        });
      });
    } else {
      
      _resetAnimation = Tween<double>(
        begin: _dragPosition,
        end: 0,
      ).animate(
        CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
      );
      _resetController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - sliderSize - 8;
        final progress = maxDrag > 0 ? _dragPosition / maxDrag : 0;

        return Container(
          height: containerHeight,
          decoration: BoxDecoration(
            gradient: widget.enabled
                ? LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      widget.backgroundColor,
                      widget.backgroundColor.withOpacity(0.7),
                    ],
                    stops: [progress.toDouble(), progress.toDouble()],
                  )
                : null,
            color: widget.enabled ? null : Colors.grey[800],
            borderRadius: BorderRadius.circular(containerHeight / 2),
            boxShadow: widget.enabled
                ? [
                    BoxShadow(
                      color: widget.backgroundColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Stack(
            children: [
              
              Center(
                child: AnimatedOpacity(
                  opacity: progress < 0.5 ? 1.0 : 0.0,
                  duration: Duration(milliseconds: 200),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.icon,
                        color: widget.enabled
                            ? widget.textColor.withOpacity(0.8)
                            : Colors.white70,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        widget.text,
                        style: TextStyle(
                          color: widget.enabled
                              ? widget.textColor.withOpacity(0.8)
                              : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              
              if (_unlocked)
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 300),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 32,
                        ),
                      );
                    },
                  ),
                ),

              
              AnimatedPositioned(
                duration:
                    _unlocked ? Duration(milliseconds: 200) : Duration.zero,
                left: _dragPosition + 4,
                top: 5,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) =>
                      _onHorizontalDragUpdate(details, maxDrag),
                  onHorizontalDragEnd: (details) =>
                      _onHorizontalDragEnd(details, maxDrag),
                  child: Container(
                    width: sliderSize,
                    height: sliderSize,
                    decoration: BoxDecoration(
                      color: widget.enabled
                          ? widget.sliderColor
                          : Colors.grey[700],
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: Duration(milliseconds: 200),
                        child: Icon(
                          _unlocked
                              ? Icons.check
                              : (progress > 0.5
                                  ? Icons.double_arrow
                                  : Icons.chevron_right),
                          key: ValueKey(_unlocked
                              ? 'check'
                              : (progress > 0.5 ? 'arrow' : 'chevron')),
                          color: widget.enabled
                              ? widget.backgroundColor
                              : Colors.white54,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
