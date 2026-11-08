class AppConfig {
  static const String studentId = String.fromEnvironment(
    'STUDENT_ID',
    defaultValue: '',
  );
}