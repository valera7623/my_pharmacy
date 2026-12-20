import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_providers.dart';
import 'permission_explain.dart';
import 'ui_kit.dart';

/// Кнопка голосового ввода. Показывает понятное сообщение, если микрофон недоступен.
class VoiceListenButton extends ConsumerStatefulWidget {
  const VoiceListenButton({
    super.key,
    required this.label,
    required this.onText,
  });

  final String label;
  final ValueChanged<String> onText;

  @override
  ConsumerState<VoiceListenButton> createState() => _VoiceListenButtonState();
}

class _VoiceListenButtonState extends ConsumerState<VoiceListenButton> {
  bool _listening = false;

  Future<void> _listen() async {
    if (_listening) {
      await ref.read(speechServiceProvider).stop();
      setState(() => _listening = false);
      return;
    }
    final explained = await explainPermission(
      context,
      ref,
      PermissionKind.microphone,
    );
    if (!explained || !mounted) {
      return;
    }
    setState(() => _listening = true);
    final speech = ref.read(speechServiceProvider);
    final text = await speech.listenOnce();
    if (!mounted) {
      return;
    }
    setState(() => _listening = false);
    if (text == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Не удалось распознать речь. Проверьте микрофон или введите значение вручную.',
          ),
        ),
      );
      return;
    }
    widget.onText(text);
  }

  @override
  Widget build(BuildContext context) {
    return LargeOutlinedButton(
      label: _listening ? 'Слушаю… Нажмите, чтобы остановить' : widget.label,
      icon: _listening ? Icons.hearing : Icons.mic,
      onPressed: _listen,
    );
  }
}
