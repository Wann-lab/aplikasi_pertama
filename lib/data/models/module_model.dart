import 'package:flutter/material.dart';

enum QuestionDifficulty {
  mudah,
  sedang,
  sulit,
}

extension QuestionDifficultyX on QuestionDifficulty {
  String get label {
    switch (this) {
      case QuestionDifficulty.mudah:
        return 'Dasar';
      case QuestionDifficulty.sedang:
        return 'Menengah';
      case QuestionDifficulty.sulit:
        return 'HOTS';
    }
  }
}

class LessonSection {
  const LessonSection({
    required this.title,
    required this.body,
    this.points = const <String>[],
  });

  final String title;
  final String body;
  final List<String> points;
}

class LearningModule {
  const LearningModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.estimatedMinutes,
    required this.sections,
    this.categoryGroup = 'Umum',
    this.difficulty = QuestionDifficulty.sedang,
    this.explanation = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final int estimatedMinutes;
  final List<LessonSection> sections;
  final String categoryGroup;

  /// Tingkat kesulitan materi (dipakai untuk label dan pengurutan).
  final QuestionDifficulty difficulty;

  /// Ringkasan pembahasan materi.
  final String explanation;

  /// id modul sama dengan id mapel pada berkas JSON bank soal.
  String get subjectId => id;

  String get subjectName => title;

  /// Kategori mapel, misalnya Teknologi, Numerasi, Sains, atau Literasi & Umum.
  String get category => categoryGroup;

  List<Color> get _safeGradient => gradient.length >= 2
      ? gradient
      : gradient.length == 1
          ? <Color>[gradient.first, gradient.first]
          : const <Color>[Color(0xFF0F203E), Color(0xFF1E3A8A)];

  LinearGradient get linearGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: _safeGradient,
      );

  Color get accent => _safeGradient.first;
}
