import 'package:flutter/material.dart';
import 'package:beetle_math_adventure/l10n/app_localizations.dart';
import 'dart:async';
import '../models/game_state.dart';
import '../services/sound_service.dart';

/// 산수 문제 표시 위젯 (10초 제한시간 포함)
class MathProblemWidget extends StatefulWidget {
  final MathProblem problem;
  final Function(int) onAnswerSelected;
  final VoidCallback? onTimeUp;

  const MathProblemWidget({
    super.key,
    required this.problem,
    required this.onAnswerSelected,
    this.onTimeUp,
  });

  @override
  State<MathProblemWidget> createState() => _MathProblemWidgetState();
}

class _MathProblemWidgetState extends State<MathProblemWidget>
    with SingleTickerProviderStateMixin {
  static const int _totalSeconds = 10;
  int _remainingSeconds = _totalSeconds;
  Timer? _timer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _startTimer();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _remainingSeconds--;
      });

      // 3초 이하면 펄스 애니메이션 + 틱 사운드
      if (_remainingSeconds <= 3 && _remainingSeconds > 0) {
        _soundService.playTimeTickSound();
        _pulseController.forward().then((_) => _pulseController.reverse());
      }

      if (_remainingSeconds <= 0) {
        timer.cancel();
        widget.onTimeUp?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Color _getTimerColor() {
    if (_remainingSeconds <= 3) {
      return Colors.red;
    } else if (_remainingSeconds <= 5) {
      return Colors.orange;
    }
    return const Color(0xFF4CAF50);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            spreadRadius: 5,
          ),
        ],
        border: Border.all(color: Colors.amber, width: 4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 타이머 표시
          _buildTimer(),
          const SizedBox(height: 15),
          // 문제 표시
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              widget.problem.questionText,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 25),
          // 보기 버튼들
          Wrap(
            spacing: 15,
            runSpacing: 15,
            alignment: WrapAlignment.center,
            children: widget.problem.choices.map((choice) {
              return _AnswerButton(
                answer: choice,
                onTap: () => widget.onAnswerSelected(choice),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimer() {
    final progress = _remainingSeconds / _totalSeconds;
    final timerColor = _getTimerColor();

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _remainingSeconds <= 3 ? _pulseAnimation.value : 1.0,
          child: Column(
            children: [
              // 원형 타이머
              SizedBox(
                width: 70,
                height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 배경 원
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: 1.0,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey.shade300,
                        ),
                      ),
                    ),
                    // 진행 원
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(timerColor),
                      ),
                    ),
                    // 숫자
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: timerColor.withValues(alpha: 0.15),
                      ),
                      child: Center(
                        child: Text(
                          '$_remainingSeconds',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: timerColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Text(
                AppLocalizations.of(context)!.remainingTime,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: timerColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnswerButton extends StatefulWidget {
  final int answer;
  final VoidCallback onTap;

  const _AnswerButton({required this.answer, required this.onTap});

  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _isPressed
                      ? [const Color(0xFFFF9800), const Color(0xFFF57C00)]
                      : [const Color(0xFFFFB74D), const Color(0xFFFF9800)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.4),
                    blurRadius: _isPressed ? 5 : 10,
                    offset: Offset(0, _isPressed ? 2 : 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${widget.answer}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
