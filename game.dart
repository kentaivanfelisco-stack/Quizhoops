import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'question.dart';

enum Shot { idle, rise, result, fall }

class Game extends StatefulWidget {
  final String subject;
  final List<Question> questions;
  final bool practiceMode;
  final Difficulty difficulty;

  const Game({
    super.key,
    required this.subject,
    required this.questions,
    this.practiceMode = false,
    this.difficulty = Difficulty.easy,
  });

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> with SingleTickerProviderStateMixin {
  final random = Random();
  late List<Question> qs;
  late AnimationController ballController;

  int current = 0, score = 0, lives = 3, highScore = 0;
  int streak = 0, timeLeft = 15;
  Timer? timer;

  bool newRecord = false;
  Shot shot = Shot.idle;
  bool? correct;
  bool feedback = false;

  // Rewards / badges tracking
  int sessionAnswered = 0;
  int sessionCorrect = 0;
  int startScore = 0;
  Set<String> unlockedBadges = {};
  List<String> newlyUnlocked = [];
  Set<String> sessionShownBadges = {}; // 👈 added: tracks repeatable badges shown this session
  bool practiceRoundNotified = false;

  // 😊 Mascot + encouragement
  String mascotEmoji = '🙂';
  String feedbackMessage = '';

  final positiveMessages = [
    'Perfect Shot! 🏀',
    'Awesome! 🔥',
    'Great Job! ⭐',
    'Nice Shot! 😊',
  ];
  final tryAgainMessages = ['Nice Try! 😊', 'Almost! 💪', 'Keep Going! 🌟'];

  static const time = Duration(milliseconds: 320);

  String get highScoreKey =>
      'highscore_${widget.subject}_${widget.difficulty.name}';

  //  Hard mode
  int get pointsPerCorrect => widget.difficulty == Difficulty.hard ? 5 : 3;

  // Points earned THIS round only
  int get sessionScore => score - startScore;

  int get stars {
    if (sessionScore >= 30) return 3;
    if (sessionScore >= 15) return 2;
    if (sessionScore > 0) return 1;
    return 0;
  }

  @override
  void initState() {
    super.initState();
    ballController = AnimationController(vsync: this, duration: time * 3);
    reset();
    loadHighScore();
    loadBadges();
    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    ballController.dispose();
    super.dispose();
  }

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      highScore = prefs.getInt(highScoreKey) ?? 0;
      if (current == 0 && score == 0 && shot == Shot.idle) {
        score = highScore;
        startScore = highScore;
      }
    });
  }

  Future<void> saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(highScoreKey, highScore);
  }

  Future<void> loadBadges() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      unlockedBadges = (prefs.getStringList('badges') ?? []).toSet();
    });
  }

  Future<void> saveBadges() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('badges', unlockedBadges.toList());
  }

  void unlockBadge(
    String id,
    String title,
    String emoji, {
    bool repeatable = false,
  }) {
    if (repeatable) {
      if (sessionShownBadges.contains(id)) return;
      sessionShownBadges.add(id);
    } else {
      if (unlockedBadges.contains(id)) return;
      unlockedBadges.add(id);
      saveBadges();
    }

    newlyUnlocked.add('$emoji $title');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$emoji New Badge: $title!'),
          backgroundColor: Colors.purple,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void checkBadges() {
    if (sessionAnswered == 1) unlockBadge('first_shot', 'First Shot', '🏀');
    if (sessionCorrect == 5) unlockBadge('five_correct', '5 Correct!', '🔥');
    if (streak == 5) {
      unlockBadge('smart_player', 'Smart Player', '⭐', repeatable: true);
    }
    if (streak == 10) {
      unlockBadge('quiz_master', 'Quiz Master', '🔥', repeatable: true);
    }
    if (streak == 15) {
      unlockBadge('genius_mind', 'Genius Mind', '🧠', repeatable: true);
    }
    if (streak == 20) {
      unlockBadge('unstoppable', 'Unstoppable', '🏆', repeatable: true);
    }
    if (streak == 25) {
      unlockBadge('quiz_legend', 'Quiz Legend', '👑', repeatable: true);
    }
    if (streak == 30) {
      unlockBadge('ultimate_player', 'Ultimate Player', '💎', repeatable: true);
    }
  }

  void reset() {
    //  Practice keeps
    //  Challenge shuffles
    qs = widget.practiceMode
        ? [...widget.questions]
        : ([...widget.questions]..shuffle(random));
    current = 0;
    score = highScore;
    startScore = highScore;
    lives = 3;
    streak = 0;
    timeLeft = 15;
    shot = Shot.idle;
    correct = null;
    feedback = false;
    newRecord = false;
    sessionAnswered = 0;
    sessionCorrect = 0;
    newlyUnlocked = [];
    sessionShownBadges = {}; // 👈 added: reset every new game/round
    practiceRoundNotified = false;
    mascotEmoji = '🙂';
    feedbackMessage = '';
  }

  // TIMER

  void startTimer() {
    timer?.cancel();
    if (widget.practiceMode) return; // 📚 no timer in practice mode

    setState(() => timeLeft = 15);

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || shot != Shot.idle) return;
      setState(() => timeLeft--);
      if (timeLeft <= 0) timeUp();
    });
  }

  void timeUp() {
    if (shot != Shot.idle) return;
    timer?.cancel();
    sessionAnswered++;

    setState(() {
      correct = false;
      if (!widget.practiceMode) lives--;
      streak = 0;
      shot = Shot.rise;
    });
    ballController.forward(from: 0);

    checkBadges();
    _resolveShot();
  }

  // NEXT QUESTION

  void nextQuestion() {
    final last = qs[current];
    current++;

    if (current >= qs.length) {
      current = 0;
      qs.shuffle(random);
      if (qs.length > 1 && qs.first == last) {
        final tmp = qs[0];
        qs[0] = qs[1];
        qs[1] = tmp;
      }

      // finished a full round in practice mode
      if (widget.practiceMode && !practiceRoundNotified) {
        practiceRoundNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('🎉 Great practice! Keep going anytime!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        });
      }
    }
  }

  // ANSWER

  void answer(int i) {
    if (shot != Shot.idle) return;
    timer?.cancel();

    correct = i == qs[current].answer;
    sessionAnswered++;

    setState(() {
      shot = Shot.rise;

      if (correct!) {
        score += pointsPerCorrect;
        sessionCorrect++;
        if (!widget.practiceMode) {
          streak++;
          if (streak % 3 == 0) score += pointsPerCorrect;
        }
        if (score > highScore) {
          highScore = score;
          newRecord = true;
        }
      } else {
        if (!widget.practiceMode) lives--;
        streak = 0;
      }
    });
    ballController.forward(from: 0);

    if (score > highScore) saveHighScore();

    if (!widget.practiceMode) checkBadges();
    _resolveShot();
  }

  // SHARED SHOT SEQUENCE (rise -> result -> fall -> next/gameOver)

  void _resolveShot() {
    Future.delayed(time, () {
      if (!mounted) return;
      setState(() {
        shot = Shot.result;
        feedback = true;
        feedbackMessage = correct!
            ? positiveMessages[random.nextInt(positiveMessages.length)]
            : tryAgainMessages[random.nextInt(tryAgainMessages.length)];
        mascotEmoji = correct! ? '😄' : '🤔';
      });
    });

    Future.delayed(time * 2, () {
      if (mounted) setState(() => shot = Shot.fall);
    });

    Future.delayed(time * 3, () {
      if (!mounted) return;
      if (!widget.practiceMode && lives <= 0) {
        gameOver();
        return;
      }
      setState(() {
        shot = Shot.idle;
        feedback = false;
        correct = null;
        ballController.value = 0;
        nextQuestion();
      });
      startTimer();
    });
  }

  // GAME OVER

  void gameOver() {
    timer?.cancel();
    final earnedStars = stars;
    mascotEmoji = newRecord ? '🥳' : '😴';

    final highScoreLine = newRecord
        ? '🎉 New High Score!'
        : 'High Score: $highScore';
    final starsLine = ('⭐' * earnedStars) + ('☆' * (3 - earnedStars));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('🏀 Game Over!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.subject}\nScore: $score points\n$highScoreLine'),
            const SizedBox(height: 12),
            Center(
              child: Text(starsLine, style: const TextStyle(fontSize: 34)),
            ),
            if (newlyUnlocked.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                '🎖️ New Badges:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...newlyUnlocked.map((b) => Text(b)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(reset);
              startTimer();
            },
            child: const Text('PLAY AGAIN'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('SUBJECTS'),
          ),
        ],
      ),
    );
  }

  // RING

  Widget ring() => Positioned(
    top: 15,
    child: Column(
      children: [
        Container(
          width: 70,
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Container(
          width: 55,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        CustomPaint(size: const Size(55, 28), painter: NetPainter()),
      ],
    ),
  );

  // BALL

  // Real arc shot
  // driven by ballController.
  static const double startBottom = 20;
  static const double peakBottom = 235; // apex, above the rim
  static const double startX = 0;

  double _bezier(double p0, double p1, double p2, double t) {
    final mt = 1 - t;
    return mt * mt * p0 + 2 * mt * t * p1 + t * t * p2;
  }

  Widget ball() => AnimatedBuilder(
    animation: ballController,
    builder: (context, child) {
      final t = ballController.value;
      final isCorrect = correct ?? true;

      // Made shots drop
      // clip the rim and deflect off
      final endBottom = isCorrect ? 190.0 : 20.0;
      final controlX = isCorrect ? 0.0 : 30.0;
      final endX = isCorrect ? 0.0 : 65.0;

      final bottomPos = _bezier(startBottom, peakBottom, endBottom, t);
      final xPos = _bezier(startX, controlX, endX, t);

      // Swish fade for made shots.
      double opacity = 1;
      if (t > 0 && isCorrect && t > 0.8) {
        opacity = (1 - (t - 0.8) / 0.2).clamp(0.0, 1.0);
      }

      final spin = t * pi * 1.6;

      return Positioned(
        bottom: bottomPos,
        child: Transform.translate(
          offset: Offset(xPos, 0),
          child: Transform.rotate(
            angle: spin,
            child: Opacity(
              opacity: opacity,
              child: const Text('🏀', style: TextStyle(fontSize: 50)),
            ),
          ),
        ),
      );
    },
  );

  // MASCOT

  Widget mascot() => Positioned(
    top: 10,
    left: 10,
    child: Text(mascotEmoji, style: const TextStyle(fontSize: 32)),
  );

  // ANSWERS

  Widget answers(Question q) => Column(
    children: List.generate(
      q.choices.length,
      (i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: () => answer(i),
            child: Text(q.choices[i], style: const TextStyle(fontSize: 20)),
          ),
        ),
      ),
    ),
  );

  // COURT

  Widget court(Question q) => Expanded(
    flex: 2,
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.brown.shade400,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            top: 20,
            right: 25,
            child: Text('🏀 🏀', style: TextStyle(fontSize: 35)),
          ),
          mascot(),
          ring(),
          ball(),
          if (feedback)
            Positioned(
              top: 65,
              child: Column(
                children: [
                  Text(
                    correct!
                        ? (streak >= 2
                              ? '🔥 $streak x STREAK!'
                              : feedbackMessage)
                        : (timeLeft <= 0 && !widget.practiceMode
                              ? "⏰ Time's Up!"
                              : feedbackMessage),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: correct!
                          ? Colors.greenAccent
                          : Colors.red.shade300,
                    ),
                  ),
                  if (!correct!)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '💡 Answer: ${q.choices[q.answer]}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  // UI

  @override
  Widget build(BuildContext context) {
    final q = qs[current];

    return Scaffold(
      backgroundColor: Colors.orange.shade100,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🏀 ${widget.subject}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: widget.difficulty == Difficulty.hard
                    ? Colors.redAccent
                    : Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.difficulty == Difficulty.hard ? 'HARD' : 'EASY',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Score: $score',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!widget.practiceMode)
                  Text(
                    '⏱️ $timeLeft',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: timeLeft <= 3 ? Colors.red : Colors.black,
                    ),
                  ),
                Text(
                  widget.practiceMode ? '♾️' : '❤️' * lives,
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(height: 5),
            if (widget.practiceMode)
              const Text(
                '📚 Practice Mode — take your time!',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
            if (streak > 0)
              Text(
                '🔥 $streak STREAK!',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 15),
            court(q),
            const SizedBox(height: 20),
            Text(
              q.question,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            answers(q),
          ],
        ),
      ),
    );
  }
}

// NET PAINTER

class NetPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 6; i++) {
      final x = i * s.width / 5;
      final end = s.width / 2 + (x - s.width / 2) * .35;
      c.drawLine(Offset(x, 0), Offset(end, s.height), p);
    }

    c.drawLine(
      Offset(s.width * .12, s.height * .45),
      Offset(s.width * .88, s.height * .45),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}