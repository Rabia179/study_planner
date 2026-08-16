import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const StudyPlannerApp());
}

// ============================================================
// APP
// ============================================================

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Planner',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F4FF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
        ),
        fontFamily: 'Arial',
      ),
      home: const StudyHomePage(),
    );
  }
}

// ============================================================
// SUBJECT MODEL
// ============================================================

class Subject {
  String id;
  String name;
  String teacher;

  Subject({
    required this.id,
    required this.name,
    required this.teacher,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'teacher': teacher,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      teacher: json['teacher']?.toString() ?? '',
    );
  }
}

// ============================================================
// TASK MODEL
// ============================================================

class StudyTask {
  String id;
  String title;
  String subject;
  String date;
  bool completed;

  StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.date,
    this.completed = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'date': date,
      'completed': completed,
    };
  }

  factory StudyTask.fromJson(Map<String, dynamic> json) {
    return StudyTask(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      completed: json['completed'] == true,
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class StudyHomePage extends StatefulWidget {
  const StudyHomePage({super.key});

  @override
  State<StudyHomePage> createState() => _StudyHomePageState();
}

class _StudyHomePageState extends State<StudyHomePage> {
  int currentIndex = 0;

  List<Subject> subjects = [];
  List<StudyTask> tasks = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ============================================================
  // LOAD DATA
  // ============================================================

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final subjectString = prefs.getString('study_subjects');
    final taskString = prefs.getString('study_tasks');

    List<Subject> loadedSubjects = [];
    List<StudyTask> loadedTasks = [];

    if (subjectString != null && subjectString.isNotEmpty) {
      try {
        final decoded = jsonDecode(subjectString) as List;

        loadedSubjects = decoded
            .map(
              (item) => Subject.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
            .toList();
      } catch (_) {
        loadedSubjects = [];
      }
    }

    if (taskString != null && taskString.isNotEmpty) {
      try {
        final decoded = jsonDecode(taskString) as List;

        loadedTasks = decoded
            .map(
              (item) => StudyTask.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
            .toList();
      } catch (_) {
        loadedTasks = [];
      }
    }

    if (!mounted) return;

    setState(() {
      subjects = loadedSubjects;
      tasks = loadedTasks;
      isLoading = false;
    });
  }

  // ============================================================
  // SAVE DATA
  // ============================================================

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'study_subjects',
      jsonEncode(
        subjects.map((subject) => subject.toJson()).toList(),
      ),
    );

    await prefs.setString(
      'study_tasks',
      jsonEncode(
        tasks.map((task) => task.toJson()).toList(),
      ),
    );
  }

  // ============================================================
  // DATE
  // ============================================================

  String formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String get todayDate {
    return formatDate(DateTime.now());
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF7C4DFF),
          ),
        ),
      );
    }

    final pages = [
      dashboardPage(),
      subjectsPage(),
      tasksPage(),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Subjects',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DASHBOARD
  // ============================================================

  Widget dashboardPage() {
    final completedTasks =
        tasks.where((task) => task.completed).length;

    final pendingTasks =
        tasks.where((task) => !task.completed).length;

    final progress =
    tasks.isEmpty ? 0.0 : completedTasks / tasks.length;

    final todayTasks =
    tasks.where((task) => task.date == todayDate).toList();

    return SafeArea(
      child: RefreshIndicator(
        color: const Color(0xFF7C4DFF),
        onRefresh: loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 25),
          children: [
            const Text(
              'Study Planner',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFF39216B),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Plan your study and track your progress.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 24),

            // Progress card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF7C4DFF),
                    Color(0xFF9B7BFF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Overall Progress',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$completedTasks of ${tasks.length} tasks completed',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 9,
                      backgroundColor: Colors.white30,
                      valueColor:
                      const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: statisticCard(
                    icon: Icons.menu_book,
                    value: subjects.length.toString(),
                    label: 'Subjects',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: statisticCard(
                    icon: Icons.pending_actions,
                    value: pendingTasks.toString(),
                    label: 'Pending',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: statisticCard(
                    icon: Icons.check_circle,
                    value: completedTasks.toString(),
                    label: 'Completed',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Today's Tasks",
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2540),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      currentIndex = 2;
                    });
                  },
                  child: const Text('View All'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            if (todayTasks.isEmpty)
              emptyState(
                icon: Icons.event_available,
                title: 'No tasks for today',
                subtitle:
                'Add a study task to get started.',
              )
            else
              ...todayTasks.map(taskCard),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STATISTIC CARD
  // ============================================================

  Widget statisticCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF7C4DFF),
            size: 25,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SUBJECTS PAGE
  // ============================================================

  Widget subjectsPage() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 25),
        children: [
          pageHeader(
            title: 'My Subjects',
            subtitle: 'Manage your study subjects.',
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () {
                showSubjectDialog();
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Subject',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7C4DFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          if (subjects.isEmpty)
            emptyState(
              icon: Icons.menu_book_outlined,
              title: 'No subjects yet',
              subtitle:
              'Tap "Add Subject" to create one.',
            )
          else
            ...subjects.map(subjectCard),
        ],
      ),
    );
  }

  // ============================================================
  // SUBJECT CARD
  // ============================================================

  Widget subjectCard(Subject subject) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 7,
        ),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFEAE1FF),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.menu_book,
            color: Color(0xFF7C4DFF),
          ),
        ),
        title: Text(
          subject.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subject.teacher.isEmpty
                ? 'Teacher not added'
                : subject.teacher,
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              showSubjectDialog(subject: subject);
            }

            if (value == 'delete') {
              deleteSubject(subject);
            }
          },
          itemBuilder: (context) {
            return const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline),
                    SizedBox(width: 10),
                    Text('Delete'),
                  ],
                ),
              ),
            ];
          },
        ),
      ),
    );
  }

  // ============================================================
  // TASKS PAGE
  // ============================================================

  Widget tasksPage() {
    final sortedTasks = [...tasks];

    sortedTasks.sort((a, b) {
      if (a.completed != b.completed) {
        return a.completed ? 1 : -1;
      }

      return a.date.compareTo(b.date);
    });

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 25),
        children: [
          pageHeader(
            title: 'Study Tasks',
            subtitle:
            'Organize everything you need to study.',
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () {
                showTaskDialog();
              },
              icon: const Icon(Icons.add_task),
              label: const Text(
                'Add Study Task',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7C4DFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          if (tasks.isEmpty)
            emptyState(
              icon: Icons.task_alt,
              title: 'No study tasks yet',
              subtitle:
              'Tap "Add Study Task" to create one.',
            )
          else
            ...sortedTasks.map(taskCard),
        ],
      ),
    );
  }

  // ============================================================
  // TASK CARD
  // ============================================================

  Widget taskCard(StudyTask task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        leading: Checkbox(
          value: task.completed,
          activeColor: const Color(0xFF7C4DFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          onChanged: (value) async {
            setState(() {
              task.completed = value ?? false;
            });

            await saveData();
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            decoration: task.completed
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.completed
                ? Colors.grey
                : const Color(0xFF2D2540),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Row(
            children: [
              const Icon(
                Icons.book_outlined,
                size: 15,
                color: Color(0xFF7C4DFF),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  task.subject,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Color(0xFF7C4DFF),
              ),
              const SizedBox(width: 4),
              Text(task.date),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              showTaskDialog(task: task);
            }

            if (value == 'delete') {
              deleteTask(task);
            }
          },
          itemBuilder: (context) {
            return const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline),
                    SizedBox(width: 10),
                    Text('Delete'),
                  ],
                ),
              ),
            ];
          },
        ),
      ),
    );
  }

  // ============================================================
  // PAGE HEADER
  // ============================================================

  Widget pageHeader({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.bold,
            color: Color(0xFF39216B),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 40,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 55,
            color: const Color(0xFFB9A3F5),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ADD / EDIT SUBJECT
  // ============================================================

  Future<void> showSubjectDialog({
    Subject? subject,
  }) async {
    final nameController = TextEditingController(
      text: subject?.name ?? '',
    );

    final teacherController = TextEditingController(
      text: subject?.teacher ?? '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            subject == null ? 'Add Subject' : 'Edit Subject',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  textCapitalization:
                  TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Subject Name',
                    hintText:
                    'e.g. Mobile App Development',
                    prefixIcon:
                    const Icon(Icons.menu_book),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Enter subject name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: teacherController,
                  textCapitalization:
                  TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Teacher Name',
                    hintText: 'e.g. Mr. Ahmed',
                    prefixIcon:
                    const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                final name = nameController.text.trim();
                final teacher =
                teacherController.text.trim();

                if (subject == null) {
                  final newSubject = Subject(
                    id: DateTime.now()
                        .microsecondsSinceEpoch
                        .toString(),
                    name: name,
                    teacher: teacher,
                  );

                  setState(() {
                    subjects.add(newSubject);
                  });
                } else {
                  setState(() {
                    subject.name = name;
                    subject.teacher = teacher;
                  });
                }

                await saveData();

                if (!mounted) return;

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Text(
                subject == null ? 'Add' : 'Save',
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // ADD / EDIT TASK
  // FIXED SAVE FLOW
  // ============================================================

  Future<void> showTaskDialog({
    StudyTask? task,
  }) async {
    final titleController = TextEditingController(
      text: task?.title ?? '',
    );

    String selectedSubject = '';

    if (task != null &&
        subjects.any((s) => s.name == task.subject)) {
      selectedSubject = task.subject;
    } else if (subjects.isNotEmpty) {
      selectedSubject = subjects.first.name;
    }

    DateTime selectedDate =
    task == null
        ? DateTime.now()
        : DateTime.tryParse(task.date) ??
        DateTime.now();

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
              dialogContext,
              setDialogState,
              ) {
            return AlertDialog(
              title: Text(
                task == null
                    ? 'Add Study Task'
                    : 'Edit Study Task',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        textCapitalization:
                        TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Task Title',
                          hintText:
                          'e.g. Prepare Flutter presentation',
                          prefixIcon:
                          const Icon(Icons.edit_note),
                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(14),
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Enter task title';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      if (subjects.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.orange,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Please add a subject first.',
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: selectedSubject.isEmpty
                              ? null
                              : selectedSubject,
                          decoration: InputDecoration(
                            labelText: 'Subject',
                            prefixIcon:
                            const Icon(
                              Icons.book_outlined,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(14),
                            ),
                          ),
                          items: subjects.map(
                                (subject) {
                              return DropdownMenuItem<String>(
                                value: subject.name,
                                child: Text(
                                  subject.name,
                                  overflow:
                                  TextOverflow.ellipsis,
                                ),
                              );
                            },
                          ).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedSubject = value;
                              });
                            }
                          },
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty) {
                              return 'Select a subject';
                            }

                            return null;
                          },
                        ),

                      const SizedBox(height: 12),

                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.calendar_month,
                            color: Color(0xFF7C4DFF),
                          ),
                          title: const Text(
                            'Study Date',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            formatDate(selectedDate),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () async {
                            final picked =
                            await showDatePicker(
                              context: dialogContext,
                              initialDate: selectedDate,
                              firstDate:
                              DateTime(2020),
                              lastDate:
                              DateTime(2035),
                            );

                            if (picked != null) {
                              setDialogState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Cancel'),
                ),

                FilledButton(
                  onPressed: subjects.isEmpty
                      ? null
                      : () async {
                    // Validate fields first.
                    if (!formKey.currentState!
                        .validate()) {
                      return;
                    }

                    if (selectedSubject.isEmpty) {
                      return;
                    }

                    final title =
                    titleController.text.trim();

                    final selectedDateString =
                    formatDate(selectedDate);

                    // -----------------------------
                    // ADD NEW TASK
                    // -----------------------------

                    if (task == null) {
                      final newTask = StudyTask(
                        id: DateTime.now()
                            .microsecondsSinceEpoch
                            .toString(),
                        title: title,
                        subject: selectedSubject,
                        date: selectedDateString,
                        completed: false,
                      );

                      setState(() {
                        tasks.add(newTask);
                      });
                    }

                    // -----------------------------
                    // EDIT EXISTING TASK
                    // -----------------------------

                    else {
                      setState(() {
                        task.title = title;
                        task.subject =
                            selectedSubject;
                        task.date =
                            selectedDateString;
                      });
                    }

                    // -----------------------------
                    // SAVE DATA
                    // -----------------------------

                    await saveData();

                    // -----------------------------
                    // CLOSE DIALOG SAFELY
                    // -----------------------------

                    if (!mounted) return;

                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: Text(
                    task == null ? 'Add Task' : 'Save',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    // IMPORTANT:
    // Do NOT manually dispose titleController here.
    // Flutter manages the dialog widget lifecycle.
  }

  // ============================================================
  // DELETE SUBJECT
  // ============================================================

  Future<void> deleteSubject(Subject subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Subject?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${subject.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      subjects.removeWhere(
            (item) => item.id == subject.id,
      );
    });

    await saveData();
  }

  // ============================================================
  // DELETE TASK
  // ============================================================

  Future<void> deleteTask(StudyTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Task?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${task.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      tasks.removeWhere(
            (item) => item.id == task.id,
      );
    });

    await saveData();
  }
}