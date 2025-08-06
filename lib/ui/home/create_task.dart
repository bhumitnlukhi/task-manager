import 'package:firebase/framework/controller/task/task_controller.dart';
import 'package:firebase/framework/repository/task/model/task_model.dart';
import 'package:firebase/ui/utils/custom_button.dart';
import 'package:firebase/ui/utils/custom_text_field.dart';
import 'package:firebase/ui/utils/form_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CreateTask extends ConsumerStatefulWidget {
  final String? taskId;

  const CreateTask({super.key,this.taskId});

  @override
  ConsumerState<CreateTask> createState() => _CreateTaskState();
}

class _CreateTaskState extends ConsumerState<CreateTask> {

  ///Init
  @override
  void initState() {
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      final taskWatch = ref.watch(taskController);
      taskWatch.disposeController(isNotify:  true);
      if(widget.taskId != null) {
        ///for edit task
        taskWatch.prefilledData(widget.taskId ?? '');
      }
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
    bool isForEdit = (widget.taskId?.isNotEmpty ?? false);
    return Scaffold(
      appBar: AppBar(
        title: Text(isForEdit ? 'Edit Task' : 'Create Task'),
      ),
      body: Form(
        key: taskWatch.formKey,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /// Task title field
              CustomTextField(
                label: 'Task Title',
                hint: 'Enter task title',
                controller: taskWatch.titleController,
                validator: Validators.validateTaskTitle,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              /// Task description field
              CustomTextField(
                label: 'Description',
                hint: 'Enter task description (optional)',
                controller: taskWatch.descriptionController,
                validator: Validators.validateTaskDescription,
                textInputAction: TextInputAction.newline,
              ),

              const SizedBox(height: 24),

              ///date field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Due Date (Optional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: taskWatch.selectedDueDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      taskWatch.updateDate(picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            taskWatch.selectedDueDate != null
                                ? DateFormat('MMM dd, yyyy').format(taskWatch.selectedDueDate!)
                                : 'Select due date',
                            style: TextStyle(
                              fontSize: 16,
                              color: taskWatch.selectedDueDate != null
                                  ? Colors.black87
                                  : Colors.grey,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, color: Colors.grey),
                              if (taskWatch.selectedDueDate != null) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    taskWatch.updateDate(null);
                                  },
                                  child: const Icon(
                                    Icons.clear,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),


              // Error message if got error while creating
              if (taskWatch.errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    taskWatch.errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                  ),
                ),

              /// Create / Update button
              CustomButton(
                text: (widget.taskId?.isNotEmpty ?? false) ? 'Update Task' : 'Create Task',
                onPressed: addUpdateTask,
                isLoading: false,
              ),
            ],
          ),
        ),
      ),

    );
  }

  ///add update task function
  Future<void> addUpdateTask() async {
    final taskWatch = ref.watch(taskController);
    if (taskWatch.formKey.currentState!.validate()) {
      TaskModel task;
      if (widget.taskId != null) {
        task = await taskWatch.updateTask(
          taskId: widget.taskId!,
        );
      } else {
        task = await taskWatch.createTask();
      }

      if ((task != null) && mounted) {
        taskWatch.loadTasks();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (widget.taskId != null) ? 'Task updated successfully!' : 'Task created successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

}


