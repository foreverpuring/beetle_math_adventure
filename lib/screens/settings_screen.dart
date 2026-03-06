import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import 'dart:math' as math;
import '../models/game_state.dart';
import '../widgets/beetle_character.dart';
import '../helpers/localization_helper.dart';

class ParentVerificationDialog extends StatefulWidget {
  const ParentVerificationDialog({super.key});

  @override
  State<ParentVerificationDialog> createState() =>
      _ParentVerificationDialogState();
}

class _ParentVerificationDialogState extends State<ParentVerificationDialog> {
  late int _num1;
  late int _num2;
  late int _answer;
  late List<int> _choices;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _generateProblem();
  }

  void _generateProblem() {
    final random = math.Random();
    _num1 = random.nextInt(8) + 5;
    _num2 = random.nextInt(8) + 3;
    _answer = _num1 * _num2;

    Set<int> choiceSet = {_answer};
    while (choiceSet.length < 4) {
      int wrong = _answer + random.nextInt(21) - 10;
      if (wrong > 0 && wrong != _answer) {
        choiceSet.add(wrong);
      }
    }
    _choices = choiceSet.toList()..shuffle();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a237e), Color(0xFF4a148c)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.amber.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, color: Colors.amber.shade300, size: 40),
            const SizedBox(height: 12),
            Text(
              l10n.parentVerification,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.parentVerificationHint,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$_num1 × $_num2 = ?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: _choices.map((choice) {
                return GestureDetector(
                  onTap: () {
                    if (choice == _answer) {
                      Navigator.of(context).pop(true);
                    } else {
                      setState(() => _showError = true);
                      Future.delayed(const Duration(seconds: 1), () {
                        if (mounted) setState(() => _showError = false);
                      });
                    }
                  },
                  child: Container(
                    width: 80,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        '$choice',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_showError) ...[
              const SizedBox(height: 16),
              Text(
                l10n.verificationFailed,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Map<BeetleEvolution, int> _counts;

  @override
  void initState() {
    super.initState();
    _counts = Map.from(context.read<GameState>().perStageCounts);
  }

  void _increment(BeetleEvolution evolution) {
    if (_counts[evolution]! < 20) {
      setState(() => _counts[evolution] = _counts[evolution]! + 1);
    }
  }

  void _decrement(BeetleEvolution evolution) {
    if (_counts[evolution]! > 1) {
      setState(() => _counts[evolution] = _counts[evolution]! - 1);
    }
  }

  Future<void> _save() async {
    final gameState = context.read<GameState>();
    final l10n = AppLocalizations.of(context)!;
    await gameState.saveSettingsFromCounts(_counts);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsSaved),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _reset() async {
    final gameState = context.read<GameState>();
    final l10n = AppLocalizations.of(context)!;
    await gameState.resetSettings();
    setState(() {
      _counts = Map.from(gameState.perStageCounts);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsReset),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a237e), Color(0xFF4a148c), Color(0xFF880e4f)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.settings,
                      color: Colors.amber.shade300,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.settings,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        l10n.requiredFruits,
                        style: TextStyle(
                          color: Colors.amber.shade300,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...BeetleEvolution.values.map(
                        (evolution) => _buildStageRow(evolution, l10n),
                      ),
                      const SizedBox(height: 32),
                      _buildSaveButton(l10n),
                      const SizedBox(height: 12),
                      _buildResetButton(l10n),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStageRow(BeetleEvolution evolution, AppLocalizations l10n) {
    final count = _counts[evolution] ?? 5;
    final isMin = count <= 1;
    final isMax = count >= 20;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: BeetleCharacter(evolution: evolution, size: 44),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              getEvolutionName(evolution, l10n),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GestureDetector(
            onTap: isMin ? null : () => _decrement(evolution),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isMin
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.remove,
                color: isMin ? Colors.white24 : Colors.white,
                size: 24,
              ),
            ),
          ),
          SizedBox(
            width: 50,
            child: Center(
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: isMax ? null : () => _increment(evolution),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isMax
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: isMax ? Colors.white24 : Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    return GestureDetector(
      onTap: _save,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00E676), Color(0xFF00C853)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E676).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            l10n.save,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResetButton(AppLocalizations l10n) {
    return GestureDetector(
      onTap: _reset,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Center(
          child: Text(
            l10n.resetToDefaults,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
