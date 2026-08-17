import 'question.dart';

// MATH PRAC
// 5 EASY + 5 HARD

final mathPracticeQuestions = [
  // EASY
  Question('What is 2 + 3?', ['4', '5', '6'], 1),
  Question('What is 7 - 2?', ['4', '5', '6'], 1),
  Question('What is 3 + 4?', ['6', '7', '8'], 1),
  Question('What is 5 × 2?', ['8', '10', '12'], 1),
  Question('What is 10 ÷ 2?', ['4', '5', '6'], 1),

  // HARD
  Question('What is 12 + 8?', ['18', '20', '22'], 1),
  Question('What is 20 - 7?', ['12', '13', '14'], 1),
  Question('What is 4 × 6?', ['20', '24', '28'], 1),
  Question('What is 36 ÷ 6?', ['5', '6', '7'], 1),
  Question('What is 15 + 17?', ['30', '32', '34'], 1),
];

// ENGLISH PRAC
// 5 EASY + 5 HARD

final englishPracticeQuestions = [
  // EASY
  Question('Which is an animal?', ['Dog', 'Chair', 'Book'], 0),
  Question('Which is a fruit?', ['Mango', 'Table', 'Shoe'], 0),
  Question('Which is a color?', ['Blue', 'Apple', 'Chair'], 0),
  Question('Opposite of "big"?', ['Small', 'Tall', 'Long'], 0),
  Question('Plural of "cat"?', ['Cat', 'Cats', 'Cates'], 1),

  // HARD
  Question('Which word is a verb?', ['Run', 'Blue', 'Happy'], 0),
  Question('What is the opposite of "early"?',
      ['Late', 'Fast', 'Small'], 0),
  Question('Which sentence is correct?',
      ['She are happy.', 'She is happy.', 'She am happy.'], 1),
  Question('What is the plural of "child"?',
      ['Childs', 'Children', 'Childes'], 1),
  Question('Which word means the same as "big"?',
      ['Large', 'Small', 'Short'], 0),
];

// 🔬 SCIENCE PRAC
// 5 EASY + 5 HARD

final sciencePracticeQuestions = [
  // EASY
  Question('What do plants need to grow?',
      ['Water', 'Candy', 'Toys'], 0),
  Question('Which animal says "meow"?',
      ['Dog', 'Cat', 'Cow'], 1),
  Question('How many legs does a dog have?',
      ['2', '4', '6'], 1),
  Question('What do we use to see?',
      ['Eyes', 'Ears', 'Hands'], 0),
  Question('Which animal can fly?',
      ['Bird', 'Dog', 'Fish'], 0),

  // HARD
  Question('Which part of a plant absorbs water?',
      ['Roots', 'Flowers', 'Fruit'], 0),
  Question('What planet do we live on?',
      ['Mars', 'Earth', 'Jupiter'], 1),
  Question('What do humans breathe?',
      ['Oxygen', 'Candy', 'Juice'], 0),
  Question('Which organ pumps blood?',
      ['Heart', 'Brain', 'Lung'], 0),
  Question('What happens to water when it freezes?',
      ['It becomes ice', 'It becomes fire', 'It disappears'], 0),
];

// 🇵🇭 FILIPINO PRAC
// 5 EASY + 5 HARD

final filipinoPracticeQuestions = [
  // EASY
  Question('Ano ang kabaligtaran ng "malaki"?',
      ['Maliit', 'Mahaba', 'Mataas'], 0),
  Question('Alin ang hayop?',
      ['Aso', 'Mesa', 'Lapis'], 0),
  Question('Alin ang prutas?',
      ['Mangga', 'Silya', 'Sapatos'], 0),
  Question('Alin ang gulay?',
      ['Karot', 'Kendi', 'Laruan'], 0),
  Question('Ano ang gamit sa pagsulat?',
      ['Lapis', 'Kutsara', 'Sapatos'], 0),

  // HARD
  Question('Ano ang kasalungat ng "mabilis"?',
      ['Mabagal', 'Mataas', 'Malaki'], 0),
  Question('Alin ang pangngalan?',
      ['Bata', 'Tumakbo', 'Mabilis'], 0),
  Question('Ano ang kasingkahulugan ng "masaya"?',
      ['Maligaya', 'Malungkot', 'Galit'], 0),
  Question('Alin ang pandiwa?',
      ['Kumain', 'Bahay', 'Maganda'], 0),
  Question('Ano ang kasalungat ng "mainit"?',
      ['Malamig', 'Mataas', 'Mabilis'], 0),
];

// LOGIC PRAC
// 5 EASY + 5 HARD

final logicPracticeQuestions = [
  // EASY
  Question('What comes next? 1, 2, 3, __',
      ['4', '5', '6'], 0),
  Question('What comes next? A, B, C, __',
      ['D', 'E', 'F'], 0),
  Question('Which one is an animal?',
      ['Dog', 'Chair', 'Table'], 0),
  Question('Which one is different?',
      ['Apple', 'Mango', 'Dog'], 2),
  Question('Which is the biggest?',
      ['Ant', 'Elephant', 'Cat'], 1),

  // HARD
  Question('What comes next? 2, 4, 6, __',
      ['7', '8', '9'], 1),
  Question('What comes next? 5, 10, 15, __',
      ['20', '25', '30'], 0),
  Question('If today is Monday, what comes next?',
      ['Tuesday', 'Sunday', 'Friday'], 0),
  Question('Which number does not belong?',
      ['2', '4', '7'], 2),
  Question('What comes next? 10, 20, 30, __',
      ['35', '40', '50'], 1),
];