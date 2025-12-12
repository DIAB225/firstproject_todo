import 'package:flutter/material.dart';
import 'package:list_todo/services/taskService.dart';
import 'package:list_todo/task.dart';
import 'package:list_todo/views/AddTask/color_task.dart';
import 'package:list_todo/views/composants/constant.dart';
import 'package:list_todo/views/composants/default-button.dart';
import 'package:list_todo/views/composants/text_style.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskAddScreen extends StatefulWidget {
  const TaskAddScreen({super.key});

  @override
  State<TaskAddScreen> createState() => _TaskAddScreenState();
}

class _TaskAddScreenState extends State<TaskAddScreen> {
  Color selectedColor = blue;
  final tasktodo = TaskTodo();
  final _taskformkey = GlobalKey<_TaskFormState>(); // Changé le type
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text("Add Task",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24
                  ),
              ),
              TaskForm(key: _taskformkey),
              Row(
                children: [
                  ColorTask(
                    taskcolor: blue, 
                    isSelected: selectedColor == blue,
                    onTap: () { 
                      setState(() {
                        selectedColor = blue;
                      });
                    },
                  ),
                  ColorTask(
                    taskcolor: rouge, 
                    isSelected: selectedColor == rouge, 
                    onTap: () { 
                      setState(() {
                        selectedColor = rouge;
                      });
                    },
                  ),
                  ColorTask(
                    taskcolor: jaune, 
                    isSelected: selectedColor == jaune, 
                    onTap: () { 
                      setState(() {
                        selectedColor = jaune;
                      });
                    },
                  ),
                  ColorTask(
                    taskcolor: vert, 
                    isSelected: selectedColor == vert, 
                    onTap: () { 
                      setState(() {
                        selectedColor = vert;
                      });
                    },
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: DefaultButton(
                      text: 'Create', 
                      buttonColor: blue, 
                      press: createTask // Ajouté l'appel à la fonction
                    ),
                  )
                ],
              ),
              SizedBox(height: 20)         
            ],
          ),
        ),
      ),
    );
  }

  Future<void> createTask() async {
    final taskData = _taskformkey.currentState?.getTaskData();
    String colorHex = selectedColor.value.toRadixString(16).padLeft(8, '0');
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expirée, veuillez vous reconnecter.'),
          ),
        );
      }
      return;
    }

    print('=== DEBUG CREATE TASK ===');
      print('Title: ${taskData?['title']}');
      print('Note: ${taskData?['note']}');
      print('DateD: ${taskData?['dateD']}');
      print('DateF: ${taskData?['dateF']}');
      print('Remind: ${taskData?['remind']}');
      print('Repeat: ${taskData?['repeat']}');
      print('Color original: ${selectedColor.value}');
      print('Color hex: $colorHex');
    
    if (taskData != null) {
      final task = Task(
        title: taskData['title'], 
        note: taskData['note'], 
        dateD: taskData['dateD'], 
        dateF: taskData['dateF'], 
        remind: taskData['remind'], 
        repeat: taskData['repeat'], 
        color: colorHex,
        userId: userId,
      );

      final createdTask = await tasktodo.createTask(task);
      
      if (mounted && createdTask != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tâche créée et rappel programmé'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la création de la tâche'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}


class TaskForm extends StatefulWidget {
  const TaskForm({super.key});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formkey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();
  final _dateD = TextEditingController();
  final _dateF = TextEditingController();
  final _starttime = TextEditingController();
  final _endTime = TextEditingController();
  DateTime? dateD;
  DateTime? dateF;
  var dateFormat = DateFormat('dd/MM/yyyy');
  TimeOfDay? starttime;
  TimeOfDay? endtime;
  
  // Formater le DateTime complet pour l'affichage
  String _formatStartDateTime() {
    if (dateD == null) return '';
    
    String dateStr = dateFormat.format(dateD!);
    String timeStr = starttime != null ? starttime!.format(context) : '';
    
    if (timeStr.isNotEmpty) {
      return '$dateStr à $timeStr';
    } else {
      return dateStr;
    }
  }
  
  String _formatEndDateTime() {
    if (dateF == null) return '';
    
    String dateStr = dateFormat.format(dateF!);
    String timeStr = endtime != null ? endtime!.format(context) : '';
    
    if (timeStr.isNotEmpty) {
      return '$dateStr à $timeStr';
    } else {
      return dateStr;
    }
  }
  
  int selectRemind = 5;
  List<int> remindList = [5, 10, 15, 20];
  String selectRepeat = 'None';
  List<String> repeatList = ['None', 'Daily', 'Weekly', 'Monthly'];

  Map<String, dynamic>? getTaskData() {
    if (_formkey.currentState!.validate()) {
      return {
        'title': _title.text,           
        'note': _note.text,
        'dateD': _formatStartDateTime(), 
        'dateF': _formatEndDateTime(), 
        'remind': selectRemind,
        'repeat': selectRepeat,
      };
    }
    return null;
  }
  
  @override 
  void dispose() {
    _dateD.dispose();
    _dateF.dispose();
    _endTime.dispose();
    _starttime.dispose();
    _note.dispose();
    _title.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formkey,
      child:  Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StyleText(text: 'Title'),
            titleTextForm(),
            SizedBox(height: 8),
            StyleText(text: 'Note'),
            noteTextForm(),
            SizedBox(height: 8),
            StyleText(text: 'Start Date'),
            dateDTextForm(),
            SizedBox(height: 8),
            StyleText(text: 'End Date'),
            dateFTextForm(),
            SizedBox(height: 8),
            timeTextForm(),
            SizedBox(height: 8),
            StyleText(text: 'Remind'),
            remindTextForm(),
            SizedBox(height: 8),
            StyleText(text: 'Repeat'),
            repeatTextForm(),
            SizedBox(height: 8),
            StyleText(text: 'Color'),
          ],
        ),
      );
  }

  TextFormField titleTextForm() {
    return TextFormField(
      controller: _title,
      decoration: InputDecoration(
        hintText: "Enter title here",
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a title';
        }
        return null;
      },
    );
  }

  TextFormField noteTextForm() {
    return TextFormField(
      controller: _note,
      decoration: InputDecoration(
        hintText: "Enter note here",
      ),
      maxLength: 40,
    );
  }

  TextFormField dateDTextForm() {
    return TextFormField(
      controller: _dateD,
      decoration: InputDecoration(
        hintText: "Select date",
        suffixIcon: Icon(Icons.date_range)
      ),
      readOnly: true, 
      onTap: () async {
        dateD = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020), 
          lastDate: DateTime(2030)
        );

        if (dateD != null) {
          setState(() {
            _dateD.text = dateFormat.format(dateD!);
          });
        }   
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a date';
        }
        return null;
      },
    );
  }
  TextFormField dateFTextForm() {
    return TextFormField(
      controller: _dateF,
      decoration: InputDecoration(
        hintText: "Select date",
        suffixIcon: Icon(Icons.date_range)
      ),
      readOnly: true, 
      onTap: () async {
        dateF = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020), 
          lastDate: DateTime(2030)
        );

        if (dateF != null) {
          setState(() {
            _dateF.text = dateFormat.format(dateF!);
          });
        }   
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a date';
        }
        return null;
      },
    );
  }

  Row timeTextForm() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StyleText(text: 'Start Time'),
              TextFormField(
                controller: _starttime,
                decoration: InputDecoration(
                  hintText: "Time",
                  suffixIcon: Icon(Icons.access_time)
                ),
                readOnly: true, 
                onTap: () async {
                  starttime = await showTimePicker(
                    context: context, 
                    initialTime: TimeOfDay.now()
                  );

                  if (starttime != null) {
                    setState(() {
                      _starttime.text = starttime!.format(context);
                    });
                  }
                },
              ),
            ],
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StyleText(text: 'End Time'),
              TextFormField(
                controller: _endTime,
                decoration: InputDecoration(
                  hintText: "Time",
                  suffixIcon: Icon(Icons.access_time)
                ),
                readOnly: true,
                onTap: () async {
                  endtime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now()
                  );
                  
                  if (endtime != null) {
                    setState(() {
                      _endTime.text = endtime!.format(context);
                    });
                  }   
                },
              ),
            ],
          ),
        )
      ],
    );
  }
  
  DropdownButtonFormField<int> remindTextForm() {
    return DropdownButtonFormField(
      icon: Icon(Icons.keyboard_arrow_down, size: 32),
      decoration: InputDecoration(
        hintText: "$selectRemind minutes early"
      ),
      items: remindList.map((int listRemind) {
        return DropdownMenuItem<int>(
          value: listRemind,
          child: Text("$listRemind minutes early")
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectRemind = value ?? 0;
        });
      }
    );
  }

  DropdownButtonFormField<String> repeatTextForm() {
    return DropdownButtonFormField(
      icon: Icon(Icons.keyboard_arrow_down, size: 32),
      decoration: InputDecoration(
        hintText: selectRepeat,
      ),
      items: repeatList.map((String repeatList) {
        return DropdownMenuItem(
          value: repeatList,
          child: Text(repeatList)
        );
      }).toList(), 
      onChanged: (value) {
        setState(() {
          selectRepeat = value ?? "";
        });
      }
    );
  }
}