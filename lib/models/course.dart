class Course {
  final int? id;
  final String gregorianDate; // Format: yyyy-MM-dd
  final String hijriDate;
  final String dayName;
  final String schoolName;
  final String courseTitle;
  String status; // 'completed', 'in_progress', 'not_completed'

  Course({
    this.id,
    required this.gregorianDate,
    required this.hijriDate,
    required this.dayName,
    required this.schoolName,
    required this.courseTitle,
    this.status = 'in_progress',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gregorianDate': gregorianDate,
      'hijriDate': hijriDate,
      'dayName': dayName,
      'schoolName': schoolName,
      'courseTitle': courseTitle,
      'status': status,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'],
      gregorianDate: map['gregorianDate'],
      hijriDate: map['hijriDate'],
      dayName: map['dayName'],
      schoolName: map['schoolName'],
      courseTitle: map['courseTitle'],
      status: map['status'],
    );
  }
}
