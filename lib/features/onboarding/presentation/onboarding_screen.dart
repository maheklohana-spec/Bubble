import 'package:bubble/features/auth/presentation/account_screen.dart';
import 'package:flutter/material.dart';
import 'package:bubble/core/theme/bubble_theme.dart';
import 'package:bubble/core/widgets/bubble_logo.dart';

const _pages = [
  (
    label: 'WELCOME',
    title: 'Welcome to Bubble',
    icon: Icons.spa_outlined,
    body:
        'Explore three ways Bubble can support you, from protecting your privacy online to planning a walk home.',
  ),
  (
    label: 'NCII PROTECTION',
    title: 'Your images, your choice',
    icon: Icons.lock_outline_rounded,
    body:
        'If someone threatens to share an intimate image without your consent, it’s not your fault. Bubble will guide you through reporting options without asking for the image.',
  ),
  (
    label: 'TWINNING',
    title: 'Choose someone you trust',
    icon: Icons.people_alt_outlined,
    body:
        'You and your twin will both need to agree to pair. Location sharing will be limited to active sessions, and either of you can end a session.',
  ),
  (
    label: 'PHYSICAL SAFETY',
    title: 'A plan for the way home',
    icon: Icons.route_outlined,
    body:
        'Set a walk timer or draft a message to someone you trust. SOS opens contact options. Sharing a location is always optional.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  void _go(int page) {
    if (MediaQuery.disableAnimationsOf(context) ||
        page == 0 && _index == _pages.length - 1) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (popped, result) {
        if (!popped && _index > 0) _go(_index - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 24, 0),
                    child: Row(
                      children: [
                        if (_index > 0)
                          BackButton(
                            onPressed: () => _go(_index - 1),
                            color: BubbleTheme.plum,
                          )
                        else
                          const BubbleLogo(size: 48),
                        const Expanded(
                          child: Text(
                            'Bubble',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: BubbleTheme.plum,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Semantics(
                            label: 'Page ${_index + 1} of ${_pages.length}',
                            liveRegion: true,
                            child: ExcludeSemantics(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '0${_index + 1} / 04',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: BubbleTheme.plum,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => _Intro(index: i),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => Container(
                        width: i == _index ? 26 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: i == _index
                              ? BubbleTheme.plum
                              : const Color(0xFFD9ACBD),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () {
                        if (last) {
                          AccountScreen.open(context, AccountStep.login);
                        } else {
                          _go(_index + 1);
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              last
                                  ? 'Continue to account'
                                  : _index == 0
                                  ? 'Explore Bubble'
                                  : 'Next',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            last
                                ? Icons.person_outline
                                : Icons.arrow_forward_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final page = _pages[index];
    final type = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE9B7C9)),
                      ),
                    ),
                    const Positioned(
                      top: 19,
                      right: 25,
                      child: CircleAvatar(
                        radius: 6,
                        backgroundColor: BubbleTheme.rose,
                      ),
                    ),
                    CircleAvatar(
                      radius: 76,
                      backgroundColor: BubbleTheme.blush,
                      child: index == 0
                          ? const BubbleLogo(size: 136)
                          : Icon(page.icon, size: 74, color: BubbleTheme.plum),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  page.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF973354),
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: type.displayMedium?.copyWith(
                      fontSize: 36,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  page.body,
                  textAlign: TextAlign.center,
                  style: type.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
