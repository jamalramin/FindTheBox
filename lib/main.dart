import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0B0F19);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Orbit Shift',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD8FF70),
          surface: Color(0xFF0B0F19),
        ),
      ),
      home: const ZohalGame(),
    );
  }
}

enum _Difficulty { easy, medium, hard, veryHard }

extension on _Difficulty {
  String get label => switch (this) {
    _Difficulty.easy => 'Easy',
    _Difficulty.medium => 'Medium',
    _Difficulty.hard => 'Hard',
    _Difficulty.veryHard => 'Very Hard',
  };

  String get description => switch (this) {
    _Difficulty.easy => 'Learn the ropes at your own pace.',
    _Difficulty.medium => 'A faster, balanced challenge.',
    _Difficulty.hard => 'Maximum speed, no room for error.',
    _Difficulty.veryHard => 'An endurance test for expert pilots.',
  };

  int get cardCount => switch (this) {
    _Difficulty.easy => 12,
    _Difficulty.medium => 24,
    _Difficulty.hard => 36,
    _Difficulty.veryHard => 48,
  };

  Color get accent => switch (this) {
    _Difficulty.easy => const Color(0xFFD8FF70),
    _Difficulty.medium => const Color(0xFFFFC978),
    _Difficulty.hard => const Color(0xFFFF91BF),
    _Difficulty.veryHard => const Color(0xFFC49BFF),
  };

  IconData get icon => switch (this) {
    _Difficulty.easy => Icons.signal_cellular_alt_rounded,
    _Difficulty.medium => Icons.signal_cellular_alt_rounded,
    _Difficulty.hard => Icons.signal_cellular_alt_rounded,
    _Difficulty.veryHard => Icons.signal_cellular_alt_rounded,
  };
}

class ZohalGame extends StatefulWidget {
  const ZohalGame({super.key});

  @override
  State<ZohalGame> createState() => _ZohalGameState();
}

class _ZohalGameState extends State<ZohalGame> {
  static const List<String> _symbols = [
    '🌈',
    '🦄',
    '🌸',
    '⭐',
    '🐼',
    '🍓',
    '🌙',
    '🚀',
    '🪐',
    '☄️',
    '🌻',
    '🐱',
    '🍉',
    '🦋',
    '🎈',
    '🍀',
    '🐳',
    '💎',
    '🐙',
    '🍄',
    '🧸',
    '🪁',
    '🧁',
    '🌟',
  ];

  final Random _random = Random();
  final Set<int> _openCards = {};
  final Set<int> _matchedCards = {};
  _Difficulty _difficulty = _Difficulty.easy;
  List<String> _cards = [];
  int? _firstCardIndex;
  int _moves = 0;
  bool _locked = false;
  bool _hasStarted = false;
  Timer? _flipTimer;

  @override
  void dispose() {
    _flipTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _flipTimer?.cancel();
    final symbols = _symbols.take(_difficulty.cardCount ~/ 2).toList();
    _cards = [...symbols, ...symbols]..shuffle(_random);
    _openCards.clear();
    _matchedCards.clear();
    _firstCardIndex = null;
    _moves = 0;
    _locked = false;
    setState(() {
      _hasStarted = true;
    });
  }

  void _returnToWelcome() {
    _flipTimer?.cancel();
    setState(() {
      _hasStarted = false;
      _openCards.clear();
      _matchedCards.clear();
      _firstCardIndex = null;
      _moves = 0;
      _locked = false;
    });
  }

  void _tapCard(int index) {
    if (_locked ||
        _openCards.contains(index) ||
        _matchedCards.contains(index)) {
      return;
    }

    setState(() {
      _openCards.add(index);
    });

    if (_firstCardIndex == null) {
      _firstCardIndex = index;
      return;
    }

    final firstIndex = _firstCardIndex!;
    _firstCardIndex = null;
    _moves++;

    if (_cards[firstIndex] == _cards[index]) {
      setState(() {
        _matchedCards.addAll([firstIndex, index]);
      });
      if (_matchedCards.length == _cards.length) {
        _flipTimer = Timer(const Duration(milliseconds: 500), _showWinDialog);
      }
      return;
    }

    _locked = true;
    _flipTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _openCards.remove(firstIndex);
        _openCards.remove(index);
        _locked = false;
      });
    });
  }

  Future<void> _showWinDialog() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text('Signal locked!'),
        content: Text('All pairs found in $_moves moves. Great work, pilot.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _startGame();
            },
            child: const Text('Play again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: _hasStarted ? 560 : 440,
                    minHeight: max(0, constraints.maxHeight - 44),
                  ),
                  child: Container(
                    padding: EdgeInsets.all(
                      constraints.maxWidth < 400 ? 18 : 22,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B0F19),
                      borderRadius: BorderRadius.zero,
                    ),
                    child: _hasStarted ? _buildGame() : _buildWelcome(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrandHeader(),
        const SizedBox(height: 20),
        const _OrbitIllustration(),
        const SizedBox(height: 24),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Color(0xFFD8FF70), size: 15),
            const SizedBox(width: 8),
            Text(
              'WELCOME, PILOT',
              style: TextStyle(
                color: const Color(0xFFD8FF70),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Ready to launch?',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: const Color(0xFFF4F6FC),
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pick a difficulty to start your run.',
          style: TextStyle(color: Color(0xFF9AA6BD), fontSize: 15),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Zohal ❤️😍 Ramin',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFFF91BF),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Choose difficulty',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFFF4F6FC),
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              '01–04',
              style: TextStyle(
                color: Color(0xFF9AA6BD),
                fontSize: 11,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._Difficulty.values.map(_buildDifficultyOption),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            key: const ValueKey('start-game'),
            onPressed: _startGame,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD8FF70),
              foregroundColor: const Color(0xFF10140A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Start game'),
                SizedBox(width: 10),
                Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'New here? Easy is a good place to start.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9AA6BD), fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFD8FF70),
            borderRadius: BorderRadius.zero,
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFF17200B),
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'ORBIT SHIFT',
          style: TextStyle(
            color: Color(0xFFF4F6FC),
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 1.5,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF34415A)),
            borderRadius: BorderRadius.zero,
          ),
          child: const Text(
            'ARCADE / 01',
            style: TextStyle(
              color: Color(0xFFD4DDF0),
              fontSize: 9,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultyOption(_Difficulty difficulty) {
    final selected = _difficulty == difficulty;
    final accent = difficulty.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Semantics(
        button: true,
        selected: selected,
        label: '${difficulty.label}, ${difficulty.cardCount} cards',
        child: GestureDetector(
          key: ValueKey('difficulty-${difficulty.name}'),
          onTap: () => setState(() => _difficulty = difficulty),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF202D2A)
                  : const Color(0xFF141E2E),
              border: Border.all(
                color: selected
                    ? accent.withValues(alpha: 0.75)
                    : const Color(0xFF2E3B53),
              ),
              borderRadius: BorderRadius.zero,
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.zero,
                  ),
                  child: Icon(difficulty.icon, color: accent, size: 22),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        difficulty.label,
                        style: const TextStyle(
                          color: Color(0xFFF4F6FC),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${difficulty.description} ${difficulty.cardCount} boxes.',
                        style: const TextStyle(
                          color: Color(0xFF9AA6BD),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? accent : const Color(0xFF71809B),
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGame() {
    final columns = switch (_difficulty) {
      _Difficulty.hard || _Difficulty.veryHard => 6,
      _Difficulty.easy || _Difficulty.medium => 4,
    };
    final spacing = switch (_difficulty) {
      _Difficulty.veryHard => 6.0,
      _Difficulty.hard => 7.0,
      _Difficulty.easy || _Difficulty.medium => 10.0,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrandHeader(),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_difficulty.label.toUpperCase()} RUN',
                    style: const TextStyle(
                      color: Color(0xFFD8FF70),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Find every pair',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFFF4F6FC),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('change-difficulty'),
              onPressed: _returnToWelcome,
              tooltip: 'Change difficulty',
              icon: const Icon(Icons.tune_rounded),
              color: const Color(0xFF9AA6BD),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFF141E2E),
            borderRadius: BorderRadius.zero,
            border: Border.all(color: const Color(0xFF2E3B53)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.grid_view_rounded,
                color: Color(0xFFD8FF70),
                size: 17,
              ),
              const SizedBox(width: 8),
              Text(
                '${_cards.length} boxes',
                style: const TextStyle(
                  color: Color(0xFFE7ECF7),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                'MOVES  $_moves',
                style: const TextStyle(
                  color: Color(0xFFB7C2D8),
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                key: const ValueKey('restart-game'),
                onPressed: _startGame,
                tooltip: 'Restart',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                color: const Color(0xFFD8FF70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.builder(
              key: const ValueKey('game-board'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: 0.92,
              ),
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final isOpen =
                    _openCards.contains(index) || _matchedCards.contains(index);
                final isMatched = _matchedCards.contains(index);
                return GestureDetector(
                  key: ValueKey('card-$index'),
                  onTap: () => _tapCard(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isMatched
                          ? const Color(0xFF283526)
                          : isOpen
                          ? const Color(0xFF29344A)
                          : const Color(0xFF18243A),
                      borderRadius: BorderRadius.zero,
                      border: Border.all(
                        color: isMatched
                            ? const Color(0xFFD8FF70)
                            : const Color(0xFF354460),
                        width: isMatched ? 1.5 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: Text(
                        isOpen ? _cards[index] : '✦',
                        key: ValueKey('$index-$isOpen'),
                        style: TextStyle(
                          fontSize: constraints.maxWidth / columns * 0.38,
                          color: const Color(0xFFD8FF70),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Match the signals to clear your sector.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9AA6BD), fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _OrbitIllustration extends StatelessWidget {
  const _OrbitIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF15213A),
        border: Border.all(color: const Color(0xFF3A4B6D)),
        borderRadius: BorderRadius.zero,
      ),
      child: CustomPaint(
        painter: _OrbitPainter(),
        child: const Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ORBIT SCAN',
                style: TextStyle(
                  color: Color(0xFFC7D4F2),
                  fontSize: 9,
                  letterSpacing: 1.5,
                ),
              ),
              Spacer(),
              Row(
                children: [
                  Icon(Icons.circle, color: Color(0xFFD8FF70), size: 7),
                  SizedBox(width: 6),
                  Text(
                    'SIGNAL LOCKED',
                    style: TextStyle(
                      color: Color(0xFFD8FF70),
                      fontSize: 9,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'SECTOR 01',
                    style: TextStyle(
                      color: Color(0xFFD4DDF0),
                      fontSize: 9,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF7890BD).withValues(alpha: 0.13)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final center = Offset(size.width / 2, size.height / 2);
    final orbitPaint = Paint()
      ..color = const Color(0xFF8DA4D1).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, size.height * 0.24, orbitPaint);
    canvas.drawCircle(center, size.height * 0.36, orbitPaint);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.62,
        height: size.height * 0.34,
      ),
      orbitPaint,
    );
    canvas.rotate(0.9);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.58,
        height: size.height * 0.3,
      ),
      orbitPaint,
    );
    canvas.restore();

    final planetPaint = Paint()..color = const Color(0xFFD8FF70);
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.23, center.dy - size.height * 0.2),
      4,
      planetPaint,
    );
    final crossPaint = Paint()
      ..color = const Color(0xFFD8FF70)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(
      Offset(center.dx - 18, center.dy),
      Offset(center.dx + 18, center.dy),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - 18),
      Offset(center.dx, center.dy + 18),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) => false;
}
