import 'notification_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController _controller = TextEditingController();

  // Get current logged-in user ID
  String get userId => FirebaseAuth.instance.currentUser!.uid;

  // Reference to user's task collection
  CollectionReference get _taskCollection => FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('tasks');

  DateTime? due;
  bool saving = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String dateLabel(DateTime date) {
    final m = MaterialLocalizations.of(context);
    return '${m.formatMediumDate(date)}   ·   ${TimeOfDay.fromDateTime(date).format(context)}';
  }

  void notify(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> pick() async {
    final now = DateTime.now();
    final date = await showDatePicker(
        context: context,
        initialDate: due != null && due!.isAfter(now) ? due! : now,
        firstDate: now,
        lastDate: DateTime(now.year + 10));
    if (!mounted || date == null) return;
    final time = await showTimePicker(
        context: context,
        initialTime:
            TimeOfDay.fromDateTime(due ?? now.add(const Duration(hours: 1))));
    if (!mounted || time == null) return;
    final when =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!when.isAfter(DateTime.now())) {
      notify(AppLocalizations.of(context)!.timePassed);
      return;
    }
    setState(() => due = when);
  }

  Future<void> _addTask() async {
    final title = _controller.text.trim();
    if (saving || title.isEmpty) return;
    final l = AppLocalizations.of(context)!;
    final date = due;
    if (date != null && !date.isAfter(DateTime.now())) {
      notify(l.timePassed);
      return;
    }
    setState(() => saving = true);
    final ref = _taskCollection.doc();
    bool scheduled = false, exact = true;
    try {
      if (date != null) {
        exact = await NotificationService.schedule(ref.id, title, date, l,
            offerExact: () async {
          if (!mounted) return false;
          return await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                          title: Text(l.remindMe),
                          content: Text(l.reminderLate),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(l.skipTour)),
                            FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(l.continueButton))
                          ])) ??
              false;
        });
        scheduled = true;
      }
      await ref.set({
        'title': title,
        'completed': false,
        'createdAt': FieldValue.serverTimestamp(),
        if (date != null) 'dueAt': Timestamp.fromDate(date)
      });
      if (!mounted) return;
      _controller.clear();
      due = null;
      if (!exact) notify(l.reminderLate);
    } catch (_) {
      if (scheduled) {
        try {
          await NotificationService.cancelTask(ref.id);
        } catch (_) {}
      }
      notify(date != null && !scheduled ? l.reminderFailed : l.serviceFailed);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> finishTask(String id, bool delete, bool timed) async {
    final l = AppLocalizations.of(context)!;
    try {
      final ref = _taskCollection.doc(id);
      if (timed) await NotificationService.cancelTask(id);
      if (delete) {
        await ref.delete();
      } else {
        await ref.update({'completed': true});
      }
    } catch (_) {
      notify(l.serviceFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: l10n.appHelp,
              onPressed: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                          title: Text(l10n.appHelp),
                          content: Text(l10n.taskHint),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(MaterialLocalizations.of(ctx)
                                    .okButtonLabel))
                          ])))
        ],
        title: Text(l10n.todoTitle),
        backgroundColor: Colors.green.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ================= ADD TASK FIELD =================
            Row(
              children: [
                Expanded(
                  child: TextField(
                    enabled: !saving,
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: l10n.addNewTask,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: saving ? null : _addTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),

            Row(children: [
              Expanded(
                  child: TextButton.icon(
                      onPressed: saving ? null : pick,
                      icon: const Icon(Icons.alarm_add),
                      label:
                          Text(due == null ? l10n.remindMe : dateLabel(due!)))),
              if (due != null)
                IconButton(
                    onPressed: saving ? null : () => setState(() => due = null),
                    icon: const Icon(Icons.clear))
            ]),

            // ================= TASK LIST =================
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _taskCollection
                    .orderBy('createdAt', descending: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError)
                    return Center(child: Text(l10n.serviceFailed));
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noTasksYet,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  final tasks = snapshot.data!.docs;

                  final pending =
                      tasks.where((doc) => doc['completed'] == false).toList();

                  final completed =
                      tasks.where((doc) => doc['completed'] == true).toList();

                  return ListView(
                    children: [
                      // ================= UPCOMING =================
                      Text(
                        l10n.upcomingTasks,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      ...pending.map((doc) {
                        return Card(
                          child: ListTile(
                            title: Text(doc['title']),
                            subtitle: (doc.data() as Map)['dueAt'] is Timestamp
                                ? Text(dateLabel(
                                    (doc['dueAt'] as Timestamp).toDate()))
                                : null,
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                              onPressed: () => finishTask(doc.id, false,
                                  (doc.data() as Map)['dueAt'] != null),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 20),

                      // ================= COMPLETED =================
                      if (completed.isNotEmpty)
                        Text(
                          l10n.completedTasks,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                      ...completed.map((doc) {
                        return Card(
                          color: Colors.green.shade50,
                          child: ListTile(
                            title: Text(
                              doc['title'],
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () => finishTask(doc.id, true,
                                  (doc.data() as Map)['dueAt'] != null),
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
