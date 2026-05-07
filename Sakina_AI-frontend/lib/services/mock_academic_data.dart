import '../models/task_item.dart';

class MockAcademicData {
  int creditHours;
  double gpa;
  double blackboardPerformance;
  int absences;
  int stressResilience;
  String employmentStatus;
  double workHoursOutsideSchool;

  MockAcademicData({
    this.creditHours = 18,
    this.gpa = 3.2,
    this.blackboardPerformance = 0.85,
    this.absences = 3,
    this.stressResilience = 3,
    this.employmentStatus = 'None',
    this.workHoursOutsideSchool = 0,
  });

  List<TaskItem> generateMockTasks() {
    final now = DateTime.now();
    return [
      TaskItem(
        id: 'mock-1',
        title: 'Complete Chapter 7 Problem Set — Quantum Mechanics',
        deadline: DateTime(now.year, now.month, now.day + 2, 23, 59).toIso8601String(),
        completed: false,
      ),
      TaskItem(
        id: 'mock-2',
        title: 'CS499 Capstone: Submit Literature Review Draft',
        deadline: DateTime(now.year, now.month, now.day + 5, 17, 0).toIso8601String(),
        completed: false,
      ),
      TaskItem(
        id: 'mock-3',
        title: 'Physics Lab Report — Experiment 4',
        deadline: DateTime(now.year, now.month, now.day + 1, 14, 0).toIso8601String(),
        completed: false,
      ),
      TaskItem(
        id: 'mock-4',
        title: 'Study for Midterm — Data Structures',
        deadline: DateTime(now.year, now.month, now.day + 7, 9, 0).toIso8601String(),
        completed: false,
      ),
      TaskItem(
        id: 'mock-5',
        title: 'Quiz 3 — Linear Algebra Review',
        deadline: DateTime(now.year, now.month, now.day + 3, 18, 0).toIso8601String(),
        completed: true,
      ),
    ];
  }
}
