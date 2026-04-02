import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'widgets/lottie_input.dart';
import 'widgets/lottie_display.dart';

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
              Expanded(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: LottieDisplay(lottieData: _lottieData!),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
