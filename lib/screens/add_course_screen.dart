import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../services/notification_service.dart';

class AddCourseScreen extends StatefulWidget {
  @override
  _AddCourseScreenState createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _schoolNameController = TextEditingController();
  final _courseTitleController = TextEditingController();

  DateTime? _selectedDate;
  String _gregorianDate = '';
  String _hijriDate = '';
  String _dayName = '';

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4A00E0),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _gregorianDate = DateFormat('yyyy-MM-dd').format(picked);
        _dayName = DateFormat('EEEE', 'ar').format(picked); // Arabic day name
        
        final hijri = HijriCalendar.fromDate(picked);
        _hijriDate = '${hijri.hYear}/${hijri.hMonth}/${hijri.hDay}';
      });
    }
  }

  void _saveCourse() async {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      final newCourse = Course(
        gregorianDate: _gregorianDate,
        hijriDate: _hijriDate,
        dayName: _dayName,
        schoolName: _schoolNameController.text,
        courseTitle: _courseTitleController.text,
      );

      final provider = Provider.of<CourseProvider>(context, listen: false);
      final success = await provider.addCourse(newCourse);

      if (success) {
        final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
        await NotificationService().scheduleNotification(
          id: notificationId,
          title: 'تذكير بدورة تدريبية غداً!',
          body: 'دورة "${newCourse.courseTitle}" في مدرسة "${newCourse.schoolName}".',
          scheduledDate: _selectedDate!,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الدورة بنجاح وجدولة التنبيه!'),
            backgroundColor: Color(0xFF00C9FF),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('هذا اليوم محجوز مسبقاً! لا يمكن إدخال التاريخ مرتين.'),
            backgroundColor: Color(0xFFFF416C),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار تاريخ الدورة'),
          backgroundColor: Color(0xFFFFB75E),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('إضافة دورة جديدة'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
        ),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF4F7FC), Color(0xFFE0EAFC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Date Picker Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => _pickDate(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4A00E0).withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                )
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.calendar_month, color: Colors.white),
                                SizedBox(width: 10),
                                Text(
                                  'اختر تاريخ الدورة',
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (_selectedDate != null) ...[
                          _buildDateRow('التاريخ الميلادي:', _gregorianDate, Icons.event),
                          const Divider(height: 24, color: Color(0xFFEEEEEE)),
                          _buildDateRow('التاريخ الهجري:', _hijriDate, Icons.nightlight_round),
                          const Divider(height: 24, color: Color(0xFFEEEEEE)),
                          _buildDateRow('اليوم:', _dayName, Icons.today),
                        ] else ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'لم يتم اختيار تاريخ بعد',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Text Fields
                  TextFormField(
                    controller: _schoolNameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المدرسة',
                      prefixIcon: Icon(Icons.school, color: Color(0xFF8E2DE2)),
                    ),
                    validator: (value) => value!.isEmpty ? 'الرجاء إدخال اسم المدرسة' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _courseTitleController,
                    decoration: const InputDecoration(
                      labelText: 'عنوان الدورة',
                      prefixIcon: Icon(Icons.menu_book, color: Color(0xFF8E2DE2)),
                    ),
                    validator: (value) => value!.isEmpty ? 'الرجاء إدخال عنوان الدورة' : null,
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Save Button
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00C9FF), Color(0xFF92FE9D)], // Cyan to Green
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00C9FF).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _saveCourse,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text(
                        'حفظ الدورة',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF4A00E0).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF4A00E0), size: 20),
        ),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 16, color: Color(0xFF8E2DE2), fontWeight: FontWeight.w600)),
      ],
    );
  }
}
