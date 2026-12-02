import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  List<CoachMessage> _messages = [];
  final _controller = TextEditingController();
  bool _loading = false;
  bool _initialLoading = true;
  String _limitation = '';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final result = await context.read<Session>().api.coachHistory();
      if (mounted) {
        setState(() {
          _messages = result.messages;
          _limitation = result.limitation;
          _initialLoading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _initialLoading = false);
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _loading) return;
    _controller.clear();
    setState(() => _loading = true);
    try {
      final result = await context.read<Session>().api.coachChat(text);
      if (mounted) {
        setState(() {
          _messages
            ..add(CoachMessage(role: 'user', content: text, source: 'user'))
            ..add(
              CoachMessage(
                role: 'coach',
                content: result.reply,
                source: result.source,
              ),
            );
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coach')),
      body: GlowContent(
        maxWidth: 760,
        child: SizedBox.expand(
          child: Column(
            children: [
              Expanded(
                child: _initialLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: GlowColors.goldDeep,
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_limitation.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                _limitation,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ..._messages.map((message) {
                            final isUser = message.role == 'user';
                            return Align(
                              alignment: isUser
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 560,
                                ),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isUser
                                        ? GlowColors.goldDeep
                                        : GlowColors.card,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    message.content,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: isUser
                                              ? Colors.white
                                              : GlowColors.ink,
                                        ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: GlowField(
                        controller: _controller,
                        label: '',
                        hint: 'Ask about meals, workouts, or habits...',
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send, color: GlowColors.goldDeep),
                      onPressed: _loading ? null : _send,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
