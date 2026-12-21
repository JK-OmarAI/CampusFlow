import '../models/book_item.dart';
import '../models/course.dart';
import '../models/focus_session.dart';
import '../models/schedule_entry.dart';
import '../models/task_item.dart';
import '../models/user_account.dart';
import 'auth_crypto.dart';

/// Generates realistic fictional university sample records for quick demos.
/// Every academic record is marked `isSample: true` so it can be clearly
/// distinguished from user-created records and managed independently.
class DemoSeedService {
  static const String demoEmail = 'alex.morgan@campusflow.demo';
  static const String demoPassword = 'Demo1234!';
  static const String demoUserId = 'demo_user_alex';

  static UserAccount createDemoUser() {
    const salt = 'campusflow_demo_salt_v1';
    return UserAccount(
      id: demoUserId,
      name: 'Alex Morgan',
      email: demoEmail,
      passwordHash: AuthCrypto.hashPassword(demoPassword, salt),
      salt: salt,
      createdAt: DateTime(2026, 9, 1),
    );
  }

  static List<Course> sampleCourses() => const [
    Course(
      id: 'sample_course_se',
      name: 'Software Engineering',
      code: 'CS 301',
      instructor: 'Dr. Elena Vance',
      creditHours: 3.0,
      colorValue: 0xFF6366F1,
      location: 'Engineering Hall 204',
      gradeLetter: 'A',
      attendedClasses: 14,
      totalClasses: 15,
      isSample: true,
    ),
    Course(
      id: 'sample_course_ds',
      name: 'Data Structures & Algorithms',
      code: 'CS 240',
      instructor: 'Prof. Marcus Reid',
      creditHours: 4.0,
      colorValue: 0xFF8B5CF6,
      location: 'Science Center 110',
      gradeLetter: 'A-',
      attendedClasses: 13,
      totalClasses: 15,
      isSample: true,
    ),
    Course(
      id: 'sample_course_db',
      name: 'Database Systems',
      code: 'CS 320',
      instructor: 'Dr. Priya Nair',
      creditHours: 3.0,
      colorValue: 0xFF10B981,
      location: 'Innovation Lab 3B',
      gradeLetter: 'B+',
      attendedClasses: 12,
      totalClasses: 14,
      isSample: true,
    ),
    Course(
      id: 'sample_course_ux',
      name: 'Human-Computer Interaction',
      code: 'DES 215',
      instructor: 'Prof. Lucas Meyer',
      creditHours: 3.0,
      colorValue: 0xFF0EA5E9,
      location: 'Design Studio 102',
      gradeLetter: 'A',
      attendedClasses: 11,
      totalClasses: 12,
      isSample: true,
    ),
  ];

  static List<ScheduleEntry> sampleSchedule(DateTime now) {
    final today = now.weekday; // 1..7
    final nextDay = (today % 7) + 1;
    final thirdDay = ((today + 1) % 7) + 1;

    return [
      ScheduleEntry(
        id: 'sample_sched_1',
        courseId: 'sample_course_se',
        dayOfWeek: today,
        startMinutes: 9 * 60, // 9:00 AM
        endMinutes: 10 * 60 + 30, // 10:30 AM
        location: 'Engineering Hall 204',
        note: 'Sprint architecture review',
        isSample: true,
      ),
      ScheduleEntry(
        id: 'sample_sched_2',
        courseId: 'sample_course_db',
        dayOfWeek: today,
        startMinutes: 13 * 60, // 1:00 PM
        endMinutes: 14 * 60 + 30, // 2:30 PM
        location: 'Innovation Lab 3B',
        note: 'SQL indexing lab',
        isSample: true,
      ),
      ScheduleEntry(
        id: 'sample_sched_3',
        courseId: 'sample_course_ds',
        dayOfWeek: nextDay,
        startMinutes: 10 * 60, // 10:00 AM
        endMinutes: 11 * 60 + 30, // 11:30 AM
        location: 'Science Center 110',
        note: 'Graph traversal lecture',
        isSample: true,
      ),
      ScheduleEntry(
        id: 'sample_sched_4',
        courseId: 'sample_course_ux',
        dayOfWeek: nextDay,
        startMinutes: 14 * 60, // 2:00 PM
        endMinutes: 15 * 60 + 30, // 3:30 PM
        location: 'Design Studio 102',
        note: 'Usability heuristic critique',
        isSample: true,
      ),
      ScheduleEntry(
        id: 'sample_sched_5',
        courseId: 'sample_course_se',
        dayOfWeek: thirdDay,
        startMinutes: 11 * 60, // 11:00 AM
        endMinutes: 12 * 60 + 30, // 12:30 PM
        location: 'Engineering Hall 204',
        note: 'Testing & CI workshop',
        isSample: true,
      ),
    ];
  }

  static List<TaskItem> sampleTasks(DateTime now) {
    final today = DateTime(now.year, now.month, now.day, 23, 59);
    return [
      TaskItem(
        id: 'sample_task_1',
        title: 'Submit Software Architecture Report',
        description: 'Finalize component diagram and Riverpod state flow.',
        courseId: 'sample_course_se',
        dueDate: today.add(const Duration(days: 1)),
        priority: TaskPriority.high,
        isCompleted: false,
        isSample: true,
      ),
      TaskItem(
        id: 'sample_task_2',
        title: 'Implement Dijkstra Shortest Path Lab',
        description: 'Include priority queue benchmark and edge-case tests.',
        courseId: 'sample_course_ds',
        dueDate: today.add(const Duration(days: 3)),
        priority: TaskPriority.high,
        isCompleted: false,
        isSample: true,
      ),
      TaskItem(
        id: 'sample_task_3',
        title: 'Normalize ER Schema to 3NF',
        description: 'Convert library checkout tables and document keys.',
        courseId: 'sample_course_db',
        dueDate: today.subtract(const Duration(days: 1)),
        priority: TaskPriority.medium,
        isCompleted: false,
        isSample: true,
      ),
      TaskItem(
        id: 'sample_task_4',
        title: 'Complete Accessibility Contrast Audit',
        description: 'Verify WCAG AA contrast ratios for dark and light modes.',
        courseId: 'sample_course_ux',
        dueDate: today.subtract(const Duration(days: 2)),
        priority: TaskPriority.low,
        isCompleted: true,
        completedAt: now.subtract(const Duration(days: 1)),
        isSample: true,
      ),
      TaskItem(
        id: 'sample_task_5',
        title: 'Review Unit Testing Slides',
        description: 'Prepare notes for Friday lab quiz.',
        courseId: 'sample_course_se',
        dueDate: today,
        priority: TaskPriority.medium,
        isCompleted: true,
        completedAt: now.subtract(const Duration(hours: 4)),
        isSample: true,
      ),
    ];
  }

  static List<FocusSession> sampleFocusSessions(DateTime now) => [
    FocusSession(
      id: 'sample_focus_1',
      courseId: 'sample_course_se',
      durationMinutes: 25,
      completedAt: now.subtract(const Duration(hours: 3)),
      mode: FocusMode.study,
      isSample: true,
    ),
    FocusSession(
      id: 'sample_focus_2',
      courseId: 'sample_course_ds',
      durationMinutes: 25,
      completedAt: now.subtract(const Duration(days: 1, hours: 2)),
      mode: FocusMode.study,
      isSample: true,
    ),
    FocusSession(
      id: 'sample_focus_3',
      courseId: 'sample_course_db',
      durationMinutes: 45,
      completedAt: now.subtract(const Duration(days: 2, hours: 5)),
      mode: FocusMode.study,
      isSample: true,
    ),
  ];

  static List<BookItem> sampleFavoriteBooks() => const [
    BookItem(
      id: 'sample_book_clean_arch',
      title: 'Clean Architecture',
      author: 'Robert C. Martin',
      firstPublishYear: 2017,
      isSample: true,
    ),
  ];

  static List<BookItem> offlineFallbackCatalog() => const [
    BookItem(
      id: 'fallback_book_1',
      title: 'Introduction to Algorithms',
      author: 'Thomas H. Cormen',
      firstPublishYear: 2009,
      isSample: true,
    ),
    BookItem(
      id: 'fallback_book_2',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      firstPublishYear: 2008,
      isSample: true,
    ),
    BookItem(
      id: 'fallback_book_3',
      title: 'Designing Data-Intensive Applications',
      author: 'Martin Kleppmann',
      firstPublishYear: 2017,
      isSample: true,
    ),
    BookItem(
      id: 'fallback_book_4',
      title: 'The Pragmatic Programmer',
      author: 'Andrew Hunt & David Thomas',
      firstPublishYear: 1999,
      isSample: true,
    ),
    BookItem(
      id: 'fallback_book_5',
      title: 'Don\'t Make Me Think',
      author: 'Steve Krug',
      firstPublishYear: 2000,
      isSample: true,
    ),
  ];
}
