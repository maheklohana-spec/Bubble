import 'package:bubble/core/services/platform.dart';
import 'package:bubble/features/protection/protection_screen.dart';
import 'package:bubble/features/safety/safety_screen.dart';
import 'package:bubble/features/safety/fake_call.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bubble/core/theme/bubble_theme.dart';
import 'package:bubble/core/widgets/bubble_logo.dart';
import '../models/safety_tool.dart';
import 'happy_thoughts_card.dart';

const _plum = BubbleTheme.plum;
const _muted = Color(0xff70455d);
const _paper = Color(0xfffff8fa);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.name = ''});
  final String name;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int tab = 0;
  void select(int index) => setState(() => tab = index);
  void openTool(SafetyTool tool) {
    if (tool == SafetyTool.resources) {
      select(1);
      return;
    }
    final screen = switch (tool) {
      SafetyTool.protection => const ProtectionScreen(),
      SafetyTool.twin => const SafetyScreen(Mode.twin),
      SafetyTool.walk => const SafetyScreen(Mode.walk),
      SafetyTool.contacts => const SafetyScreen(Mode.contacts),
      SafetyTool.call => const FakeCall(),
      SafetyTool.resources => throw StateError('Resources tab'),
    };
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> pushSetting(bool enabled) async {
    try {
      await notifications(enabled);
      if (mounted) {
        message(
          context,
          enabled
              ? 'Device registered. Delivery is not guaranteed.'
              : 'Registration removed.',
        );
      }
    } catch (_) {
      if (mounted) message(context, 'Could not confirm push settings.');
    }
  }

  Future<void> exit() async {
    if (signedIn) {
      try {
        await notifications(false);
      } catch (_) {}
      try {
        await cloud!.auth.signOut();
      } catch (_) {
        if (mounted) message(context, 'Sign-out unconfirmed. Try again.');
        return;
      }
    }
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name.trim();
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (popped, result) {
        if (!popped) select(0);
      },
      child: Scaffold(
        backgroundColor: _paper,
        appBar: AppBar(
          backgroundColor: _paper,
          foregroundColor: _plum,
          automaticallyImplyLeading: false,
          title: const Row(
            children: [
              BubbleLogo(size: 38),
              SizedBox(width: 6),
              Text(
                'Bubble',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: signedIn ? 'Sign out' : 'Exit dashboard',
              onPressed: exit,
              icon: const Icon(Icons.close_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: SingleChildScrollView(
                key: PageStorageKey(tab),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: switch (tab) {
                    0 => [
                      _Title(name.isEmpty ? 'Hello, guest' : 'Hello, $name'),
                      const SizedBox(height: 16),
                      const _EmergencyPreview(),
                      const SizedBox(height: 16),
                      const HappyThoughtsCard(),
                      const SizedBox(height: 24),
                      const Text(
                        'Explore Bubble',
                        style: TextStyle(
                          color: _plum,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, box) {
                          final single =
                              box.maxWidth < 300 ||
                              MediaQuery.textScalerOf(context).scale(16) > 19;
                          final width = single
                              ? box.maxWidth
                              : (box.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (final tool in SafetyTool.values)
                                SizedBox(
                                  width: width,
                                  child: _Tile(
                                    tool: tool,
                                    open: () => openTool(tool),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                    1 => const [
                      _Title('Safety Resources'),
                      SizedBox(height: 12),
                      Text(
                        'Copy an address and open it in your browser. Bubble does not submit reports.',
                      ),
                      SizedBox(height: 20),
                      _Resource(
                        'StopNCII.org',
                        'Official image protection workflow for eligible adults. Check eligibility on the site.',
                        'https://stopncii.org/',
                      ),
                      _Resource(
                        'National Cyber Crime Reporting Portal',
                        'India’s official cybercrime reporting portal.',
                        'https://cybercrime.gov.in/',
                      ),
                    ],
                    _ => [
                      const _Title('Profile'),
                      const SizedBox(height: 24),
                      const Center(
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: BubbleTheme.blush,
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: _plum,
                            size: 48,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name.isEmpty ? 'Guest' : name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: _plum,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        signedIn
                            ? 'Signed in. Ending a session or unpairing revokes server access. Sign-out alone does not end sessions.'
                            : 'Guest mode. Device notes and contacts are shared by anyone using guest mode on this device.',
                      ),
                      const Text(
                        'Location is requested only for a position you choose to share. Delete local notes and contacts on their respective screens.',
                      ),
                      if (signedIn) ...[
                        OutlinedButton(
                          onPressed: () => pushSetting(true),
                          child: const Text('Enable push on this device'),
                        ),
                        OutlinedButton(
                          onPressed: () => pushSetting(false),
                          child: const Text('Remove push registration'),
                        ),
                      ],
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed: exit,
                        child: Text(signedIn ? 'Sign out' : 'Back to welcome'),
                      ),
                    ],
                  },
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: BubbleTheme.blush,
          selectedIndex: tab,
          onDestinationSelected: select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: _plum),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              label: 'Resources',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.displayMedium?.copyWith(fontSize: 32, letterSpacing: -1),
    ),
  );
}

class _EmergencyPreview extends StatelessWidget {
  const _EmergencyPreview();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _plum,
      borderRadius: BorderRadius.circular(26),
    ),
    child: Column(
      children: [
        const Text(
          'EMERGENCY',
          style: TextStyle(color: Colors.white70, letterSpacing: 2),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: BubbleTheme.blush,
            foregroundColor: _plum,
            minimumSize: const Size(160, 62),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const SafetyScreen(Mode.sos),
            ),
          ),
          icon: const Icon(Icons.sos, size: 36),
          label: const Text('Options'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Choose who to contact. No automatic alert.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.tool, required this.open});
  final SafetyTool tool;
  final VoidCallback open;
  @override
  Widget build(BuildContext context) {
    final icon = switch (tool) {
      SafetyTool.protection => Icons.shield_outlined,
      SafetyTool.twin => Icons.people_outline,
      SafetyTool.walk => Icons.directions_walk_rounded,
      SafetyTool.contacts => Icons.contact_phone_outlined,
      SafetyTool.call => Icons.phone_in_talk_outlined,
      SafetyTool.resources => Icons.menu_book_outlined,
    };
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xfff3dce5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: BubbleTheme.blush,
                    child: Icon(icon, color: _plum, size: 21),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _muted,
                    size: 19,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                tool.title,
                style: const TextStyle(
                  color: _plum,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                tool.subtitle,
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Resource extends StatelessWidget {
  const _Resource(this.title, this.body, this.url);
  final String title, body, url;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _plum,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(body),
          const SizedBox(height: 8),
          SelectableText(url),
          TextButton.icon(
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy address'),
            onPressed: () async {
              String message = 'Address copied';
              try {
                await Clipboard.setData(ClipboardData(text: url));
              } on PlatformException {
                message = 'Select the address to copy it manually.';
              }
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(message)));
              }
            },
          ),
        ],
      ),
    ),
  );
}
