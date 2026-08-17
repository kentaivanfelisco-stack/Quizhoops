import 'package:flutter/material.dart';
import 'game.dart';
import 'question.dart';
import 'practice_questions.dart';

class Subjects extends StatefulWidget {
  const Subjects({super.key});

  @override
  State<Subjects> createState() => _SubjectsState();
}

class _SubjectsState extends State<Subjects> {
  bool practiceMode = false;
  Difficulty difficulty = Difficulty.easy;

  void openGame(
    BuildContext context,
    String name,
    List<Question> easyQuestions,
    List<Question> hardQuestions,
    List<Question> practiceQuestions,
  ) {
    final questions = practiceMode
        ? practiceQuestions
        : (difficulty == Difficulty.hard ? hardQuestions : easyQuestions);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Game(
          subject: name,
          questions: questions,
          practiceMode: practiceMode,
          difficulty: difficulty,
        ),
      ),
    );
  }

  // TOGGLE CARD

  Widget toggleCard(
    String leftLabel,
    String rightLabel,
    bool isLeftSelected,
    VoidCallback onLeft,
    VoidCallback onRight,
  ) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: const [BoxShadow(blurRadius: 6, offset: Offset(0, 3))],
    ),
    child: Row(
      children: [
        Expanded(
          child: toggleButton(leftLabel, isLeftSelected, onLeft, Colors.orange),
        ),
        Expanded(
          child: toggleButton(
            rightLabel,
            !isLeftSelected,
            onRight,
            Colors.redAccent,
          ),
        ),
      ],
    ),
  );

  Widget toggleButton(
    String label,
    bool selected,
    VoidCallback onTap,
    Color selectedColor,
  ) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: selected ? selectedColor : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: selected ? Colors.white : Colors.black54,
        ),
      ),
    ),
  );

  Widget modeToggle() => Column(
    children: [
      toggleCard(
        '🏆 Challenge',
        '📚 Practice',
        !practiceMode,
        () => setState(() => practiceMode = false),
        () => setState(() => practiceMode = true),
      ),
      const SizedBox(height: 8),
      Text(
        practiceMode
            ? 'No timer, no pressure — just 10 starter questions to learn! 📚'
            : 'Beat the clock and earn stars! 🏆',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, color: Colors.black54),
      ),
    ],
  );

  Widget difficultyToggle() {
    if (practiceMode) {
      return const Text(
        '📚 Practice always starts with the basics — no need to pick a level!',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Colors.black54),
      );
    }

    return Column(
      children: [
        toggleCard(
          '🟢 Easy',
          '🔴 Hard',
          difficulty == Difficulty.easy,
          () => setState(() => difficulty = Difficulty.easy),
          () => setState(() => difficulty = Difficulty.hard),
        ),
        const SizedBox(height: 8),
        Text(
          difficulty == Difficulty.hard
              ? 'Tougher questions.🔥'
              : 'Just right for starting out. 🙂',
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }

  // SUBJECT BUTTON

  Widget button(
    BuildContext context,
    String title,
    String icon,
    List<Question> easyQuestions,
    List<Question> hardQuestions,
    List<Question> practiceQuestions,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          onPressed: () => openGame(
            context,
            title,
            easyQuestions,
            hardQuestions,
            practiceQuestions,
          ),
          child: Text(
            '$icon  $title',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade100,

      appBar: AppBar(
        title: const Text('Choose Subject'),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            modeToggle(),
            const SizedBox(height: 14),
            difficultyToggle(),
            const SizedBox(height: 24),

            button(
              context,
              'Math',
              '🔢',
              mathQuestions,
              mathHardQuestions,
              mathPracticeQuestions,
            ),

            button(
              context,
              'English',
              '🇬🇧',
              englishQuestions,
              englishHardQuestions,
              englishPracticeQuestions,
            ),
            button(
              context,
              'Science',
              '🔬',
              scienceQuestions,
              scienceHardQuestions,
              sciencePracticeQuestions,
            ),
            button(
              context,
              'Filipino',
              '🇵🇭',
              filipinoQuestions,
              filipinoHardQuestions,
              filipinoPracticeQuestions,
            ),
            button(
              context,
              'Logic',
              '🧠',
              logicQuestions,
              logicHardQuestions,
              logicPracticeQuestions,
            ),
          ],
        ),
      ),
    );
  }
}
