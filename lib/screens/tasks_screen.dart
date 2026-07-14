import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:task_manager/data/model/api_response.dart';
import 'package:task_manager/data/service/api_caller.dart';
import 'package:task_manager/utils/urls.dart';
import '../data/model/task_model.dart';
import '../data/model/task_status_count_model.dart';
import '../widget/task_card.dart';
import '../widget/task_count_by_status.dart';
import 'add_new_task_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _selectedStatus = 'New';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    getAllTaskCount();
    getTasksByStatus(_selectedStatus);
  }

  List<TaskStatusCountModel> taskCount = [];

  Future<void> getAllTaskCount() async {
    final ApiResponse response = await ApiCaller.getRequest(url: TMUrls.getTaskCountURL);
    List<TaskStatusCountModel> taskC = [];

    if (response.isSuccess) {
      for (Map<String, dynamic> jsonData in (response.responseData['data'])) {
        taskC.add(TaskStatusCountModel.fromJson(jsonData));
      }
      taskC.removeWhere((e) => e.sId == null);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.responseData['data'] ?? 'Error fetching counts')));
      }
    }

    setState(() {
      taskCount = taskC;
    });
  }

  List<TaskModel> tasks = [];

  Future<void> getTasksByStatus(String status) async {
    setState(() {
      _isLoading = true;
      _selectedStatus = status;
    });
    final ApiResponse response = await ApiCaller.getRequest(url: TMUrls.getTaskByStatusURL(status));

    List<TaskModel> taskList = [];

    if (response.isSuccess) {
      for (Map<String, dynamic> jsonData in (response.responseData['data'])) {
        taskList.add(TaskModel.fromJson(jsonData));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.responseData['data'] ?? 'Error fetching tasks')));
      }
    }

    setState(() {
      tasks = taskList;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> statusOrder = ['New', 'Progress', 'Completed', 'Cancelled'];
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: statusOrder.length,
                itemBuilder: (context, index) {
                  final status = statusOrder[index];
                  final task = taskCount.firstWhere((e) => e.sId == status,
                      orElse: () => TaskStatusCountModel(sId: status, sum: 0));
                  return GestureDetector(
                    onTap: () {
                      getTasksByStatus(status);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: _selectedStatus == status
                            ? Border.all(color: Colors.white, width: 2)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TaskCountByStatus(
                        title: task.sId.toString(),
                        count: task.sum ?? 0,
                      ),
                    ),
                  );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return const SizedBox(width: 20);
                },
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskCard(
                        taskModel: task,
                        CardColor: _getStatusColor(task.status ?? 'New'),
                        refreshParent: () async {
                          await getAllTaskCount();
                          await getTasksByStatus(_selectedStatus);
                        },
                      );
                    }),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddNewTaskScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'New':
        return Colors.blue;
      case 'Progress':
        return Colors.purple;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
