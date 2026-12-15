import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/services/platform.dart';

class ProtectionScreen extends StatefulWidget {
  const ProtectionScreen({super.key});
  @override
  State<ProtectionScreen> createState() => _ProtectionState();
}

class _ProtectionState extends State<ProtectionScreen> {
  final key = 'cases_$scope';
  final user = TextEditingController(),
      link = TextEditingController(),
      notes = TextEditingController();
  String kind = 'Threatened sharing';
  DateTime when = DateTime.now();
  List<dynamic> entries = [];
  bool loaded = false, busy = false, shown = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    user.dispose();
    link.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final data = jsonDecode(await secure.read(key: key) ?? '[]') as List;
      if (mounted) {
        setState(() {
          entries = data;
          loaded = true;
        });
      }
    } catch (_) {
      if (mounted) {
        message(context, 'Device storage unavailable. Nothing was changed.');
      }
    }
  }

  Future<void> write(List<dynamic> next) async {
    if (!loaded || busy) return;
    setState(() => busy = true);
    try {
      await secure.write(key: key, value: jsonEncode(next));
      if (!mounted) return;
      if (next.length > entries.length) {
        user.clear();
        link.clear();
        notes.clear();
        when = DateTime.now();
      }
      setState(() => entries = next);
      message(context, 'Device notes updated. No report was submitted.');
    } catch (_) {
      if (mounted) message(context, 'Could not update notes.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pick() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      initialDate: when,
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(when),
    );
    if (mounted && time != null) {
      setState(
        () => when = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Widget site(String label, String address) => OutlinedButton.icon(
    onPressed: () => external(context, Uri.parse(address)),
    icon: const Icon(Icons.open_in_new),
    label: Text(label),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('NCII Protection')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'It’s not your fault.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        const Text(
          'Use the platform’s Report menu on the message, post or profile. Choose intimate image abuse or blackmail and keep the report reference. Bubble does not file a complaint for you.',
        ),
        const SizedBox(height: 12),
        const Text(
          'Under 18 when the image was taken? Do not download, forward or save the image. Use Take It Down for guidance.',
        ),
        site('Take It Down', 'https://takeitdown.ncmec.org/'),
        const Text(
          'For adults pictured at 18 or older, StopNCII creates a digital fingerprint on your device for participating platforms. Follow its eligibility and case steps. Keep your case number and PIN private.',
        ),
        site(
          'StopNCII official workflow',
          'https://stopncii.org/how-it-works/',
        ),
        site('Report cybercrime in India', 'https://cybercrime.gov.in/'),
        const Divider(height: 32),
        Text(
          'Private incident notes',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Text(
          'Text only. No attachments. Use a post reference, never a direct image link. Notes use device secure storage. Anyone with access to this unlocked profile may read them. Device loss may erase them.',
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: kind,
          items: [
            for (final k in [
              'Threatened sharing',
              'Blackmail',
              'Already shared',
            ])
              DropdownMenuItem(
                value: k,
                child: Text(k, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => kind = v!),
        ),
        TextButton.icon(
          onPressed: pick,
          icon: const Icon(Icons.schedule),
          label: Text('Incident: ${when.toString().substring(0, 16)}'),
        ),
        for (final item in [
          (user, 'Username or platform', 80),
          (link, 'Post URL (optional)', 300),
          (notes, 'Details or report reference', 600),
        ])
          TextField(
            controller: item.$1,
            enabled: !busy,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: item.$3,
            maxLines: item.$1 == notes ? 3 : 1,
            decoration: InputDecoration(labelText: item.$2),
          ),
        FilledButton(
          onPressed: !loaded || busy
              ? null
              : () {
                  final u = Uri.tryParse(link.text.trim());
                  if (link.text.trim().isNotEmpty &&
                      (u == null ||
                          u.scheme != 'https' ||
                          u.host.isEmpty ||
                          u.userInfo.isNotEmpty)) {
                    message(context, 'Use an HTTPS post URL.');
                    return;
                  }
                  if (user.text.trim().isEmpty && notes.text.trim().isEmpty) {
                    message(context, 'Enter a username or details.');
                    return;
                  }
                  if (when.isAfter(DateTime.now())) {
                    message(context, 'Choose a past time.');
                    return;
                  }
                  write([
                    {
                      'kind': kind,
                      'when': when.toUtc().toIso8601String(),
                      'user': user.text.trim(),
                      'link': link.text.trim(),
                      'notes': notes.text.trim(),
                    },
                    ...entries,
                  ]);
                },
          child: const Text('Save on this device'),
        ),
        TextButton(
          onPressed: () => setState(() => shown = !shown),
          child: Text(shown ? 'Hide notes' : 'Show notes (${entries.length})'),
        ),
        if (shown)
          for (final e in entries)
            Card(
              child: ListTile(
                title: Text(e['kind']),
                subtitle: SelectableText(
                  [e['when'], e['user'], e['link'], e['notes']].join('\n'),
                ),
                trailing: IconButton(
                  tooltip: 'Delete note',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Delete this note permanently?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (yes == true && mounted) write([...entries]..remove(e));
                  },
                ),
              ),
            ),
      ],
    ),
  );
}
