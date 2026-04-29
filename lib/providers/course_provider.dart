import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/course.dart';
import '../services/database_helper.dart';

class CourseProvider with ChangeNotifier {
  List<Course> _courses = [];
  bool _isLoading = false;

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;

  Future<void> fetchCourses() async {
    _isLoading = true;
    notifyListeners();

    _courses = await DatabaseHelper.instance.getAllCourses();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addCourse(Course course) async {
    final exists = await DatabaseHelper.instance.checkDateExists(course.gregorianDate);
    if (exists) {
      return false; // Already booked
    }

    final id = await DatabaseHelper.instance.insertCourse(course);
    if (id != -1) {
      await fetchCourses();
      return true;
    }
    return false;
  }

  Future<void> updateCourseStatus(int id, String status) async {
    await DatabaseHelper.instance.updateCourseStatus(id, status);
    final index = _courses.indexWhere((c) => c.id == id);
    if (index != -1) {
      _courses[index].status = status;
      notifyListeners();
    }
  }

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
}
