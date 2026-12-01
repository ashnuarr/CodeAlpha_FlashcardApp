import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FlashcardApp());

class Flashcard {
  String question;
  String answer;
  Flashcard(this.question, this.answer);

  Map<String, String> toMap() => {'q': question, 'a': answer};
  factory Flashcard.fromMap(Map<String, dynamic> m) =>
      Flashcard(m['q'] as String, m['a'] as String);
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcard Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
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
      'cards',
      jsonEncode(_cards.map((c) => c.toMap()).toList()),
    );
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

  Future<void> _showCardDialog({Flashcard? existing}) async {
    final qController = TextEditingController(text: existing?.question ?? '');
    final aController = TextEditingController(text: existing?.answer ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Flashcard' : 'Edit Flashcard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qController,
              decoration: const InputDecoration(labelText: 'Question'),
              maxLines: null,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: aController,
              decoration: const InputDecoration(labelText: 'Answer'),
              maxLines: null,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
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
        title: const Text('Delete this card?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final hasCards = _cards.isNotEmpty;
    final card = hasCards ? _cards[_index] : null;

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text('Flashcard Quiz'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        actions: [
          if (hasCards)
            IconButton(
              tooltip: 'Edit card',
              icon: const Icon(Icons.edit),
              onPressed: () => _showCardDialog(existing: card),
            ),
          if (hasCards)
            IconButton(
              tooltip: 'Delete card',
              icon: const Icon(Icons.delete),
              onPressed: _deleteCard,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCardDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Card'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: !hasCards
                ? const Text(
                    'No flashcards yet.\nTap "Add Card" to create your first one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Card ${_index + 1} of ${_cards.length}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 220),
                          padding: const EdgeInsets.all(28),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                card!.question,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_showAnswer) ...[
                                const Divider(height: 40),
                                Text(
                                  card.answer,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    color: Colors.teal,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () =>
                            setState(() => _showAnswer = !_showAnswer),
                        icon: Icon(
                          _showAnswer ? Icons.visibility_off : Icons.visibility,
                        ),
                        label: Text(
                          _showAnswer ? 'Hide Answer' : 'Show Answer',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _index > 0 ? _previous : null,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Previous'),
                          ),
                          const SizedBox(width: 16),
                          OutlinedButton.icon(
                            onPressed: _index < _cards.length - 1
                                ? _next
                                : null,
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Next'),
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
}
