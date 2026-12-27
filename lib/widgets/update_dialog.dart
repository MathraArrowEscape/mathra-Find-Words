import 'package:flutter/material.dart';

import '../services/native.dart';
import '../services/update_service.dart';

/// Checks GitHub. With [silent] nothing is shown unless an update exists.
Future<void> checkForUpdate(BuildContext context, {bool silent = false}) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String m) => messenger.showSnackBar(SnackBar(content: Text(m)));
  try {
    if (!silent) say('Checking for updates...');
    final info = await UpdateService.check();
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    if (info == null) {
      if (!silent) say('ඔයා අලුත්ම version එකේ ඉන්නේ ✅');
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UpdateDialog(info),
    );
  } catch (e) {
    if (!silent) say('Update check failed. Internet එක බලන්න.');
  }
}

class _UpdateDialog extends StatefulWidget {
  final UpdateInfo info;

  const _UpdateDialog(this.info);

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  double? _progress;
  String? _path;
  String? _message;

  Future<void> _update() async {
    try {
      if (_path == null) {
        setState(() {
          _progress = 0;
          _message = null;
        });
        _path = await UpdateService.download(widget.info, (p) {
          if (mounted) setState(() => _progress = p);
        });
      }
      final started = await Native.installApk(_path!);
      if (!mounted) return;
      setState(() {
        _progress = null;
        _message = started
            ? 'Install screen එකේ "Update" ඔබන්න.'
            : '"Install unknown apps" allow කරලා ආපහු ඇවිත් INSTALL ඔබන්න.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _progress = null;
        _message = 'Download/Install failed. ආපහු try කරන්න.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _progress != null;
    return AlertDialog(
      icon: const Icon(Icons.system_update_rounded, size: 40),
      title: Text('New update v${widget.info.version}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.info.notes.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 160),
              child: SingleChildScrollView(child: Text(widget.info.notes)),
            ),
          const SizedBox(height: 12),
          if (busy) ...[
            LinearProgressIndicator(value: _progress, minHeight: 10),
            const SizedBox(height: 6),
            Text('${(_progress! * 100).clamp(0, 100).round()}%'),
          ],
          if (_message != null) Text(_message!, textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('LATER')),
        FilledButton(onPressed: busy ? null : _update, child: Text(_path == null ? 'UPDATE NOW' : 'INSTALL')),
      ],
    );
  }
}
