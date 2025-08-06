import 'package:firebase/framework/controller/auth/login_controller.dart';
import 'package:firebase/framework/controller/task/task_controller.dart';
import 'package:firebase/ui/auth/login.dart';
import 'package:firebase/ui/home/create_task.dart';
import 'package:firebase/ui/home/helper/empty_task_widget.dart';
import 'package:firebase/ui/home/helper/task_list_tile.dart';
import 'package:firebase/ui/utils/app_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskList extends ConsumerStatefulWidget {
  const TaskList({super.key});

  @override
  ConsumerState<TaskList> createState() => _TaskListState();
}

class _TaskListState extends ConsumerState<TaskList> {

  ///Init
  @override
  void initState() {
    super.initState();
    ref.read(taskController).disposeController();
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) async {
     await ref.watch(taskController).loadTasks();
    });
  }

  ///Dispose
  @override
  void dispose() {
    super.dispose();
  }

  ///Build
  @override
  Widget build(BuildContext context) {
    final taskWatch = ref.watch(taskController);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          //Logout button
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: InkWell(
                onTap: () async {
                  final success = await ref.watch(loginController).signOut();
                  if (success && mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const Login()),
                    );
                  }
                },
                child: Icon(Icons.logout, color: Colors.red)),
          ),
        ],
      ),
      body: taskWatch.isLoading || ref.watch(loginController).isLoading ?
             Center(child: const CircularProgressIndicator())  :
           Column(
        children: [
          ///  filter row
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    filterWidget(
                      'All',
                      TaskFilter.all
                    ),
                    const SizedBox(width: 8),
                    filterWidget(
                      'Active',
                      TaskFilter.incomplete
                    ),
                    const SizedBox(width: 8),
                    filterWidget(
                      'Completed',
                      TaskFilter.completed
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// Tasks list
          Expanded(
            child: taskWatch.allTasks.isEmpty
                ? EmptyTaskWidget(
              message:'No tasks yet. Create your first task!',
              actionText:  'Create Task' ,
              onActionPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CreateTask()),
                );
              },
            )
                : RefreshIndicator(
              onRefresh: () async {
                await taskWatch.loadTasks();
              },
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: taskWatch.currentFilter == TaskFilter.all ? taskWatch.allTasks.length : taskWatch.filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = taskWatch.currentFilter == TaskFilter.all ? taskWatch.allTasks[index] : taskWatch.filteredTasks[index];
                  return TaskListTile(
                    task: task,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title:  Text(task.title),
                          content: Text(task.description),
                        ),
                      );
                    },
                    onToggleComplete: () {
                      taskWatch.taskCompletionUpdate(task.id);
                    },
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  CreateTask(taskId: task.id,)),
                      );
                    },
                    onDelete: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Task'),
                          content: Text('Are you sure you want to delete "${task.title}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context); // Close dialog
                                taskWatch.deleteTask(task.id);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Task deleted successfully!'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              },
                              child: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                      },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTask()),
          );
          },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget filterWidget(
      String label,
      TaskFilter filter
      ) {
    final isSelected = filter == ref.watch(taskController).currentFilter;

    return Expanded(
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => ref.watch(taskController).setFilter(filter),
        selectedColor: Theme.of(context).primaryColor,
        backgroundColor: Colors.grey[200],
      ),
    );
  }

}


