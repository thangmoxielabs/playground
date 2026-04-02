# Lottie Playground Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter web app that loads Lottie JSON (via file upload or paste) and displays it with debug controls, styled with shadcn_ui, hosted on GitHub Pages.

**Architecture:** Single-page app with three sections: input (tabs for upload/paste), display (Lottie animation in a card), and controls (play/pause, speed, loop, scrubber, info). State managed via StatefulWidget — no need for a state management library for this scope.

**Tech Stack:** Flutter web, shadcn_ui ^0.52.0, lottie ^3.3.2, file_picker ^8.0.0

---

### Task 1: Add dependencies and configure ShadApp

**Files:**
- Modify: `pubspec.yaml`
- Modify: `lib/main.dart`

- [ ] **Step 1: Update pubspec.yaml**

Replace the `dependencies` section in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  shadcn_ui: ^0.52.0
  lottie: ^3.3.2
  file_picker: ^8.0.0
```

- [ ] **Step 2: Run flutter pub get**

```bash
cd ~/Workspace/playground && flutter pub get
```

- [ ] **Step 3: Replace lib/main.dart with ShadApp shell**

Replace `lib/main.dart` entirely:

```dart
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  runApp(const PlaygroundApp());
}

class PlaygroundApp extends StatefulWidget {
  const PlaygroundApp({super.key});

  @override
  State<PlaygroundApp> createState() => _PlaygroundAppState();
}

class _PlaygroundAppState extends State<PlaygroundApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      themeMode: _themeMode,
      theme: ShadThemeData(
        brightness: Brightness.light,
        colorScheme: const ShadSlateColorScheme.light(),
      ),
      darkTheme: ShadThemeData(
        brightness: Brightness.dark,
        colorScheme: const ShadSlateColorScheme.dark(),
      ),
      home: LottiePlaygroundPage(onToggleTheme: _toggleTheme),
    );
  }
}

class LottiePlaygroundPage extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const LottiePlaygroundPage({super.key, required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Lottie Playground'),
      ),
    );
  }
}
```

- [ ] **Step 4: Verify it builds for web**

```bash
cd ~/Workspace/playground && flutter build web --base-href /playground/
```

Expected: Build succeeds.

- [ ] **Step 5: Commit**

```bash
cd ~/Workspace/playground
git add pubspec.yaml pubspec.lock lib/main.dart
git commit -m "Add shadcn_ui, lottie, file_picker deps and ShadApp shell"
```

---

### Task 2: Build the input section (upload + paste tabs)

**Files:**
- Create: `lib/widgets/lottie_input.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: Create lib/widgets/lottie_input.dart**

```dart
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LottieInput extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onLottieLoaded;

  const LottieInput({super.key, required this.onLottieLoaded});

  @override
  State<LottieInput> createState() => _LottieInputState();
}

class _LottieInputState extends State<LottieInput> {
  final _textController = TextEditingController();

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      final jsonString = utf8.decode(result.files.single.bytes!);
      _loadJson(jsonString);
    }
  }

  void _loadFromPaste() {
    _loadJson(_textController.text);
  }

  void _loadJson(String jsonString) {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      widget.onLottieLoaded(data);
    } catch (e) {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          title: const Text('Invalid JSON'),
          description: Text('Could not parse Lottie JSON: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadTabs<String>(
      defaultValue: 'upload',
      tabs: [
        ShadTab(
          value: 'upload',
          text: const Text('Upload File'),
          content: ShadCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.upload, size: 48),
                  const SizedBox(height: 12),
                  const Text('Select a Lottie JSON file'),
                  const SizedBox(height: 12),
                  ShadButton(
                    onPressed: _pickFile,
                    leading: const Icon(LucideIcons.file),
                    child: const Text('Choose File'),
                  ),
                ],
              ),
            ),
          ),
        ),
        ShadTab(
          value: 'paste',
          text: const Text('Paste JSON'),
          content: ShadCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadTextarea(
                    controller: _textController,
                    placeholder: const Text('Paste Lottie JSON here...'),
                    minLines: 5,
                    maxLines: 10,
                  ),
                  const SizedBox(height: 12),
                  ShadButton(
                    onPressed: _loadFromPaste,
                    leading: const Icon(LucideIcons.play),
                    child: const Text('Load'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Wire LottieInput into main.dart**

Replace `LottiePlaygroundPage` in `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'widgets/lottie_input.dart';

// ... PlaygroundApp stays the same ...

class LottiePlaygroundPage extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const LottiePlaygroundPage({super.key, required this.onToggleTheme});

  @override
  State<LottiePlaygroundPage> createState() => _LottiePlaygroundPageState();
}

class _LottiePlaygroundPageState extends State<LottiePlaygroundPage> {
  Map<String, dynamic>? _lottieData;

  void _onLottieLoaded(Map<String, dynamic> data) {
    setState(() {
      _lottieData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lottie Playground',
                    style: ShadTheme.of(context).textTheme.h3),
                ShadButton.ghost(
                  onPressed: widget.onToggleTheme,
                  leading: const Icon(LucideIcons.sunMoon),
                  child: const Text('Theme'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: LottieInput(onLottieLoaded: _onLottieLoaded),
            ),
            const SizedBox(height: 16),
            if (_lottieData != null)
              const Text('Animation loaded! (display coming next)'),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Verify it builds**

```bash
cd ~/Workspace/playground && flutter build web --base-href /playground/
```

- [ ] **Step 4: Commit**

```bash
cd ~/Workspace/playground
git add lib/
git commit -m "Add Lottie input widget with upload and paste tabs"
```

---

### Task 3: Build the Lottie display and animation controller

**Files:**
- Create: `lib/widgets/lottie_display.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: Create lib/widgets/lottie_display.dart**

```dart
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
```

- [ ] **Step 2: Wire LottieDisplay into main.dart**

In `_LottiePlaygroundPageState.build`, replace the `if (_lottieData != null)` section:

```dart
if (_lottieData != null)
  Expanded(
    child: SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: LottieDisplay(lottieData: _lottieData!),
      ),
    ),
  ),
```

Add the import at the top of `lib/main.dart`:
```dart
import 'widgets/lottie_display.dart';
```

- [ ] **Step 3: Verify it builds**

```bash
cd ~/Workspace/playground && flutter build web --base-href /playground/
```

- [ ] **Step 4: Commit**

```bash
cd ~/Workspace/playground
git add lib/
git commit -m "Add Lottie display with debug controls and info panel"
```

---

### Task 4: Deploy to GitHub Pages

**Files:**
- None new — this is a deploy task

- [ ] **Step 1: Build for web**

```bash
cd ~/Workspace/playground && flutter build web --base-href /playground/
```

- [ ] **Step 2: Create gh-pages branch and deploy**

```bash
cd ~/Workspace/playground
git push origin main
git checkout --orphan gh-pages
git rm -rf .
cp -r build/web/* .
git add .
git commit -m "Deploy to GitHub Pages"
git push -u origin gh-pages
git checkout main
```

- [ ] **Step 3: Enable GitHub Pages**

```bash
gh api repos/thangmoxielabs/playground/pages -X POST -f source.branch=gh-pages -f source.path=/ 2>/dev/null || \
gh api repos/thangmoxielabs/playground/pages -X PUT -f source.branch=gh-pages -f source.path=/
```

- [ ] **Step 4: Verify deployment**

The site should be live at: `https://thangmoxielabs.github.io/playground/`

```bash
echo "Site URL: https://thangmoxielabs.github.io/playground/"
```

- [ ] **Step 5: Commit any remaining changes on main**

```bash
cd ~/Workspace/playground && git push origin main
```
