import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LottieDisplay extends StatefulWidget {
  final Map<String, dynamic> lottieData;

  const LottieDisplay({super.key, required this.lottieData});

  @override
  State<LottieDisplay> createState() => LottieDisplayState();
}

class LottieDisplayState extends State<LottieDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  LottieComposition? _composition;
  String? _error;
  double _speed = 1.0;
  bool _loop = true;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener(_onAnimationStatus);
    _loadComposition();
  }

  @override
  void didUpdateWidget(covariant LottieDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lottieData != oldWidget.lottieData) {
      _loadComposition();
    }
  }

  void _loadComposition() {
    try {
      final jsonString = jsonEncode(widget.lottieData);
      final bytes = utf8.encode(jsonString);
      LottieComposition.fromBytes(bytes).then((composition) {
        if (mounted) {
          setState(() {
            _composition = composition;
            _error = null;
          });
          _controller.duration = composition.duration;
          _controller.value = 0;
          _play();
        }
      }).catchError((e) {
        if (mounted) {
          setState(() {
            _error = 'Failed to parse Lottie: $e';
            _composition = null;
          });
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to encode JSON: $e';
        _composition = null;
      });
    }
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _loop) {
      _controller.forward(from: 0);
    } else if (status == AnimationStatus.completed) {
      setState(() => _isPlaying = false);
    }
  }

  void _play() {
    _controller.forward(from: _controller.value);
    setState(() => _isPlaying = true);
  }

  void _pause() {
    _controller.stop();
    setState(() => _isPlaying = false);
  }

  void _stop() {
    _controller.stop();
    _controller.value = 0;
    setState(() => _isPlaying = false);
  }

  void _setSpeed(double speed) {
    setState(() => _speed = speed);
    _controller.duration = _composition!.duration * (1 / speed);
    if (_isPlaying) {
      _controller.forward(from: _controller.value);
    }
  }

  void _scrub(double value) {
    _controller.value = value;
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return ShadAlert.destructive(
        title: const Text('Error'),
        description: Text(_error!),
      );
    }

    if (_composition == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final comp = _composition!;
    final jsonSize = utf8.encode(jsonEncode(widget.lottieData)).length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Animation display
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 400,
              height: 400,
              child: Lottie(
                composition: comp,
                controller: _controller,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Playback controls
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Play/Pause/Stop
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShadButton.outline(
                      onPressed: _isPlaying ? _pause : _play,
                      leading: Icon(
                          _isPlaying ? LucideIcons.pause : LucideIcons.play),
                      child: Text(_isPlaying ? 'Pause' : 'Play'),
                    ),
                    const SizedBox(width: 8),
                    ShadButton.outline(
                      onPressed: _stop,
                      leading: const Icon(LucideIcons.square),
                      child: const Text('Stop'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Frame scrubber
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Frame: ${(_controller.value * comp.endFrame).round()} / ${comp.endFrame.round()}',
                              style: ShadTheme.of(context).textTheme.muted,
                            ),
                            Text(
                              '${(_controller.value * 100).toStringAsFixed(1)}%',
                              style: ShadTheme.of(context).textTheme.muted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ShadSlider(
                          initialValue: _controller.value,
                          min: 0,
                          max: 1,
                          onChanged: _scrub,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Speed + Loop
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Speed: ${_speed.toStringAsFixed(2)}x',
                              style: ShadTheme.of(context).textTheme.muted),
                          const SizedBox(height: 4),
                          ShadSlider(
                            initialValue: _speed,
                            min: 0.25,
                            max: 3.0,
                            onChanged: _setSpeed,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ShadSwitch(
                      value: _loop,
                      onChanged: (v) => setState(() => _loop = v),
                      label: const Text('Loop'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Info panel
        ShadCard(
          title: const Text('Animation Info'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _InfoItem(
                    label: 'Duration',
                    value: '${comp.duration.inMilliseconds}ms'),
                _InfoItem(
                    label: 'Frames',
                    value: '${comp.endFrame.round()}'),
                _InfoItem(
                    label: 'FPS',
                    value: '${comp.frameRate.toStringAsFixed(1)}'),
                _InfoItem(
                    label: 'Size',
                    value: '${(jsonSize / 1024).toStringAsFixed(1)} KB'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: ShadTheme.of(context).textTheme.large),
        const SizedBox(height: 4),
        Text(label, style: ShadTheme.of(context).textTheme.muted),
      ],
    );
  }
}
