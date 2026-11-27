import 'package:flutter/material.dart';

/// Custom loading animation widget
class LoadingAnimation extends StatefulWidget {
  final AnimationController? controller;

  const LoadingAnimation({this.controller});

  @override
  State<LoadingAnimation> createState() => _LoadingAnimationState();
}

class _LoadingAnimationState extends State<LoadingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _internalController;

  @override
  void initState() {
    super.initState();
    _internalController = widget.controller ??
        AnimationController(
          vsync: this,
          duration: Duration(seconds: 2),
        )
      ..repeat();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _internalController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  child: AnimatedBuilder(
                    animation: _internalController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _internalController.value * 2 * 3.14,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.eco,
                                size: 50,
                                color: Colors.green.withOpacity(0.5)),
                            Positioned(
                              top: 0,
                              child: Icon(Icons.eco,
                                  size: 30, color: Colors.green.shade300),
                            ),
                            Positioned(
                              bottom: 0,
                              child: Icon(Icons.eco,
                                  size: 30, color: Colors.green.shade700),
                            ),
                            Positioned(
                              left: 0,
                              child: Icon(Icons.eco,
                                  size: 30, color: Colors.green.shade500),
                            ),
                            Positioned(
                              right: 0,
                              child: Icon(Icons.eco,
                                  size: 30, color: Colors.green.shade600),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Analyse en cours...',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Veuillez patienter',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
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
