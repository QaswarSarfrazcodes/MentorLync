import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/backend.dart';
import '../theme/mentorlync_colors.dart';

/// Realtime 1:1 chat for an accepted session.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.requestId, required this.title});

  final String requestId;
  final String title;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  late final _messages = db
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('request_id', widget.requestId)
      .order('created_at');

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    _input.clear();
    try {
      await db.from('messages').insert({'request_id': widget.requestId, 'sender_id': userId, 'body': body});
    } catch (_) {
      if (!mounted) return;
      _input.text = body;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message not sent.')));
    }
  }

  /// The room name comes from the session id, which only the two members can read.
  Future<void> _call() async {
    final url = Uri.parse('https://meet.jit.si/mentorlync-${widget.requestId}');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the call.')));
    }
  }

  /// AI co-pilot: summary and action items for this session.
  Future<void> _summarise() async {
    String text;
    try {
      final res = await db.functions.invoke('session-summary', body: {'request_id': widget.requestId});
      text = res.data['summary'] as String;
    } catch (_) {
      text = 'Could not create a summary.';
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Session summary'),
        content: SingleChildScrollView(child: SelectableText(text)),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [
        IconButton(tooltip: 'Video call', icon: const Icon(Icons.videocam_rounded), onPressed: _call),
        IconButton(tooltip: 'AI summary', icon: const Icon(Icons.auto_awesome_rounded), onPressed: _summarise),
      ]),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _messages,
              builder: (_, snap) {
                if (snap.hasError) return const Center(child: Text('Connection lost.'));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final items = snap.data!; // newest first
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final mine = items[i]['sender_id'] == userId;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 300),
                        decoration: BoxDecoration(
                          color: mine ? MentorLyncColors.tealTint : MentorLyncColors.surfaceGrey,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(items[i]['body'] as String),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLength: 2000,
                  decoration: const InputDecoration(hintText: 'Message', counterText: ''),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(tooltip: 'Send', icon: const Icon(Icons.send_rounded), onPressed: _send),
            ]),
          ),
        ]),
      ),
    );
  }
}
