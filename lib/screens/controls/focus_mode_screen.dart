import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FocusModeScreen extends StatefulWidget {
  const FocusModeScreen({super.key});

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  Timer? _timer;
  int _secondsRemaining = 1500; // 25 minutes
  bool _isActive = false;

  final List<String> _quotes = [
    "Focus is the art of saying no.",
    "Be where your feet are.",
    "Your future self will thank you.",
    "Mindfulness over mindless scrolling.",
    "Small steps, big results."
  ];
  int _quoteIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  void _toggleTimer() {
    setState(() {
      if (_isActive) {
        _timer?.cancel();
        _isActive = false;
        _pulseController.stop();
      } else {
        _isActive = true;
        _pulseController.repeat(reverse: true);
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (_secondsRemaining > 0) {
            setState(() => _secondsRemaining--);
            if (_secondsRemaining % 300 == 0) { // Change quote every 5 mins
              setState(() => _quoteIndex = (_quoteIndex + 1) % _quotes.length);
            }
          } else {
            _timer?.cancel();
            setState(() => _isActive = false);
            _pulseController.stop();
          }
        });
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = 1500;
      _isActive = false;
      _pulseController.stop();
    });
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress = _secondsRemaining / 1500;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0E17),
      appBar: AppBar(
        title: Text('Focus Mode', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Text(
              'Deep Work Session',
              style: GoogleFonts.inter(letterSpacing: 2, color: Colors.white38, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 48),
            _buildTimerCircle(progress),
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                '"${_quotes[_quoteIndex]}"',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.white70),
              ),
            ),
            const Spacer(),
            _buildControlButtons(),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerCircle(double progress) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              if (_isActive)
                BoxShadow(
                  color: const Color(0xFF6C63FF).withOpacity(0.2 * _pulseController.value),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 260,
                height: 260,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  color: const Color(0xFF6C63FF),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _formatTime(_secondsRemaining),
                    style: GoogleFonts.outfit(fontSize: 64, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _isActive ? 'CONCENTRATE' : 'READY?',
                    style: GoogleFonts.inter(letterSpacing: 4, fontSize: 12, color: Colors.white38),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!_isActive && _secondsRemaining < 1500)
          IconButton(
            onPressed: _resetTimer,
            icon: const Icon(Icons.refresh, size: 32, color: Colors.white38),
          ),
        const SizedBox(width: 24),
        GestureDetector(
          onTap: _toggleTimer,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _isActive ? Colors.red.withOpacity(0.1) : const Color(0xFF6C63FF),
              shape: BoxShape.circle,
              border: _isActive ? Border.all(color: Colors.redAccent, width: 2) : null,
            ),
            child: Icon(
              _isActive ? Icons.stop : Icons.play_arrow,
              size: 40,
              color: _isActive ? Colors.redAccent : Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 24),
        if (!_isActive)
          const IconButton(
            onPressed: null, // Placeholder for settings/duration
            icon: Icon(Icons.settings, size: 32, color: Colors.white12),
          ),
      ],
    );
  }
}
