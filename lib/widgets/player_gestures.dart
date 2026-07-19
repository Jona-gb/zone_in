import 'package:flutter/material.dart';
import 'package:flutter_volume_controller/flutter_volume_controller.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:animate_do/animate_do.dart';

class PlayerGestures extends StatefulWidget {
  final Widget child;
  final Function(Duration) onSeek;
  final Duration currentPosition;
  final Duration totalDuration;
  final bool isLocked;

  const PlayerGestures({
    super.key,
    required this.child,
    required this.onSeek,
    required this.currentPosition,
    required this.totalDuration,
    this.isLocked = false,
  });

  @override
  State<PlayerGestures> createState() => _PlayerGesturesState();
}

class _PlayerGesturesState extends State<PlayerGestures> {
  String _overlayText = "";
  IconData _overlayIcon = Icons.volume_up;
  bool _showOverlay = false;

  void _hideOverlay() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _showOverlay = false);
    });
  }

  void _showGestureStatus(String text, IconData icon) {
    setState(() {
      _overlayText = text;
      _overlayIcon = icon;
      _showOverlay = true;
    });
    _hideOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) {
        if (widget.isLocked) return;
        final screenWidth = MediaQuery.of(context).size.width;
        if (details.globalPosition.dx < screenWidth / 2) {
          // Backward 10s
          final newPos = widget.currentPosition - const Duration(seconds: 10);
          widget.onSeek(newPos < Duration.zero ? Duration.zero : newPos);
          _showGestureStatus("-10s", Icons.replay_10);
        } else {
          // Forward 10s
          final newPos = widget.currentPosition + const Duration(seconds: 10);
          widget.onSeek(newPos > widget.totalDuration ? widget.totalDuration : newPos);
          _showGestureStatus("+10s", Icons.forward_10);
        }
      },
      onHorizontalDragUpdate: (details) {
        if (widget.isLocked) return;
        final delta = details.primaryDelta ?? 0;
        if (delta == 0) return;

        final sensitivity = 0.5; // Seconds per pixel
        final seekSeconds = (delta * sensitivity).toInt();
        final newPos = widget.currentPosition + Duration(seconds: seekSeconds);
        
        final clampedPos = newPos < Duration.zero 
            ? Duration.zero 
            : (newPos > widget.totalDuration ? widget.totalDuration : newPos);

        widget.onSeek(clampedPos);
        
        String timeText = "${clampedPos.inMinutes}:${(clampedPos.inSeconds % 60).toString().padLeft(2, '0')}";
        _showGestureStatus(timeText, delta > 0 ? Icons.fast_forward : Icons.fast_rewind);
      },
      onVerticalDragUpdate: (details) async {
        if (widget.isLocked) return;
        final screenWidth = MediaQuery.of(context).size.width;
        final delta = -details.delta.dy / 200; // Sensitivity

        if (details.globalPosition.dx < screenWidth / 2) {
          // Brightness (Left)
          final current = await ScreenBrightness().application;
          final newVal = (current + delta).clamp(0.0, 1.0);
          await ScreenBrightness().setApplicationScreenBrightness(newVal);
          _showGestureStatus("${(newVal * 100).toInt()}%", Icons.brightness_6);
        } else {
          // Volume (Right)
          final current = await FlutterVolumeController.getVolume() ?? 0.5;
          final newVal = (current + delta).clamp(0.0, 1.0);
          await FlutterVolumeController.setVolume(newVal);
          _showGestureStatus("${(newVal * 100).toInt()}%", Icons.volume_up);
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          widget.child,
          if (_showOverlay)
            IgnorePointer(
              child: ZoomIn(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_overlayIcon, color: Colors.white, size: 40),
                      const SizedBox(height: 10),
                      Text(_overlayText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
