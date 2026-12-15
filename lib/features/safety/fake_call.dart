import 'package:flutter/material.dart';

class FakeCall extends StatefulWidget {
  const FakeCall({super.key});
  @override
  State<FakeCall> createState() => _FakeCallState();
}

class _FakeCallState extends State<FakeCall> {
  bool answered = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff39132c),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 64,
                backgroundColor: Color(0xff70455d),
                child: Icon(Icons.person_outline, size: 72, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'Home',
                style: TextStyle(color: Colors.white, fontSize: 36),
              ),
              Text(
                answered
                    ? 'Simulated call • no audio'
                    : 'Simulated incoming call',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 64),
              Wrap(
                spacing: 32,
                runSpacing: 16,
                children: [
                  IconButton.filled(
                    tooltip: 'End simulation',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.red.shade800,
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.call_end, size: 36),
                  ),
                  if (!answered)
                    IconButton.filled(
                      tooltip: 'Answer simulation',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.green.shade800,
                      ),
                      onPressed: () => setState(() => answered = true),
                      icon: const Icon(Icons.call, size: 36),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
