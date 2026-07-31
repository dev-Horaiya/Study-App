import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'subjects_screen.dart';
import 'focus_screen.dart';
import 'heatmap_screen.dart';
import 'notes_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _index = 0;

  final _screens = const [
    DashboardScreen(),
    SubjectsScreen(),
    FocusScreen(),
    HeatmapScreen(),
    NotesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF3E64FF),
        unselectedItemColor: const Color(0xFFB0B4CC),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded), label: 'Subjects'),
          BottomNavigationBarItem(icon: Icon(Icons.timer_rounded), label: 'Focus'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Heatmap'),
          BottomNavigationBarItem(icon: Icon(Icons.edit_note_rounded), label: 'Notes'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
