import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/chapter.dart';

/// Static offline seed data. No network calls — this is just the initial
/// subject/chapter structure the app ships with. Checkbox state and hours
/// are stored separately per-chapter in LocalStorageService.
class SubjectsData {
  static const List<Subject> subjects = [
    Subject(id: 'physics', name: 'Physics', icon: Icons.bolt, color: Color(0xFF3E64FF)),
    Subject(id: 'chemistry', name: 'Chemistry', icon: Icons.science, color: Color(0xFF00B894)),
    Subject(id: 'biology', name: 'Biology', icon: Icons.eco, color: Color(0xFF20BF6B)),
    Subject(id: 'higher_math', name: 'Higher Math', icon: Icons.functions, color: Color(0xFFFF7F50)),
    Subject(id: 'ict', name: 'ICT', icon: Icons.computer, color: Color(0xFF8854D0)),
    Subject(id: 'english', name: 'English', icon: Icons.menu_book, color: Color(0xFFEB3B5A)),
    Subject(id: 'bangla', name: 'Bangla', icon: Icons.translate, color: Color(0xFFF7B731)),
  ];

  static final Map<String, List<Chapter>> chaptersBySubject = {
    'physics': _build('physics', [
      'Vector',
      'Dynamics',
      'Work, Power and Energy',
      'Gravitation',
      'Properties of Matter',
      'Thermodynamics',
      'Waves',
      'Optics',
      'Electricity and Magnetism',
      'Modern Physics',
    ]),
    'chemistry': _build('chemistry', [
      'Qualitative Chemistry',
      'States of Matter',
      'Periodic Properties',
      'Chemical Bonding',
      'Chemical Equilibrium',
      'Organic Chemistry',
      'Environmental Chemistry',
      'Electrochemistry',
      'Polymers',
      'Quantitative Chemistry',
    ]),
    'biology': _build('biology', [
      'Cell and Tissue',
      'Bioenergetics',
      'Plant Physiology',
      'Reproduction in Plants',
      'Genetics and Evolution',
      'Animal Kingdom Diversity',
      'Human Physiology',
      'Human Reproduction',
      'Immunology',
      'Ecology and Environment',
    ]),
    'higher_math': _build('higher_math', [
      'Matrices and Determinants',
      'Vectors',
      'Straight Line',
      'Circle',
      'Trigonometric Functions',
      'Differential Calculus',
      'Integral Calculus',
      'Statistics and Probability',
      'Complex Numbers',
      'Binomial Theorem',
    ]),
    'ict': _build('ict', [
      'Introduction to ICT',
      'Communication Systems',
      'Number Systems and Digital Devices',
      'Software Development',
      'Web Design and HTML',
      'Programming Basics',
      'Database Management',
    ]),
    'english': _build('english', [
      'Seen Comprehension',
      'Grammar: Tense and Voice',
      'Grammar: Modifiers and Connectors',
      'Paragraph Writing',
      'Completing Story',
      'Formal Letter and Application',
      'Report and CV Writing',
    ]),
    'bangla': _build('bangla', [
      'গদ্য (Prose)',
      'কবিতা (Poetry)',
      'উপন্যাস (Novel)',
      'নাটক (Drama)',
      'ব্যাকরণ (Grammar)',
      'ভাব-সম্প্রসারণ',
      'প্রবন্ধ রচনা',
    ]),
  };

  static List<Chapter> _build(String subjectId, List<String> names) {
    return List.generate(
      names.length,
      (i) => Chapter(id: '${subjectId}_$i', subjectId: subjectId, name: names[i]),
    );
  }
}
