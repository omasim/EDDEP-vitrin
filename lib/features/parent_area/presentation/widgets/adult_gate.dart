import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/clock.dart';
import '../../domain/adult_challenge.dart';
import '../theme/parent_theme.dart';

/// After three wrong answers the check rests for a while, so a child cannot
/// simply keep guessing.
final adultGateLockProvider = NotifierProvider<AdultGateLock, DateTime?>(
  AdultGateLock.new,
);

class AdultGateLock extends Notifier<DateTime?> {
  static const int maxMistakes = 3;
  static const Duration lockFor = Duration(minutes: 1);

  int _mistakes = 0;

  @override
  DateTime? build() => null;

  bool get isLocked {
    final DateTime? until = state;
    return until != null && ref.read(clockProvider)().isBefore(until);
  }

  void mistake() {
    _mistakes++;
    if (_mistakes >= maxMistakes) {
      _mistakes = 0;
      state = ref.read(clockProvider)().add(lockFor);
    }
  }

  void passed() {
    _mistakes = 0;
    state = null;
  }
}

/// Asks an adult to solve a multiplication. Returns true when it was solved.
Future<bool> showAdultGate(BuildContext context, {Random? random}) async {
  final bool? passed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) =>
        _AdultGateDialog(random: random ?? Random()),
  );
  return passed ?? false;
}

class _AdultGateDialog extends ConsumerStatefulWidget {
  const _AdultGateDialog({required this.random});

  final Random random;

  @override
  ConsumerState<_AdultGateDialog> createState() => _AdultGateDialogState();
}

class _AdultGateDialogState extends ConsumerState<_AdultGateDialog> {
  late AdultChallenge _challenge = AdultChallenge.generate(widget.random);

  void _choose(int choice) {
    final AdultGateLock lock = ref.read(adultGateLockProvider.notifier);
    if (_challenge.isCorrect(choice)) {
      lock.passed();
      Navigator.of(context).pop(true);
    } else {
      lock.mistake();
      if (lock.isLocked) {
        Navigator.of(context).pop(false);
      } else {
        setState(() => _challenge = AdultChallenge.generate(widget.random));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adultGateLockProvider);
    final bool locked = ref.read(adultGateLockProvider.notifier).isLocked;
    return ParentTheme(
      child: AlertDialog(
        title: const Text('Yetişkin doğrulaması'),
        content: locked
            ? const Text(
                'Birkaç yanlış cevap verildi. Lütfen bir dakika sonra tekrar deneyin.',
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Ebeveyn alanını açmak için işlemi çözün:'),
                  const SizedBox(height: 16),
                  Semantics(
                    label:
                        '${_challenge.left} çarpı ${_challenge.right} kaç eder?',
                    child: ExcludeSemantics(
                      child: Text(
                        '${_challenge.left} × ${_challenge.right} = ?',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      for (final int option in _challenge.options)
                        FilledButton.tonal(
                          onPressed: () => _choose(option),
                          child: Text('$option'),
                        ),
                    ],
                  ),
                ],
              ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
        ],
      ),
    );
  }
}
