import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FlashcardApp());

// ---------- Colors ----------
const Color kGold = Color(0xFFFBBF24);
const Color kNight = Color(0xFF0F1B3D);
const Color kSea = Color(0xFF0E7490);

const List<Shadow> kTextShadow = [Shadow(color: Colors.black54, blurRadius: 8)];

// ---------- Model ----------
class Flashcard {
  String question;
  String answer;
  Flashcard(this.question, this.answer);

  Map<String, String> toMap() => {'q': question, 'a': answer};
  factory Flashcard.fromMap(Map<String, dynamic> m) =>
      Flashcard(m['q'] as String, m['a'] as String);
}

// ---------- Button styles ----------
ButtonStyle primaryButton({Color? color}) => FilledButton.styleFrom(
      backgroundColor: color ?? kGold,
      foregroundColor: color == null ? kNight : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      shape: const StadiumBorder(),
      textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
    );

ButtonStyle outlineButton() => OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.black26,
      disabledForegroundColor: Colors.white30,
      side: const BorderSide(color: Colors.white60),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: const StadiumBorder(),
      textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 15),
    );

// ---------- Moving light ripples on the sea ----------
class WaterShimmerPainter extends CustomPainter {
  final double t;
  WaterShimmerPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = t * 2 * pi;
    for (int i = 0; i < 6; i++) {
      final baseY = h * (0.56 + i * 0.07);
      final amp = 4.0 + i * 2.5;
      final path = Path();
      for (double x = 0; x <= w; x += 4) {
        final y = baseY +
            sin(x / w * 2 * pi * (1.2 + i * 0.25) +
                    p * (i.isEven ? 1 : -1) +
                    i) *
                amp;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Color.fromRGBO(190, 220, 255, 0.05 + i * 0.015)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 + i * 0.6,
      );
    }
  }

  @override
  bool shouldRepaint(WaterShimmerPainter old) => old.t != t;
}

// ---------- Beach photo background ----------
class BeachBackground extends StatefulWidget {
  final Widget child;
  const BeachBackground({super.key, required this.child});

  @override
  State<BeachBackground> createState() => _BeachBackgroundState();
}

class _BeachBackgroundState extends State<BeachBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 8))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/beach_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(
                painter: WaterShimmerPainter(_c.value), size: Size.infinite),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0x55000000)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: kToolbarHeight),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Floating (gentle up and down motion) ----------
class Floating extends StatefulWidget {
  final Widget child;
  const Floating({super.key, required this.child});

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -14 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
    );
  }
}

// ---------- Moon (the question / answer lives inside it) ----------
class MoonFace extends StatelessWidget {
  final String label;
  final String text;
  final bool isAnswer;
  const MoonFace({
    super.key,
    required this.label,
    required this.text,
    required this.isAnswer,
  });

  Widget _crater(double size) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0x143A5A8C),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = min(constraints.maxWidth, 330.0);
      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.3, -0.3),
                radius: 0.95,
                colors: isAnswer
                    ? const [
                        Color(0xFFE6FFFA),
                        Color(0xFF7EE8D6),
                        Color(0xFF2DB5A3)
                      ]
                    : const [
                        Color(0xFFFFFFFF),
                        Color(0xFFDCEBFF),
                        Color(0xFFA9C8F0)
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: isAnswer
                      ? const Color(0x887EE8D6)
                      : const Color(0x99BBD8FF),
                  blurRadius: 60,
                  spreadRadius: 12,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                    left: size * 0.16,
                    top: size * 0.2,
                    child: _crater(size * 0.14)),
                Positioned(
                    right: size * 0.15,
                    top: size * 0.3,
                    child: _crater(size * 0.1)),
                Positioned(
                    left: size * 0.26,
                    bottom: size * 0.16,
                    child: _crater(size * 0.12)),
                Positioned(
                    right: size * 0.24,
                    bottom: size * 0.2,
                    child: _crater(size * 0.08)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: size * 0.62,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3,
                            color: const Color(0x990F1B3D),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          text,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: kNight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ---------- App ----------
class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcard Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: kSea, useMaterial3: true),
      home: const FlashcardPage(),
    );
  }
}

class FlashcardPage extends StatefulWidget {
  const FlashcardPage({super.key});

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> {
  List<Flashcard> _cards = [];
  int _index = 0;
  bool _showAnswer = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('cards');
    if (saved != null) {
      final list = jsonDecode(saved) as List;
      _cards = list
          .map((e) => Flashcard.fromMap(e as Map<String, dynamic>))
          .toList();
    } else {
      _cards = [
        Flashcard('What is the capital of France?', 'Paris'),
        Flashcard('What is 12 x 12?', '144'),
        Flashcard('Which planet is known as the Red Planet?', 'Mars'),
        Flashcard('Who wrote Romeo and Juliet?', 'William Shakespeare'),
        Flashcard('What is the chemical symbol for water?', 'H2O'),
      ];
    }
    setState(() => _loading = false);
  }

  Future<void> _saveCards() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'cards', jsonEncode(_cards.map((c) => c.toMap()).toList()));
  }

  void _next() {
    if (_index < _cards.length - 1) {
      setState(() {
        _index++;
        _showAnswer = false;
      });
    }
  }

  void _previous() {
    if (_index > 0) {
      setState(() {
        _index--;
        _showAnswer = false;
      });
    }
  }

  Future<void> _shuffleCards() async {
    if (_cards.length < 2) return;
    setState(() {
      _cards.shuffle();
      _index = 0;
      _showAnswer = false;
    });
    await _saveCards();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Cards shuffled!'), duration: Duration(seconds: 1)),
    );
  }

  void _startQuiz() {
    if (_cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add some cards first')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuizPage(cards: _cards)),
    );
  }

  Future<void> _showCardDialog({Flashcard? existing}) async {
    final qController = TextEditingController(text: existing?.question ?? '');
    final aController = TextEditingController(text: existing?.answer ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(existing == null ? 'Add Flashcard' : 'Edit Flashcard',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qController,
              decoration: const InputDecoration(
                  labelText: 'Question', border: OutlineInputBorder()),
              maxLines: null,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: aController,
              decoration: const InputDecoration(
                  labelText: 'Answer', border: OutlineInputBorder()),
              maxLines: null,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kSea),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != true) return;
    final q = qController.text.trim();
    final a = aController.text.trim();
    if (q.isEmpty || a.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question and answer cannot be empty')),
      );
      return;
    }

    setState(() {
      if (existing == null) {
        _cards.add(Flashcard(q, a));
        _index = _cards.length - 1;
      } else {
        existing.question = q;
        existing.answer = a;
      }
      _showAnswer = false;
    });
    await _saveCards();
  }

  Future<void> _deleteCard() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Delete this card?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() {
      _cards.removeAt(_index);
      if (_index >= _cards.length) _index = _cards.length - 1;
      if (_index < 0) _index = 0;
      _showAnswer = false;
    });
    await _saveCards();
  }

  Widget _flipTransition(Widget child, Animation<double> animation) {
    final rotate = Tween(begin: pi, end: 0.0).animate(animation);
    return AnimatedBuilder(
      animation: rotate,
      child: child,
      builder: (context, child) {
        final isUnder = child!.key != ValueKey(_showAnswer);
        var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
        tilt *= isUnder ? -1.0 : 1.0;
        final value = isUnder ? min(rotate.value, pi / 2) : rotate.value;
        return Transform(
          transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
          alignment: Alignment.center,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0B1033),
        body: Center(child: CircularProgressIndicator(color: kGold)),
      );
    }

    final hasCards = _cards.isNotEmpty;
    final card = hasCards ? _cards[_index] : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF0B1033),
      appBar: AppBar(
        title: Text('Flashcard Quiz',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                shadows: kTextShadow)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (hasCards)
            IconButton(
                tooltip: 'Shuffle cards',
                icon: const Icon(Icons.shuffle),
                onPressed: _shuffleCards),
          if (hasCards)
            IconButton(
                tooltip: 'Start quiz',
                icon: const Icon(Icons.quiz),
                onPressed: _startQuiz),
          if (hasCards)
            IconButton(
                tooltip: 'Edit card',
                icon: const Icon(Icons.edit),
                onPressed: () => _showCardDialog(existing: card)),
          if (hasCards)
            IconButton(
                tooltip: 'Delete card',
                icon: const Icon(Icons.delete),
                onPressed: _deleteCard),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGold,
        foregroundColor: kNight,
        onPressed: () => _showCardDialog(),
        icon: const Icon(Icons.add),
        label: Text('Add Card',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: BeachBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: !hasCards
                  ? Text(
                      'No flashcards yet.\nTap "Add Card" to create your first one.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 20,
                          color: Colors.white,
                          shadows: kTextShadow),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Card ${_index + 1} of ${_cards.length}',
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: Colors.white,
                                shadows: kTextShadow,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: (_index + 1) / _cards.length,
                          minHeight: 8,
                          color: kGold,
                          backgroundColor: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 28),
                        Floating(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _showAnswer = !_showAnswer),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 450),
                              transitionBuilder: _flipTransition,
                              switchInCurve: Curves.easeInBack,
                              switchOutCurve: Curves.easeInBack.flipped,
                              child: _showAnswer
                                  ? MoonFace(
                                      key: const ValueKey(true),
                                      label: 'ANSWER',
                                      text: card!.answer,
                                      isAnswer: true)
                                  : MoonFace(
                                      key: const ValueKey(false),
                                      label: 'QUESTION',
                                      text: card!.question,
                                      isAnswer: false),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text('Tap the moon to flip it',
                            style: GoogleFonts.poppins(
                                color: Colors.white70, shadows: kTextShadow)),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: primaryButton(),
                          onPressed: () =>
                              setState(() => _showAnswer = !_showAnswer),
                          icon: Icon(_showAnswer
                              ? Icons.visibility_off
                              : Icons.visibility),
                          label:
                              Text(_showAnswer ? 'Hide Answer' : 'Show Answer'),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              style: outlineButton(),
                              onPressed: _index > 0 ? _previous : null,
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Previous'),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              style: outlineButton(),
                              onPressed:
                                  _index < _cards.length - 1 ? _next : null,
                              icon: const Icon(Icons.arrow_forward),
                              label: const Text('Next'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 70),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- Quiz ----------
class QuizPage extends StatefulWidget {
  final List<Flashcard> cards;
  const QuizPage({super.key, required this.cards});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late List<Flashcard> _deck;
  int _i = 0;
  int _score = 0;
  bool _reveal = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  void _startNewRound() {
    _deck = List.of(widget.cards)..shuffle();
    _i = 0;
    _score = 0;
    _reveal = false;
    _done = false;
  }

  void _answer(bool knewIt) {
    setState(() {
      if (knewIt) _score++;
      if (_i < _deck.length - 1) {
        _i++;
        _reveal = false;
      } else {
        _done = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF0B1033),
      appBar: AppBar(
        title: Text('Quiz Mode',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                shadows: kTextShadow)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BeachBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _done ? _buildResult() : _buildQuestion(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final card = _deck[_i];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Question ${_i + 1} of ${_deck.length}',
            style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.white,
                shadows: kTextShadow,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: _i / _deck.length,
          minHeight: 8,
          color: kGold,
          backgroundColor: Colors.white24,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 28),
        Floating(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: _reveal
                ? MoonFace(
                    key: ValueKey('a$_i'),
                    label: 'ANSWER',
                    text: card.answer,
                    isAnswer: true)
                : MoonFace(
                    key: ValueKey('q$_i'),
                    label: 'QUESTION',
                    text: card.question,
                    isAnswer: false),
          ),
        ),
        const SizedBox(height: 28),
        if (!_reveal)
          FilledButton.icon(
            style: primaryButton(),
            onPressed: () => setState(() => _reveal = true),
            icon: const Icon(Icons.visibility),
            label: const Text('Show Answer'),
          )
        else
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                style: primaryButton(color: Colors.red.shade400),
                onPressed: () => _answer(false),
                icon: const Icon(Icons.close),
                label: const Text('Still learning'),
              ),
              FilledButton.icon(
                style: primaryButton(color: Colors.green.shade600),
                onPressed: () => _answer(true),
                icon: const Icon(Icons.check),
                label: const Text('I knew it'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildResult() {
    final percent = (_score / _deck.length * 100).round();
    String message;
    if (percent == 100) {
      message = 'Perfect score! Amazing!';
    } else if (percent >= 70) {
      message = 'Great job! Keep it up!';
    } else if (percent >= 40) {
      message = 'Good effort. Practice makes perfect.';
    } else {
      message = 'Keep studying, you will get there!';
    }

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xAA081A3A),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events, size: 90, color: kGold),
          const SizedBox(height: 12),
          Text('Quiz Complete!',
              style: GoogleFonts.poppins(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 12),
          Text('You scored $_score out of ${_deck.length}',
              style: GoogleFonts.poppins(fontSize: 20, color: Colors.white70)),
          const SizedBox(height: 8),
          Text('$percent%',
              style: GoogleFonts.poppins(
                  fontSize: 64, fontWeight: FontWeight.w800, color: kGold)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 18, color: Colors.white70)),
          const SizedBox(height: 28),
          FilledButton.icon(
            style: primaryButton(),
            onPressed: () => setState(_startNewRound),
            icon: const Icon(Icons.replay),
            label: const Text('Try Again'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: outlineButton(),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.home),
            label: const Text('Back to Cards'),
          ),
        ],
      ),
    );
  }
}
