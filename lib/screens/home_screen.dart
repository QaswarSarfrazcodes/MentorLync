import 'package:flutter/material.dart';

import '../core/backend.dart';
import '../theme/mentorlync_colors.dart';
import 'chat_screen.dart';

typedef Record = Map<String, dynamic>;

/// Experts directory, session requests and (for experts) their profile.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.asExpert});

  final bool asExpert;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _tab = widget.asExpert ? 2 : 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(const ['Experts', 'Sessions', 'My expert profile'][_tab]),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await db.auth.signOut();
              if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
      body: const [_Experts(), _Requests(), _Profile()][_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Experts'),
          NavigationDestination(icon: Icon(Icons.forum_rounded), label: 'Sessions'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

/// Loading, error, empty and list states shared by the tabs.
Widget _rows(AsyncSnapshot<List<Record>> snap, String empty, Widget Function(Record) tile) {
  if (snap.hasError) return const Center(child: Text('Could not load. Check your connection.'));
  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
  if (snap.data!.isEmpty) return Center(child: Text(empty, style: MentorLyncText.body));
  return ListView(children: [for (final row in snap.data!) tile(row)]);
}

class _Experts extends StatefulWidget {
  const _Experts();

  @override
  State<_Experts> createState() => _ExpertsState();
}

class _ExpertsState extends State<_Experts> {
  late final Future<List<Record>> _load =
      db.from('experts').select().neq('id', userId).order('name');

  Future<void> _request(Record expert) async {
    final topic = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Ask ${expert['name']}'),
        content: TextField(
          controller: topic,
          maxLength: 500,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'What do you need advice on?'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Send')),
        ],
      ),
    );
    if (send != true || topic.text.trim().isEmpty) return;
    var message = 'Request sent.';
    try {
      await db.from('session_requests').insert({
        'seeker_id': userId,
        'expert_id': expert['id'],
        'seeker_name': userName,
        'expert_name': expert['name'],
        'topic': topic.text.trim(),
      });
    } catch (_) {
      message = 'Could not send the request.';
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Record>>(
        future: _load,
        builder: (_, snap) => _rows(
          snap,
          'No experts yet.',
          (e) => ListTile(
            title: Text(e['name'] as String),
            subtitle: Text('${e['headline']}\n${e['bio']}', maxLines: 3),
            isThreeLine: true,
            trailing: FilledButton.tonal(onPressed: () => _request(e), child: const Text('Request')),
          ),
        ),
      );
}

class _Requests extends StatefulWidget {
  const _Requests();

  @override
  State<_Requests> createState() => _RequestsState();
}

class _RequestsState extends State<_Requests> {
  late Future<List<Record>> _load = _fetch();

  Future<List<Record>> _fetch() =>
      db.from('session_requests').select().order('created_at', ascending: false);

  Future<void> _answer(String id, String status) async {
    await db.from('session_requests').update({'status': status}).eq('id', id);
    if (mounted) {
      setState(() {
        _load = _fetch();
      });
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Record>>(
        future: _load,
        builder: (_, snap) => _rows(snap, 'No sessions yet.', (r) {
          final iAmExpert = r['expert_id'] == userId;
          final other = (iAmExpert ? r['seeker_name'] : r['expert_name']) as String;
          final pending = r['status'] == 'pending';
          return ListTile(
            title: Text(other),
            subtitle: Text('${r['topic']}\n${r['status']}', maxLines: 3),
            isThreeLine: true,
            trailing: iAmExpert && pending
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        tooltip: 'Accept',
                        icon: const Icon(Icons.check_rounded),
                        onPressed: () => _answer(r['id'] as String, 'accepted')),
                    IconButton(
                        tooltip: 'Decline',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _answer(r['id'] as String, 'declined')),
                  ])
                : null,
            onTap: r['status'] == 'accepted'
                ? () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ChatScreen(requestId: r['id'] as String, title: other)))
                : null,
          );
        }),
      );
}

class _Profile extends StatefulWidget {
  const _Profile();

  @override
  State<_Profile> createState() => _ProfileState();
}

class _ProfileState extends State<_Profile> {
  final _headline = TextEditingController();
  final _bio = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    try {
      final row = await db.from('experts').select().eq('id', userId).maybeSingle();
      if (row == null || !mounted) return;
      _headline.text = row['headline'] as String;
      _bio.text = row['bio'] as String;
    } catch (_) {}
  }

  @override
  void dispose() {
    _headline.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    var message = 'Profile saved. Seekers can now find you.';
    try {
      await db.from('experts').upsert({
        'id': userId,
        'name': userName,
        'headline': _headline.text.trim(),
        'bio': _bio.text.trim(),
      });
    } catch (_) {
      message = 'Could not save.';
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _headline, decoration: const InputDecoration(labelText: 'Headline')),
          TextField(
              controller: _bio,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'About your experience')),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Publish expert profile')),
        ],
      );
}
