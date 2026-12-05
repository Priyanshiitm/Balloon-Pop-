import 'package:flutter/material.dart';

enum Mode { free, colors, numbers, letters, animals }

/// One thing a balloon can carry.
class Item {
  const Item(this.label, this.en, this.hi, [this.color]);
  final String label; // drawn on the balloon
  final String en; // spoken in English
  final String hi; // spoken in Hindi
  final Color? color; // fixed balloon colour (colours mode)
}

const kPalette = <Color>[
  Color(0xFFE53935),
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFFFDD835),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFFEC407A),
];

const kColors = <Item>[
  Item('', 'red', 'लाल', Color(0xFFE53935)),
  Item('', 'blue', 'नीला', Color(0xFF1E88E5)),
  Item('', 'green', 'हरा', Color(0xFF43A047)),
  Item('', 'yellow', 'पीला', Color(0xFFFDD835)),
  Item('', 'orange', 'नारंगी', Color(0xFFFB8C00)),
  Item('', 'purple', 'बैंगनी', Color(0xFF8E24AA)),
  Item('', 'pink', 'गुलाबी', Color(0xFFEC407A)),
];

const kNumbers = <Item>[
  Item('1', 'one', 'एक'),
  Item('2', 'two', 'दो'),
  Item('3', 'three', 'तीन'),
  Item('4', 'four', 'चार'),
  Item('5', 'five', 'पाँच'),
  Item('6', 'six', 'छह'),
  Item('7', 'seven', 'सात'),
  Item('8', 'eight', 'आठ'),
  Item('9', 'nine', 'नौ'),
  Item('10', 'ten', 'दस'),
];

const kLetters = <Item>[
  Item('A', 'A for apple', 'A for apple'),
  Item('B', 'B for ball', 'B for ball'),
  Item('C', 'C for cat', 'C for cat'),
  Item('D', 'D for dog', 'D for dog'),
  Item('E', 'E for elephant', 'E for elephant'),
  Item('F', 'F for fish', 'F for fish'),
  Item('G', 'G for grapes', 'G for grapes'),
  Item('H', 'H for hat', 'H for hat'),
  Item('I', 'I for ice cream', 'I for ice cream'),
  Item('J', 'J for juice', 'J for juice'),
  Item('K', 'K for kite', 'K for kite'),
  Item('L', 'L for lion', 'L for lion'),
  Item('M', 'M for mango', 'M for mango'),
  Item('N', 'N for nest', 'N for nest'),
  Item('O', 'O for orange', 'O for orange'),
  Item('P', 'P for parrot', 'P for parrot'),
  Item('Q', 'Q for queen', 'Q for queen'),
  Item('R', 'R for rabbit', 'R for rabbit'),
  Item('S', 'S for sun', 'S for sun'),
  Item('T', 'T for tiger', 'T for tiger'),
  Item('U', 'U for umbrella', 'U for umbrella'),
  Item('V', 'V for van', 'V for van'),
  Item('W', 'W for watch', 'W for watch'),
  Item('X', 'X for xylophone', 'X for xylophone'),
  Item('Y', 'Y for yo-yo', 'Y for yo-yo'),
  Item('Z', 'Z for zebra', 'Z for zebra'),
];

const kAnimals = <Item>[
  Item('🐶', 'dog', 'कुत्ता'),
  Item('🐱', 'cat', 'बिल्ली'),
  Item('🐮', 'cow', 'गाय'),
  Item('🐘', 'elephant', 'हाथी'),
  Item('🦁', 'lion', 'शेर'),
  Item('🐵', 'monkey', 'बंदर'),
  Item('🐰', 'rabbit', 'खरगोश'),
  Item('🐯', 'tiger', 'बाघ'),
  Item('🐸', 'frog', 'मेंढक'),
  Item('🦆', 'duck', 'बत्तख'),
  Item('🐴', 'horse', 'घोड़ा'),
  Item('🐟', 'fish', 'मछली'),
  Item('🦜', 'parrot', 'तोता'),
  Item('🐻', 'bear', 'भालू'),
];

class ModeInfo {
  const ModeInfo(this.mode, this.emoji, this.en, this.hi, this.color, this.items);
  final Mode mode;
  final String emoji;
  final String en;
  final String hi;
  final Color color;
  final List<Item> items;
}

const kModes = <ModeInfo>[
  ModeInfo(Mode.free, '🎈', 'Free Pop', 'गुब्बारे फोड़ो', Color(0xFFFF7043), kAnimals),
  ModeInfo(Mode.colors, '🎨', 'Colors', 'रंग', Color(0xFFAB47BC), kColors),
  ModeInfo(Mode.numbers, '🔢', 'Numbers', 'गिनती', Color(0xFF29B6F6), kNumbers),
  ModeInfo(Mode.letters, '🔤', 'ABC', 'ABC', Color(0xFF66BB6A), kLetters),
  ModeInfo(Mode.animals, '🦁', 'Animals', 'जानवर', Color(0xFFFFA726), kAnimals),
];
