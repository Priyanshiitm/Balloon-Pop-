import 'dart:math';

import 'package:flutter/material.dart';

import 'services.dart';

/// Parental gate: a small sum that young kids can't solve,
/// so only grown-ups reach the settings (Google Play Families advice).
Future<void> openParents(BuildContext context) async {
  final rnd = Random();
  final a = 3 + rnd.nextInt(7), b = 3 + rnd.nextInt(7), ans = a + b;
  final opts = <int>{ans, ans + 1 + rnd.nextInt(3), max(2, ans - 1 - rnd.nextInt(3))}
      .toList()
    ..shuffle(rnd);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Parents only'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('What is $a + $b ?',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final o in opts)
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(o == ans),
              child: Text('$o', style: const TextStyle(fontSize: 20)),
            ),
        ]),
      ]),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _policy =
      'Balloon Pop Kids does not ask for or collect any personal information. '
      'Stars and settings are stored only on this device. '
      'The app shows ads from Google AdMob, set up for children: '
      'only non-personalised, family-safe (G-rated) ads, and the advertising ID is not used.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parent settings')),
      body: ListView(children: [
        SwitchListTile(
          title: const Text('Hindi voice'),
          subtitle: const Text('Off = English voice'),
          value: Store.hindi,
          onChanged: (v) => setState(() => Store.hindi = v),
        ),
        SwitchListTile(
          title: const Text('Talking voice'),
          value: Store.voice,
          onChanged: (v) => setState(() => Store.voice = v),
        ),
        SwitchListTile(
          title: const Text('Sound effects'),
          value: Store.sound,
          onChanged: (v) => setState(() => Store.sound = v),
        ),
        ListTile(
          leading: const Icon(Icons.star_outline_rounded),
          title: const Text('Reset stars'),
          subtitle: Text('Current: ${Store.stars}'),
          onTap: () async {
            await Store.resetStars();
            if (mounted) setState(() {});
          },
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Privacy'),
          subtitle: const Text(_policy),
          isThreeLine: true,
        ),
        const ListTile(
          leading: Icon(Icons.info_outline_rounded),
          title: Text('Balloon Pop Kids'),
          subtitle: Text('Version 1.0.0'),
        ),
      ]),
    );
  }
}
