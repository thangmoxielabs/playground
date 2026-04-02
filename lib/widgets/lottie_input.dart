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
      value: 'upload',
      tabs: [
        ShadTab(
          value: 'upload',
          child: const Text('Upload File'),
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
          child: const Text('Paste JSON'),
          content: ShadCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 160,
                    child: ShadTextarea(
                      controller: _textController,
                      placeholder: const Text('Paste Lottie JSON here...'),
                    ),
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
