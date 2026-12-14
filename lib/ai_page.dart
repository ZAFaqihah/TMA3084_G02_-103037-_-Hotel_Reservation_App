import 'package:flutter/material.dart';

import 'ai_service.dart';

enum AiStatus { empty, loading, success, error }

/// Ask the AI a question. Shows 4 states: empty, loading, success, error.
class AiPage extends StatefulWidget {
  const AiPage({super.key, required this.service});

  final AiService service;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final _controller = TextEditingController(
    text: 'Suggest 3 things to do near Kuching for a weekend trip.',
  );
  AiStatus _status = AiStatus.empty;
  String _text = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty || _status == AiStatus.loading) return;
    setState(() => _status = AiStatus.loading);
    try {
      final answer = await widget.service.ask(prompt);
      if (!mounted) return;
      setState(() {
        _status = AiStatus.success;
        _text = answer;
      });
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() {
        _status = AiStatus.error;
        _text = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = AiStatus.error;
        _text = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget result;
    switch (_status) {
      case AiStatus.empty:
        result = const Text('Ask a question to see the answer here.');
      case AiStatus.loading:
        result = const Center(child: CircularProgressIndicator());
      case AiStatus.success:
        result = SingleChildScrollView(child: SelectableText(_text));
      case AiStatus.error:
        result = Text(
          _text,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Ask AI')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Your question'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _status == AiStatus.loading ? null : _ask,
              icon: const Icon(Icons.auto_awesome),
              label: Text(_status == AiStatus.error ? 'Try again' : 'Ask'),
            ),
            const SizedBox(height: 16),
            Expanded(child: result),
          ],
        ),
      ),
    );
  }
}
