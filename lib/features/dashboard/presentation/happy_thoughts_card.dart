import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/bubble_theme.dart';

const happyThoughts = [
  'Small steps are still steps forward.',
  'You deserve moments of peace.',
  'Let today unfold at your own pace.',
  'Good things can grow slowly.',
  'There is room for joy in ordinary days.',
  'Your kindness makes a difference.',
  'A little progress is worth celebrating.',
  'Make space for something you love.',
  'You can begin again at any time.',
  'Rest is a meaningful part of growth.',
  'Notice one beautiful thing today.',
  'Your voice deserves to be heard.',
  'May today bring a little more light.',
  'Give yourself the patience you give others.',
  'One gentle moment can brighten a day.',
  'You are allowed to change your mind.',
  'Celebrate the things you have learned.',
  'A new day brings new possibilities.',
  'You deserve kindness, including your own.',
  'Let the little things make you smile.',
  'Take life one moment at a time.',
  'Your dreams can grow at their own pace.',
  'Find beauty in the everyday.',
  'You can ask for help when you need it.',
  'Every season brings something new.',
  'Make time for what matters to you.',
  'It is okay to have a quiet day.',
  'There is strength in being gentle.',
  'Choose a small thing that brings you joy.',
  'You can be proud of how far you have come.',
  'A little hope can go a long way.',
  'Tomorrow offers another beginning.',
  'Your boundaries are worth respecting.',
  'You do not need to rush your own story.',
  'A moment outdoors can be a lovely gift.',
  'Let yourself enjoy the good moments.',
  'Your efforts matter even when unseen.',
  'Create a little happiness wherever you can.',
  'You have permission to make time for yourself.',
  'Today is a chance to learn something new.',
];

int happyDay(DateTime date) => DateTime.utc(
  date.year, date.month, date.day,
).difference(DateTime.utc(2026, 1, 1)).inDays;

String thoughtForDate(DateTime date) =>
    happyThoughts[happyDay(date) % happyThoughts.length];

class HappyThoughtsCard extends StatefulWidget {
  const HappyThoughtsCard({super.key});

  @override
  State<HappyThoughtsCard> createState() => _HappyThoughtsCardState();
}

class _HappyThoughtsCardState extends State<HappyThoughtsCard>
    with WidgetsBindingObserver {
  DateTime today = DateTime.now();
  Timer? midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    schedule();
  }

  void schedule() {
    midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    midnight = Timer(next.difference(now), updateDay);
  }

  void updateDay() {
    if (!mounted) return;
    setState(() => today = DateTime.now());
    schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) updateDay();
  }

  @override
  void dispose() {
    midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final day = happyDay(today);
    final date = MaterialLocalizations.of(context).formatMediumDate(today);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xfffff1e8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xfff3d9ce)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Happy Thoughts',
                  style: TextStyle(
                    color: BubbleTheme.plum,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(
                  color: BubbleTheme.muted, fontSize: 12,
                )),
                const SizedBox(height: 10),
                Text(
                  thoughtForDate(today),
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 19,
                    height: 1.3,
                    color: Color(0xff51223c),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: SizedBox(
              width: 82,
              height: 124,
              child: CustomPaint(painter: _FlowerPainter(day)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  const _FlowerPainter(this.day);
  final int day;

  static const colors = [
    Color(0xffe999aa), Color(0xffefbd47), Color(0xffd96b4d),
    Color(0xff637bc2), Color(0xffe89b61), Color(0xff9b5284),
    Color(0xffc1b744), Color(0xffb97aa7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 82, size.height / 124);
    final green = Paint()..color = const Color(0xff429269);
    final stalk = Paint()
      ..color = const Color(0xff429269)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()..moveTo(42, 119)..quadraticBezierTo(29, 80, 42, 36),
      stalk,
    );
    for (var i = 0; i < 4; i++) {
      final y = 59.0 + i * 13;
      final side = i.isEven ? -1.0 : 1.0;
      const x = 36.0;
      canvas.drawPath(
        Path()
          ..moveTo(x, y + 12)
          ..quadraticBezierTo(x + side * 24, y + 8, x + side * 25, y - 5)
          ..quadraticBezierTo(x + side * 8, y - 6, x, y + 12)
          ..close(),
        green,
      );
    }
    final petals = 5 + day % 4;
    final paint = Paint()..color = colors[day % colors.length];
    const center = Offset(42, 33);
    for (var i = 0; i < petals; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 2 * math.pi / petals + (day % 5) * .13);
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(0, -15),
          width: 17 + (day % 3).toDouble() * 2,
          height: 31,
        ),
        paint,
      );
      canvas.restore();
    }
    canvas.drawCircle(center, 9, Paint()..color = const Color(0xffedb954));
    canvas.drawCircle(center, 4, Paint()..color = const Color(0xffc98647));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FlowerPainter oldDelegate) =>
      oldDelegate.day != day;
}
