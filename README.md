# assessment

Assessment for university

## Running in VS Code

### debug mode (with no student Id passed to the API):
flutter run

### release mode (with no student Id passed to the API):
flutter run --release

### debug mode (with student Id that will be passed to the API):
flutter run --dart-define=STUDENT_ID=12345

### release mode (with student Id that will be passed to the API):
flutter run --release --dart-define=STUDENT_ID=12345