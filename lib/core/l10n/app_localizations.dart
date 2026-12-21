import 'package:flutter/widgets.dart';

/// Complete English & Arabic localization for CampusFlow.
/// Works alongside Flutter's GlobalMaterialLocalizations & GlobalWidgetsLocalizations
/// so switching to `Locale('ar')` automatically enables proper RTL layout.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';

  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    return result ?? const AppLocalizations(Locale('en'));
  }

  String _t(String en, String ar) => isArabic ? ar : en;

  // Brand & common
  String get appName => 'CampusFlow';
  String get appTagline => _t(
    'Your university schedule, tasks, GPA & focus companion.',
    'رفيقك الجامعي للجدول والمهام والمعدل التراكمي والتركيز.',
  );
  String get cancel => _t('Cancel', 'إلغاء');
  String get save => _t('Save', 'حفظ');
  String get update => _t('Update', 'تحديث');
  String get edit => _t('Edit', 'تعديل');
  String get delete => _t('Delete', 'حذف');
  String get reset => _t('Reset', 'إعادة ضبط');
  String get retry => _t('Retry', 'إعادة المحاولة');
  String get go => _t('Go', 'بحث');
  String get sampleTag => _t('Sample', 'تجريبي');
  String get general => _t('General', 'عام');
  String get tba => _t('TBA', 'غير محدد');
  String get noRoom => _t('No room', 'بدون قاعة');
  String get notGradedYet => _t('Not graded yet', 'غير مقيم بعد');
  String get ungraded => _t('Ungraded', 'بدون درجة');
  String get unset => _t('Unset', 'غير محدد');
  String get storageErrorTitle => _t(
    'Could not save changes locally. Please try again.',
    'تعذر حفظ التغييرات محلياً. يرجى المحاولة مرة أخرى.',
  );

  // Navigation tabs
  String get navHome => _t('Home', 'الرئيسية');
  String get navCourses => _t('Courses', 'المواد');
  String get navSchedule => _t('Schedule', 'الجدول');
  String get navTasks => _t('Tasks', 'المهام');
  String get navTools => _t('Tools', 'الأدوات');

  // Auth
  String get signIn => _t('Sign In', 'تسجيل الدخول');
  String get signOut => _t('Sign Out', 'تسجيل الخروج');
  String get createLocalAccount =>
      _t('Create Local Account', 'إنشاء حساب محلي');
  String get createAccount => _t('Create Account', 'إنشاء الحساب');
  String get localDemoAuthBanner => _t(
    'Local Demo Authentication — accounts are stored locally on this device using salted SHA-256 hashes.',
    'مصادقة تجريبية محلية — تُحفظ الحسابات محلياً على هذا الجهاز باستخدام تجزئة SHA-256 مملّحة.',
  );
  String get localDemoRegisterSubtitle => _t(
    'Local demo registration — no cloud server required.',
    'تسجيل تجريبي محلي — لا يتطلب خادماً سحابياً.',
  );
  String get passwordHashNotice => _t(
    'Your password is salted and hashed with SHA-256 before saving locally.',
    'يتم تمليح كلمة المرور وتجزئتها بـ SHA-256 قبل حفظها محلياً.',
  );
  String get universityEmail => _t('University Email', 'البريد الجامعي');
  String get emailAddress => _t('Email Address', 'البريد الإلكتروني');
  String get fullName => _t('Full Name', 'الاسم الكامل');
  String get password => _t('Password', 'كلمة المرور');
  String get passwordMin6 =>
      _t('Password (min 6 characters)', 'كلمة المرور (6 أحرف على الأقل)');
  String get confirmPassword => _t('Confirm Password', 'تأكيد كلمة المرور');
  String get showPassword => _t('Show password', 'إظهار كلمة المرور');
  String get hidePassword => _t('Hide password', 'إخفاء كلمة المرور');
  String get continueWithDemo =>
      _t('Continue with Demo Student', 'المتابعة بحساب الطالب التجريبي');
  String get newToCampusFlow => _t('New to CampusFlow?', 'جديد في CampusFlow؟');
  String get alreadyHaveAccount =>
      _t('Already have an account?', 'لديك حساب بالفعل؟');
  String get demoAccountLabel => _t('Demo', 'تجريبي');
  String get localDemoAccount => _t('Local Demo Account', 'حساب تجريبي محلي');
  String get errEmailExists => _t(
    'An account with this email already exists on this device.',
    'يوجد حساب بهذا البريد الإلكتروني بالفعل على هذا الجهاز.',
  );
  String get errInvalidCredentials => _t(
    'Invalid email or password.',
    'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
  );
  String get errNotSignedIn => _t('Not signed in.', 'غير مسجل الدخول.');
  String get errEmailInUse => _t(
    'Another local account already uses this email.',
    'يستخدم حساب محلي آخر هذا البريد الإلكتروني بالفعل.',
  );
  String get errDemoEmailLocked => _t(
    'The demo account email is locked to keep quick demo sign-in working.',
    'البريد الإلكتروني للحساب التجريبي مقفل للحفاظ على تسجيل الدخول السريع.',
  );
  String get demoEmailLockedHelper => _t(
    'Locked for Demo Student quick sign-in.',
    'مقفل للحفاظ على تسجيل الدخول السريع للحساب التجريبي.',
  );

  // Validation
  String fieldRequired(String field) =>
      _t('$field is required.', 'حقل $field مطلوب.');
  String get errEmailRequired =>
      _t('Email is required.', 'البريد الإلكتروني مطلوب.');
  String get errEmailInvalid =>
      _t('Enter a valid email address.', 'أدخل بريداً إلكترونياً صحيحاً.');
  String get errPasswordRequired =>
      _t('Password is required.', 'كلمة المرور مطلوبة.');
  String get errPasswordShort => _t(
    'Password must be at least 6 characters.',
    'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.',
  );
  String get errPasswordsMismatch =>
      _t('Passwords do not match.', 'كلمتا المرور غير متطابقتين.');
  String get errValidNumber =>
      _t('Enter a valid number.', 'أدخل رقماً صحيحاً.');
  String get errWholeNumber =>
      _t('Enter a whole number.', 'أدخل عدداً صحيحاً.');
  String errNumberRange(String field, num min, num max) => _t(
    '$field must be between $min and $max.',
    'يجب أن تكون قيمة $field بين $min و $max.',
  );

  // Dashboard
  String get studentFallbackName => _t('Student', 'طالب');
  String get weeklyTaskProgress =>
      _t('Weekly Task Progress', 'تقدم المهام الأسبوعي');
  String get currentGpa => _t('Current GPA', 'المعدل التراكمي');
  String get referenceScale4 => _t('4.0 reference scale', 'مقياس مرجعي 4.0');
  String get studyTime => _t('Study Time', 'وقت الدراسة');
  String get overdue => _t('Overdue', 'متأخرة');
  String get quickAccess => _t('Quick Access', 'وصول سريع');
  String get gpaCalcShort => _t('GPA Calc', 'المعدل');
  String get focusTimer => _t('Focus Timer', 'مؤقت التركيز');
  String get library => _t('Library', 'المكتبة');
  String get analytics => _t('Analytics', 'التحليلات');
  String get settings => _t('Settings', 'الإعدادات');
  String get todaysSchedule => _t("Today's Schedule", 'جدول اليوم');
  String get fullWeek => _t('Full Week', 'الأسبوع كامل');
  String get upcomingDeadlines => _t('Upcoming Deadlines', 'المواعيد القادمة');
  String get allTasks => _t('All Tasks', 'كل المهام');
  String get allCaughtUp => _t(
    'All caught up! No pending assignments.',
    'رائع! لا توجد واجبات معلقة حالياً.',
  );
  String creditsCount(String credits) =>
      _t('$credits credits', '$credits ساعة');
  String minutesShort(int m) => _t('${m}m', '$m د');
  String minutesThisWeek(int m) => _t('${m}m this week', '$m د هذا الأسبوع');
  String doneRatio(int done, int total) =>
      _t('$done/$total done', '$done/$total مكتملة');
  String noClassesScheduled(String dayName) => _t(
    'No classes scheduled for $dayName.',
    'لا توجد محاضرات مجدولة ليوم $dayName.',
  );
  String motivationBanner({
    required int completedCount,
    required int weeklyMinutes,
    required int overdueCount,
  }) {
    if (overdueCount > 0) {
      return _t(
        'You have $overdueCount overdue task(s) — tackle the top one next.',
        'لديك $overdueCount مهام متأخرة — ابدأ بالأهم الآن.',
      );
    }
    if (weeklyMinutes >= 60) {
      return _t(
        'Strong momentum! $weeklyMinutes min focused and $completedCount task(s) completed.',
        'زخم رائع! $weeklyMinutes دقيقة تركيز وإنجاز $completedCount مهمة.',
      );
    }
    if (completedCount > 0) {
      return _t(
        'Nice progress — $completedCount task(s) completed. Keep your streak going!',
        'تقدم جميل — تم إنجاز $completedCount مهمة. واصل الاستمرار!',
      );
    }
    return _t(
      'Start a 25-minute focus session or check off your first task today.',
      'ابدأ جلسة تركيز لمدة 25 دقيقة أو أنجز أول مهمة لك اليوم.',
    );
  }

  // Courses
  String get coursesTitle => _t('Courses', 'المواد الدراسية');
  String get addCourse => _t('Add Course', 'إضافة مادة');
  String get editCourse => _t('Edit Course', 'تعديل المادة');
  String get saveCourse => _t('Save Course', 'حفظ المادة');
  String get updateCourse => _t('Update Course', 'تحديث المادة');
  String get noCoursesTitle => _t('No courses yet', 'لا توجد مواد بعد');
  String get noCoursesMessage => _t(
    'Add your current semester courses to track grades, attendance, and schedules.',
    'أضف مواد الفصل الحالي لمتابعة الدرجات والحضور والجدول.',
  );
  String get addFirstCourse => _t('Add First Course', 'إضافة أول مادة');
  String get deleteCourseTitle => _t('Delete Course?', 'حذف المادة؟');
  String deleteCourseMessage(String name) => _t(
    'Deleting "$name" will also remove its linked schedule entries and unlink associated tasks (tasks will be kept as General).',
    'سيؤدي حذف "$name" إلى إزالة حصصها من الجدول وفصل مهامها المرتبطة (ستبقى المهام كمهام عامة).',
  );
  String get courseName => _t('Course Name', 'اسم المادة');
  String get courseNameRequired => _t('Course Name *', 'اسم المادة *');
  String get courseCodeHint =>
      _t('Course Code (e.g. CS 301)', 'رمز المادة (مثال: CS 301)');
  String get creditHours => _t('Credit Hours', 'الساعات المعتمدة');
  String get creditHoursRequired => _t('Credit Hours *', 'الساعات المعتمدة *');
  String get instructor => _t('Instructor', 'المدرس');
  String get instructorRequired => _t('Instructor *', 'المدرس *');
  String get locationRoom => _t('Location / Room', 'القاعة / الموقع');
  String get currentGradeOptional =>
      _t('Current Grade (Optional)', 'الدرجة الحالية (اختياري)');
  String get accentColor => _t('Accent Color', 'لون المادة');
  String get courseDetails => _t('Course Details', 'تفاصيل المادة');
  String get courseNotFound => _t('Course not found.', 'المادة غير موجودة.');
  String get gradeAndAttendance => _t('Grade & Attendance', 'الدرجة والحضور');
  String get courseGradeScale =>
      _t('Course Grade (4.0 Scale)', 'درجة المادة (مقياس 4.0)');
  String attendanceClasses(int attended, int total) => _t(
    'Attendance: $attended/$total classes',
    'الحضور: $attended/$total محاضرة',
  );
  String get markPresent => _t('Mark Present', 'تسجيل حضور');
  String get markAbsent => _t('Mark Absent', 'تسجيل غياب');
  String get resetAttendanceTitle =>
      _t('Reset Attendance?', 'إعادة ضبط الحضور؟');
  String resetAttendanceMessage(String name) => _t(
    'Reset attendance counters for $name to 0/0?',
    'إعادة ضبط سجل الحضور لمادة $name إلى 0/0؟',
  );
  String get classSchedule => _t('Class Schedule', 'جدول المحاضرات');
  String get noScheduleLinked => _t(
    'No weekly schedule sessions linked yet.',
    'لا توجد حصص مرتبطة بهذه المادة بعد.',
  );
  String get assignmentsAndTasks =>
      _t('Assignments & Tasks', 'الواجبات والمهام');
  String get noTasksLinked => _t(
    'No assignments linked to this course.',
    'لا توجد واجبات مرتبطة بهذه المادة.',
  );
  String gradeShort(String g) => _t('Grade: $g', 'الدرجة: $g');
  String crShort(String cr) => _t('$cr cr', '$cr س');
  String attendanceShort(int pct, int a, int t) =>
      _t('$pct% ($a/$t)', '$pct% ($a/$t)');
  String get attendanceNone => _t('Attendance: --', 'الحضور: --');

  // Schedule
  String get weeklySchedule => _t('Weekly Schedule', 'الجدول الأسبوعي');
  String get daily => _t('Daily', 'يومي');
  String get weekly => _t('Weekly', 'أسبوعي');
  String get addSession => _t('Add Session', 'إضافة حصة');
  String get addScheduleSession =>
      _t('Add Schedule Session', 'إضافة حصة للجدول');
  String get editSession => _t('Edit Session', 'تعديل الحصة');
  String get saveSession => _t('Save Session', 'حفظ الحصة');
  String get updateSession => _t('Update Session', 'تحديث الحصة');
  String get needCourseForSchedule => _t(
    'Add at least one course before scheduling a session.',
    'أضف مادة واحدة على الأقل قبل جدولة حصة.',
  );
  String conflictBanner(int count) => _t(
    'Schedule conflict detected: $count overlapping sessions highlighted below.',
    'تم اكتشاف تعارض في الجدول: $count حصص متداخلة مميزة أدناه.',
  );
  String get conflictBadge => _t('Conflict', 'تعارض');
  String noClassesOnDay(String dayName) =>
      _t('No classes on $dayName', 'لا توجد محاضرات يوم $dayName');
  String get tapAddSession => _t(
    'Tap "Add Session" to schedule a lecture, lab, or tutorial.',
    'اضغط "إضافة حصة" لجدولة محاضرة أو مختبر.',
  );
  String get emptyScheduleTitle =>
      _t('Weekly schedule is empty', 'الجدول الأسبوعي فارغ');
  String get emptyScheduleMsg => _t(
    'Add your class times to view your full chronological week.',
    'أضف أوقات محاضراتك لعرض أسبوعك مرتباً زمنياً.',
  );
  String get deleteSessionTitle => _t('Delete Schedule Session?', 'حذف الحصة؟');
  String get courseLabel => _t('Course', 'المادة');
  String get dayOfWeek => _t('Day of Week', 'اليوم');
  String startLabel(String time) => _t('Start: $time', 'البداية: $time');
  String endLabel(String time) => _t('End: $time', 'النهاية: $time');
  String overlapWarning(int count, String dayName) => _t(
    'Overlaps with $count existing session(s) on $dayName. You can still save if intentional.',
    'تتداخل مع $count حصة حالية يوم $dayName. يمكنك الحفظ إذا كان ذلك مقصوداً.',
  );
  String get noteOptional => _t(
    'Note (Optional, e.g. Lab / Lecture)',
    'ملاحظة (اختياري، مثل: مختبر / محاضرة)',
  );
  String get errEndAfterStart => _t(
    'End time must be after start time.',
    'يجب أن يكون وقت النهاية بعد وقت البداية.',
  );

  // Tasks
  String get newTask => _t('New Task', 'مهمة جديدة');
  String get newAssignmentTask =>
      _t('New Assignment / Task', 'واجب / مهمة جديدة');
  String get editTask => _t('Edit Task', 'تعديل المهمة');
  String get saveTask => _t('Save Task', 'حفظ المهمة');
  String get updateTask => _t('Update Task', 'تحديث المهمة');
  String get taskTitle => _t('Task title', 'عنوان المهمة');
  String get taskTitleRequired => _t('Task Title *', 'عنوان المهمة *');
  String get notesOptional =>
      _t('Notes / Details (Optional)', 'ملاحظات / تفاصيل (اختياري)');
  String get generalNoCourse => _t('General (No course)', 'عام (بدون مادة)');
  String get priority => _t('Priority', 'الأولوية');
  String priorityLabel(String key) {
    switch (key) {
      case 'high':
        return _t('High', 'عالية');
      case 'low':
        return _t('Low', 'منخفضة');
      default:
        return _t('Medium', 'متوسطة');
    }
  }

  String priorityBadge(String key) =>
      _t('${priorityLabel(key)} priority', 'أولوية ${priorityLabel(key)}');
  String dueDateButton(String date) =>
      _t('Due Date: $date', 'تاريخ التسليم: $date');
  String dueShort(String date) => _t('Due $date', 'التسليم $date');
  String overdueShort(String date) => _t('Overdue • $date', 'متأخرة • $date');
  String get completed => _t('Completed', 'مكتملة');
  String get filterAll => _t('All', 'الكل');
  String get filterPending => _t('Pending', 'قيد التنفيذ');
  String get filterOverdue => _t('Overdue', 'متأخرة');
  String get filterCompleted => _t('Completed', 'مكتملة');
  String get sortTasks => _t('Sort tasks', 'ترتيب المهام');
  String get sortByDueDate => _t('Sort by Due Date', 'ترتيب حسب الموعد');
  String get sortByPriority => _t('Sort by Priority', 'ترتيب حسب الأولوية');
  String get sortByTitle => _t('Sort by Title', 'ترتيب حسب العنوان');
  String get searchTasksHint => _t(
    'Search assignments, notes, or courses...',
    'ابحث في الواجبات أو الملاحظات أو المواد...',
  );
  String get noTasksYet => _t('No assignments yet', 'لا توجد واجبات بعد');
  String get noMatchingTasks => _t('No matching tasks', 'لا توجد مهام مطابقة');
  String get noTasksMessage => _t(
    'Create tasks with deadlines and priorities to stay ahead of exams and labs.',
    'أنشئ مهامك بمواعيد وأولويات لتبقى متقدماً في الاختبارات والمختبرات.',
  );
  String get noMatchingTasksMsg => _t(
    'Try clearing your search or switching the active filter.',
    'جرّب مسح البحث أو تغيير عامل التصفية النشط.',
  );
  String get addFirstTask => _t('Add First Task', 'إضافة أول مهمة');
  String get deleteTaskTitle => _t('Delete Task?', 'حذف المهمة؟');
  String deleteTaskMessage(String title) => _t(
    'Are you sure you want to delete "$title"?',
    'هل أنت متأكد من حذف "$title"؟',
  );
  String get taskCompletedToast =>
      _t('Task marked completed!', 'تم إنجاز المهمة!');

  // Tools Hub
  String get studentTools => _t('Student Tools', 'أدوات الطالب');
  String get gpaCalculator => _t('GPA Calculator', 'حاسبة المعدل');
  String gpaHubSubtitle(String gpa) => _t(
    'Current weighted GPA: $gpa • Simulate target grades',
    'المعدل المرجح الحالي: $gpa • جرّب الدرجات المستهدفة',
  );
  String focusHubSubtitle(int mins) => _t(
    'Pomodoro study sessions • $mins min logged',
    'جلسات بومودورو للدراسة • $mins دقيقة مسجلة',
  );
  String get studyLibrary => _t('Study Library', 'المكتبة الدراسية');
  String libraryHubSubtitle(int count) => _t(
    'Search Open Library books • $count favorite(s) saved locally',
    'ابحث في Open Library • $count كتاب مفضل محفوظ محلياً',
  );
  String get academicAnalytics =>
      _t('Academic Analytics', 'التحليلات الأكاديمية');
  String get analyticsHubSubtitle => _t(
    'Completion rate, attendance averages, and study performance',
    'نسبة الإنجاز ومتوسط الحضور وأداء الدراسة',
  );
  String get profileAndSettings =>
      _t('Profile & Settings', 'الملف الشخصي والإعدادات');
  String get profileHubSubtitle => _t(
    'Account profile, language, theme mode, demo data, and sign out',
    'الملف الشخصي، اللغة، المظهر، البيانات التجريبية، وتسجيل الخروج',
  );

  // GPA Calculator
  String get syncCourses => _t('Sync Courses', 'مزامنة المواد');
  String get creditWeightedGpa =>
      _t('Credit-Weighted GPA', 'المعدل التراكمي المرجح');
  String get totalCredits => _t('Total Credits', 'إجمالي الساعات');
  String get gradedCredits => _t('Graded Credits', 'الساعات المقيمة');
  String get creditsLabel => _t('Credits', 'الساعات');
  String get gradeLabel => _t('Grade', 'الدرجة');
  String get selectGrade => _t('Select grade', 'اختر الدرجة');
  String get addCourseRow => _t('Add Course Row', 'إضافة صف مادة');
  String get noGpaRowsTitle =>
      _t('No courses in calculator yet', 'لا توجد مواد في الحاسبة بعد');
  String get noGpaRowsMessage => _t(
    'Add a course row or sync your enrolled courses, then pick grades to calculate your GPA.',
    'أضف صف مادة أو زامن موادك المسجلة ثم اختر الدرجات لحساب معدلك.',
  );
  String get gpaScaleTitle => _t(
    'Supported Reference 4.0 Grading Scale',
    'مقياس الدرجات المرجعي 4.0 المعتمد',
  );
  String get gpaScaleDesc => _t(
    'Formula: Sum(Grade Points × Credit Hours) / Sum(Credit Hours). '
        'Only rows with a selected grade and valid credits are included. '
        'This uses a standard 4.0 reference scale for academic estimation; '
        'verify against your university\'s official registrar policy.',
    'المعادلة: مجموع (نقاط الدرجة × الساعات المعتمدة) ÷ مجموع الساعات المقيمة. '
        'تُحتسب فقط المواد التي تم اختيار درجة لها وساعاتها صحيحة. '
        'هذا مقياس مرجعي قياسي من 4.0 للتقدير الأكاديمي؛ يرجى التحقق من سياسة جامعتك الرسمية.',
  );

  // Focus Timer
  String get configureDurations => _t('Configure durations', 'ضبط المدد');
  String focusTabLabel(int min) => _t('Focus (${min}m)', 'تركيز ($min د)');
  String breakTabLabel(int min) => _t('Break (${min}m)', 'استراحة ($min د)');
  String get focusMode => _t('Focus', 'تركيز');
  String get breakMode => _t('Break', 'استراحة');
  String inProgress(String mode) =>
      _t('$mode in progress', 'جلسة $mode قيد التشغيل');
  String readyFor(String mode) =>
      _t('Ready for ${mode.toLowerCase()}', 'جاهز لجلسة $mode');
  String get start => _t('Start', 'بدء');
  String get pause => _t('Pause', 'إيقاف مؤقت');
  String get resume => _t('Resume', 'استئناف');
  String get focusSubjectOptional =>
      _t('Focus Subject (Optional)', 'مادة التركيز (اختياري)');
  String get generalStudy => _t('General Study', 'دراسة عامة');
  String completedSessions(int count) =>
      _t('Completed Sessions ($count)', 'الجلسات المكتملة ($count)');
  String get noFocusSessions => _t(
    'Complete a study or break session to build your focus log.',
    'أكمل جلسة دراسة أو استراحة لبناء سجل التركيز الخاص بك.',
  );
  String get sessionCompletedToast => _t(
    'Session completed and saved to focus history!',
    'اكتملت الجلسة وتم حفظها في سجل التركيز!',
  );
  String get timerDurations => _t('Timer Durations', 'مدد المؤقت');
  String get focusDurationMin =>
      _t('Focus Duration (minutes)', 'مدة التركيز (بالدقائق)');
  String get breakDurationMin =>
      _t('Break Duration (minutes)', 'مدة الاستراحة (بالدقائق)');
  String minSuffix(int mins) => _t('$mins min', '$mins دقيقة');

  // Study Library
  String get libraryServerError =>
      _t('Open Library server error', 'خطأ في خادم المكتبة');
  String get libraryServerMessage => _t(
    'Open Library could not return results. Please retry shortly.',
    'تعذّر الحصول على النتائج من المكتبة. حاول مجددًا بعد قليل.',
  );
  String get moreBooks => _t('Load more books', 'عرض المزيد من الكتب');
  String get searchBooks => _t('Search Books', 'بحث الكتب');
  String favoritesTab(int count) =>
      _t('Favorites ($count)', 'المفضلة ($count)');
  String get searchLibraryHint => _t(
    'Search Open Library by title or author...',
    'ابحث في Open Library بالعنوان أو المؤلف...',
  );
  String get offlineSampleBanner => _t(
    'Offline Sample Catalog — live Open Library search is currently not active.',
    'كتالوج تجريبي دون اتصال — البحث المباشر في Open Library غير نشط حالياً.',
  );
  String get noFavoritesTitle =>
      _t('No favorite books saved', 'لا توجد كتب مفضلة محفوظة');
  String get noFavoritesMsg => _t(
    'Search for textbooks or references and tap the heart icon to save them locally.',
    'ابحث عن مراجع أو كتب دراسية واضغط على أيقونة القلب لحفظها محلياً.',
  );
  String get searchingOpenLibrary =>
      _t('Searching Open Library...', 'جاري البحث في Open Library...');
  String get requestTimedOut => _t('Request Timed Out', 'انتهت مهلة الاتصال');
  String get connectionUnavailable =>
      _t('Connection Unavailable', 'الاتصال غير متاح');
  String get timeoutErrorMsg => _t(
    'The Open Library request timed out. Check your connection and retry.',
    'انتهت مهلة الطلب من Open Library. تحقق من اتصالك وأعد المحاولة.',
  );
  String get networkErrorMsg => _t(
    'Unable to reach Open Library right now. Check your internet connection or browse offline sample books.',
    'تعذر الوصول إلى Open Library حالياً. تحقق من الإنترنت أو تصفح الكتب التجريبية دون اتصال.',
  );
  String get browseSampleFallback =>
      _t('Browse Sample Fallback', 'تصفح الكتالوج التجريبي');
  String get exploreStudyRefs =>
      _t('Explore Study References', 'استكشف المراجع الدراسية');
  String get libraryIntro => _t(
    'Powered by the public Open Library REST API. Search by title or author, or preview offline sample books.',
    'مدعوم بواجهة Open Library العامة. ابحث بالعنوان أو المؤلف أو استعرض الكتب التجريبية دون اتصال.',
  );
  String get previewOfflineCatalog => _t(
    'Preview Offline Sample Catalog',
    'معاينة الكتالوج التجريبي دون اتصال',
  );
  String get noBooksFound => _t('No books found', 'لم يتم العثور على كتب');
  String noBooksForQuery(String q) => _t(
    'No matches for "$q". Try a broader title or author.',
    'لا توجد نتائج لـ "$q". جرّب عنواناً أو مؤلفاً أوسع.',
  );
  String publishedYear(int year) => _t('Published $year', 'سنة النشر $year');

  // Analytics
  String get taskCompletion => _t('Task Completion', 'إنجاز المهام');
  String get avgAttendance => _t('Avg Attendance', 'متوسط الحضور');
  String get weightedGpa => _t('Weighted GPA', 'المعدل المرجح');
  String get taskCompletionProgress =>
      _t('Task Completion Progress', 'تقدم إنجاز المهام');
  String get overallTasks => _t('Overall Tasks', 'إجمالي المهام');
  String get thisWeek => _t('This Week', 'هذا الأسبوع');
  String ofCount(int a, int b) => _t('$a of $b', '$a من $b');
  String overdueAttention(int count) => _t(
    '$count overdue task(s) need attention.',
    'توجد $count مهمة متأخرة تحتاج اهتمامك.',
  );
  String get coursePerfAttendance =>
      _t('Course Performance & Attendance', 'أداء المواد والحضور');
  String get addCoursesForCharts => _t(
    'Add courses to view performance charts.',
    'أضف مواد لعرض رسوم الأداء.',
  );
  String get attendanceLabel => _t('Attendance', 'الحضور');
  String get noLogs => _t('No logs', 'لا يوجد سجل');
  String loggedFocusTime(int mins) =>
      _t('Logged focus time: $mins min', 'وقت التركيز المسجل: $mins دقيقة');

  // Profile & Settings
  String get studentName => _t('Student Name', 'اسم الطالب');
  String get saveProfileChanges =>
      _t('Save Profile Changes', 'حفظ تغييرات الملف');
  String get profileUpdatedToast => _t(
    'Profile updated and saved locally.',
    'تم تحديث الملف الشخصي وحفظه محلياً.',
  );
  String get appearance => _t('Appearance', 'المظهر');
  String get themeMode => _t('Theme Mode', 'وضع المظهر');
  String get themeLight => _t('Light', 'فاتح');
  String get themeDark => _t('Dark', 'داكن');
  String get themeSystem => _t('System', 'النظام');
  String get language => _t('Language', 'اللغة');
  String get languageEnglish => 'English';
  String get languageArabic => 'العربية';
  String get demoAndLocalData =>
      _t('Demo & Local Data', 'البيانات التجريبية والمحلية');
  String get loadSampleData =>
      _t('Load Sample Demo Data', 'تحميل بيانات تجريبية');
  String get loadSampleDataSub => _t(
    'Adds clearly labeled sample courses, schedule, tasks, and focus logs.',
    'يضيف مواد وجدولاً ومهاماً وسجلات تركيز تجريبية مميزة بوضوح.',
  );
  String get sampleDataLoadedToast =>
      _t('Sample demo data loaded.', 'تم تحميل البيانات التجريبية.');
  String get removeSampleOnly =>
      _t('Remove Sample Data Only', 'حذف البيانات التجريبية فقط');
  String get removeSampleOnlySub => _t(
    'Deletes seeded sample records while keeping your own entries.',
    'يحذف السجلات التجريبية فقط مع الإبقاء على بياناتك الخاصة.',
  );
  String get removeSampleTitle =>
      _t('Remove Sample Data?', 'حذف البيانات التجريبية؟');
  String get removeSampleMsg => _t(
    'All records tagged "Sample" will be removed. Your custom records will remain untouched.',
    'ستتم إزالة جميع السجلات الموسومة بـ "تجريبي". ستبقى سجلاتك الخاصة كما هي.',
  );
  String get removeSamplesBtn => _t('Remove Samples', 'حذف التجريبي');
  String get sampleRemovedToast =>
      _t('Sample records removed.', 'تمت إزالة السجلات التجريبية.');
  String get clearAllLocalData =>
      _t('Clear All Local Data', 'مسح جميع البيانات المحلية');
  String get clearAllLocalDataSub => _t(
    'Permanently deletes all courses, schedules, tasks, focus logs, and favorites for this account.',
    'يمسح نهائياً جميع المواد والجدول والمهام وسجلات التركيز والمفضلة لهذا الحساب.',
  );
  String get clearAllTitle =>
      _t('Clear All Local Data?', 'مسح جميع البيانات المحلية؟');
  String get clearAllMsg => _t(
    'This will permanently erase all academic records for your account on this device. This action cannot be undone.',
    'سيؤدي هذا إلى مسح جميع السجلات الأكاديمية لحسابك على هذا الجهاز نهائياً ولا يمكن التراجع عنه.',
  );
  String get clearEverythingBtn => _t('Clear Everything', 'مسح الكل');
  String get allDataClearedToast => _t(
    'All local academic data cleared.',
    'تم مسح جميع البيانات الأكاديمية المحلية.',
  );
  String get applicationInfo => _t('Application Info', 'معلومات التطبيق');
  String get appInfoSubtitle => _t(
    'University Student Companion • Flutter, Riverpod, GoRouter, Dio & SharedPreferences.',
    'رفيق الطالب الجامعي • Flutter و Riverpod و GoRouter و Dio و SharedPreferences.',
  );
  String get signOutTitle => _t('Sign Out?', 'تسجيل الخروج؟');
  String get signOutMsg => _t(
    'You will return to the login screen. Your local data will remain saved on this device.',
    'ستعود إلى شاشة تسجيل الدخول. ستبقى بياناتك محفوظة محلياً على هذا الجهاز.',
  );
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ar';

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
