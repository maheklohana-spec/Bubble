import 'dart:async';
import 'package:flutter/material.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/services/platform.dart';
import '../../core/theme/bubble_theme.dart';
import 'repositories/safety_repository.dart';

enum Mode { contacts, sos, walk, twin }

class SafetyScreen extends StatefulWidget {
  const SafetyScreen(this.mode, {super.key});
  final Mode mode;
  @override
  State<SafetyScreen> createState() => _SafetyState();
}

class _SafetyState extends State<SafetyScreen> {
  final repo = SafetyRepository();
  final name = TextEditingController(),
      phone = TextEditingController(),
      destination = TextEditingController(),
      partner = TextEditingController();
  List<RowData> people = [], pairs = [], sessions = [], alerts = [];
  DateTime? due;
  int minutes = 30;
  bool busy = false, localReady = false, unavailable = false;
  Timer? timer;
  StreamSubscription? subscription;

  String status = '';
  Mode get mode => widget.mode;
  bool get online => signedIn && scope == repo.account;
  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(
        () => sessions.removeWhere(
          (e) => !DateTime.parse(e['expires_at']).isAfter(DateTime.now()),
        ),
      );
      if (online &&
          !busy &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        refresh();
      }
    });
    if (online) {
      subscription = cloud!.from('notices').stream(primaryKey: ['id']).listen((
        _,
      ) {
        if (mounted && !busy) refresh();
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    timer?.cancel();
    for (final c in [name, phone, destination, partner]) {
      c.dispose();
    }
    super.dispose();
  }

  int revision = 0;
  Future<void> refresh() async {
    final rev = ++revision;
    try {
      final data = await repo.contacts();
      if (mounted && rev == revision) {
        setState(() {
          people = data;
          localReady = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => localReady = false);
    }
    try {
      final t = await repo.clock();
      if (mounted && rev == revision) setState(() => due = t);
    } catch (_) {}
    if (!online) return;
    try {
      final result = await Future.wait([
        repo.rows('pairs'),
        repo.rows('journeys'),
        repo.rows('notices'),
      ]).timeout(const Duration(seconds: 12));
      if (!mounted || rev != revision || !online) return;
      setState(() {
        unavailable = false;
        pairs = result[0];
        sessions = result[1];
        alerts = result[2]
          ..sort((a, b) => b['created_at'].compareTo(a['created_at']));
      });
    } catch (_) {
      if (mounted && rev == revision) {
        setState(() {
          unavailable = true;
          sessions = [];
          pairs = [];
          alerts = [];
        });
      }
    }
  }

  Future<void> run(Future<void> Function() job) async {
    if (busy) return;
    setState(() {
      busy = true;
      status = '';
      revision++;
    });
    try {
      await job();
    } catch (_) {
      status =
          'Action not confirmed. Check permissions or connection and refresh. No delivery confirmed.';
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (status.isNotEmpty) message(context, status);
        refresh();
      }
    }
  }

  Widget action(String title, Future<void> Function() job) => OutlinedButton(
    onPressed: busy ? null : () => run(job),
    child: Text(title, textAlign: TextAlign.center),
  );
  Widget input(TextEditingController c, String label, {int max = 100}) =>
      TextField(
        controller: c,
        enabled: !busy,
        maxLength: max,
        decoration: InputDecoration(labelText: label),
      );
  Widget heading(String s) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Text(
      s,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: BubbleTheme.plum,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
  Future<bool> confirm(String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      ) ??
      false;
  DateTime get end => DateTime.now().add(Duration(minutes: minutes));
  String local(String s) =>
      DateTime.parse(s).toLocal().toString().substring(0, 16);
  String other(RowData p) =>
      p['sender'] == repo.account ? p['recipient'] : p['sender'];
  Future<void> draft(RowData person, bool location) async {
    if (mode == Mode.walk && destination.text.trim().isEmpty) {
      status = 'Enter a destination first.';
      return;
    }
    var body = mode == Mode.walk
        ? 'I am going to ${destination.text.trim()}. Expected by ${end.toString().substring(0, 16)} local time. Please check in.'
        : 'I need help. Please contact me now.';
    if (location) {
      final p = await SosService.locate();
      body += ' ${SosService.coordinates(p)}';
    }
    if (!mounted) return;
    await external(context, SosService.draft(person['phone'], body));
    status =
        'Send in Messages. Delivery is unknown. Shared texts cannot be revoked.';
  }

  Widget contact(RowData p) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: BubbleTheme.blush,
                child: Icon(Icons.person_outline, color: BubbleTheme.plum),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  p['name'],
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700, color: BubbleTheme.plum,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(p['phone']),
          if (mode == Mode.contacts) ...[
            action(
              'Open dialler',
              () async =>
                  external(context, Uri(scheme: 'tel', path: p['phone'])),
            ),
            action('Remove', () async {
              if (await confirm('Remove this contact?')) {
                await repo.save([...people]..remove(p));
              }
            }),
          ] else ...[
            action('Draft SMS', () => draft(p, false)),
            action('Draft SMS with my position', () => draft(p, true)),
          ],
        ],
      ),
    ),
  );
  Widget pair(RowData p) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectableText(other(p)),
          if (p['accepted'] == true) ...[
            Text(
              mode == Mode.twin ? 'Paired by mutual consent' : 'Accepted twin',
            ),
            action(
              mode == Mode.sos
                  ? 'Request help from this twin'
                  : mode == Mode.walk
                  ? 'Share destination and ETA'
                  : 'Start a timed session',
              () async {
                final kind = mode == Mode.sos
                    ? 'sos'
                    : mode == Mode.walk
                    ? 'walk'
                    : 'session';
                if (kind == 'walk' && destination.text.trim().isEmpty) {
                  status = 'Choose a destination.';
                  return;
                }
                if (!await confirm(
                  'Share this ${kind == 'sos' ? 'SOS request' : kind} with ${other(p)}? Location is off until you share a point.',
                )) {
                  return;
                }
                await repo.start(
                  p['id'],
                  kind,
                  kind == 'sos'
                      ? DateTime.now().add(const Duration(minutes: 15))
                      : end,
                  kind == 'walk' ? destination.text.trim() : '',
                );
                status = 'Saved on server. Push delivery unconfirmed.';
              },
            ),
          ] else if (p['recipient'] == repo.account)
            action('Accept request', () async {
              if (await confirm('Pair with ${other(p)}?')) {
                await repo.accept(p['id']);
              }
            })
          else
            const Text('Waiting for consent'),
          if (mode == Mode.twin)
            action(
              p['accepted'] == true
                  ? 'Unpair and revoke access'
                  : 'Cancel or decline',
              () async {
                if (await confirm(
                  'Remove this connection and all active sessions?',
                )) {
                  await repo.remove('pairs', p['id']);
                }
              },
            ),
        ],
      ),
    ),
  );
  Widget session(RowData s) {
    final mine = s['owner_id'] == repo.account;
    final point = s['lat'] == null
        ? null
        : LatLng((s['lat'] as num).toDouble(), (s['lng'] as num).toDouble());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${s['kind']} • until ${local(s['expires_at'])}'),
            Text(
              'With ${pairs.where((p) => p['id'] == s['pair_id']).map(other).join()}',
            ),
            if (s['destination'] != null) Text(s['destination']),
            if (mine)
              action('Share current position once', () async {
                if (!await confirm(
                  'Share one location point with this twin until stopped or expired?',
                )) {
                  return;
                }
                final position = await SosService.locate();
                if (mounted && online) await repo.position(s['id'], position);
              }),
            if (point != null) ...[
              Text(
                'Last shared ${local(s['located_at'])} • ${point.latitude}, ${point.longitude}',
              ),
              if (mine)
                action(
                  'Clear shared point',
                  () => repo.position(s['id'], null),
                ),
              if (const bool.fromEnvironment('ENABLE_MAPS'))
                SizedBox(
                  height: 200,
                  child: GoogleMap(
                    key: ValueKey(point),
                    initialCameraPosition: CameraPosition(
                      target: point,
                      zoom: 15,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId('shared'),
                        position: point,
                      ),
                    },
                  ),
                )
              else
                action(
                  'View in Google Maps',
                  () => external(
                    context,
                    Uri.https('maps.google.com', '/', {
                      'q': '${point.latitude},${point.longitude}',
                    }),
                  ),
                ),
            ],
            action(
              s['kind'] == 'walk' && mine
                  ? 'I arrived • end walk'
                  : 'End session',
              () => repo.remove('journeys', s['id']),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = mode != Mode.twin;
    final walk = mode == Mode.walk;
    return Scaffold(
      backgroundColor: BubbleTheme.paper,
      appBar: AppBar(
        title: Text(switch (mode) {
          Mode.sos => 'Emergency options',
          Mode.contacts => 'Trusted Contacts',
          Mode.walk => 'Walk With Me',
          Mode.twin => 'Twinning',
        }),
        actions: [
          IconButton(
            onPressed: busy ? null : refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (mode == Mode.sos) ...[
            FilledButton.icon(
              onPressed: () => external(context, Uri.parse('tel:112')),
              icon: const Icon(Icons.call),
              label: const Text('Open dialler • 112 India'),
            ),
            const Text(
              'Bubble cannot call automatically. Use your phone directly if needed. No alert is sent by opening this screen.',
            ),
          ],
          if (mode == Mode.contacts) ...[
            heading('Add a trusted person'),
            const Text('Stored on this device. No address book access.'),
            input(name, 'Name', max: 50),
            input(phone, 'Phone with country code', max: 22),
            action('Save contact', () async {
              final number = phone.text.replaceAll(RegExp(r'[\s()-]'), '');
              if (!localReady ||
                  !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(number) ||
                  name.text.trim().isEmpty ||
                  people.any((p) => p['phone'] == number)) {
                status = 'Check name, unique phone number and device storage.';
                return;
              }
              await repo.save([
                ...people,
                {'name': name.text.trim(), 'phone': number},
              ]);
              if (mounted) {
                name.clear();
                phone.clear();
              }
            }),
          ],
          if (walk) input(destination, 'Destination', max: 150),
          if (walk || mode == Mode.twin)
            DropdownButtonFormField<int>(
              isExpanded: true,
              initialValue: minutes,
              decoration: const InputDecoration(labelText: 'Duration'),
              items: [
                for (final m in [1, 15, 30, 45, 60, 90, 120])
                  DropdownMenuItem(value: m, child: Text('$m min')),
              ],
              onChanged: (v) => setState(() => minutes = v!),
            ),
          if (walk) ...[
            heading('Device timer'),
            const Text(
              'Checks time when you open this screen. No background alarm or automatic SMS.',
            ),
            if (due == null)
              action('Start local timer', () => repo.setClock(end))
            else ...[
              Text(
                '${DateTime.now().isAfter(due!) ? 'Overdue' : 'Due'} • ${due.toString().substring(0, 16)}',
              ),
              action('Clear timer', () => repo.setClock(null)),
            ],
          ],
          if (contacts) ...[
            heading('Trusted people'),
            if (!localReady) const Text('Waiting for secure device storage.'),
            if (mode != Mode.contacts) ...[
              const Text(
                'Choose one person at a time. Review and send in Messages. Location in an SMS is a permanent snapshot.',
              ),
              TextButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const SafetyScreen(Mode.contacts),
                    ),
                  );
                  if (mounted) refresh();
                },
                child: const Text('Manage contacts'),
              ),
            ],
            for (final person in people) contact(person),
          ],
          if (mode != Mode.contacts) ...[
            heading('Twin connections'),
            if (!online)
              const Text(
                'Pairing, shared sessions and app alerts require a connected Supabase account.',
              )
            else ...[
              if (unavailable)
                const Text(
                  'Server unavailable. Session status unknown. Retry to verify access.',
                ),
              if (mode == Mode.twin) ...[
                const Text(
                  'Exchange account IDs privately. Verify the other person before accepting. A request shares your ID only.',
                ),
                SelectableText(repo.account),
                input(partner, 'Their account ID'),
                action('Send pairing request', () async {
                  final id = partner.text.trim();
                  if (id == repo.account ||
                      !RegExp(r'^[a-fA-F0-9-]{36}$').hasMatch(id)) {
                    status = 'Check the account ID.';
                    return;
                  }
                  await repo.request(id);
                  status = 'Request recorded. Waiting for acceptance.';
                }),
              ],
              const Text(
                'Push and overdue notices depend on server setup and connectivity. Refresh to check status.',
              ),
              for (final p in pairs)
                if (mode == Mode.twin || p['accepted'] == true) pair(p),
              heading('Active sessions'),
              const Text(
                'Location is optional. Only the latest point is shared. Previously viewed information cannot be recalled.',
              ),
              for (final s in sessions) session(s),
              heading('Activity • 24 hours'),
              for (final a in alerts)
                Card(
                  child: ListTile(
                    title: Text("${a['kind']} • ${local(a['created_at'])}"),
                    subtitle: Text(
                      "${a['sender'] == repo.account ? 'To' : 'From'} ${a['sender'] == repo.account ? a['recipient'] : a['sender']}\n${a['acknowledged_at'] != null ? 'Acknowledged by recipient' : "${a['state']} • receipt unknown"}",
                    ),
                    trailing:
                        a['recipient'] == repo.account &&
                            a['acknowledged_at'] == null
                        ? IconButton(
                            tooltip: 'Acknowledge receipt',
                            onPressed: () =>
                                run(() => repo.acknowledge(a['id'])),
                            icon: const Icon(Icons.done),
                          )
                        : null,
                  ),
                ),
            ],
          ],
          if (busy) const LinearProgressIndicator(),
          if (status.isNotEmpty) Text(status),
        ],
        ),
      ),
    );
  }
}
