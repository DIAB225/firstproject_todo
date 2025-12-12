import 'package:flutter/material.dart';
import 'package:list_todo/services/auth_services.dart';
import 'package:list_todo/services/taskService.dart';
import 'package:list_todo/task.dart';
import 'package:list_todo/views/composants/constant.dart';
import 'package:list_todo/views/composants/task_actions_modal.dart';
import 'package:list_todo/views/composants/task_card.dart';
import 'package:list_todo/views/composants/date_selector.dart';
import 'package:intl/intl.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _handleLogout(BuildContext context) async {
    final authServices = AuthServices();
    await authServices.logout();
  }

  final todoData = TaskTodo();
  DateTime _selectedDate = DateTime.now();

  // Extraire la date depuis une chaîne formatée (ex: "14/11/2023 à 09:59" -> DateTime(2023, 11, 14))
  DateTime? _extractDateFromString(String dateString) {
    if (dateString.isEmpty) return null;
    
    try {
      // Format attendu: "dd/MM/yyyy à HH:mm" ou "dd/MM/yyyy"
      if (dateString.contains('à')) {
        final parts = dateString.split('à');
        if (parts.isNotEmpty) {
          final datePart = parts[0].trim();
          final dateFormat = DateFormat('dd/MM/yyyy');
          return dateFormat.parse(datePart);
        }
      } else {
        final dateFormat = DateFormat('dd/MM/yyyy');
        return dateFormat.parse(dateString.trim());
      }
    } catch (e) {
      debugPrint('Erreur lors du parsing de la date: $dateString - $e');
      return null;
    }
    return null;
  }

  // Vérifier si une tâche correspond à la date sélectionnée
  bool _taskMatchesDate(Task task, DateTime selectedDate) {
    // Extraire la date de début (dateD)
    final taskDate = _extractDateFromString(task.dateD);
    
    if (taskDate == null) return false;
    
    // Comparer seulement la date (jour/mois/année) sans l'heure
    return taskDate.year == selectedDate.year &&
           taskDate.month == selectedDate.month &&
           taskDate.day == selectedDate.day;
  }

  // Filtrer les tâches selon la date sélectionnée
  List<Task> _filterTasksByDate(List<Task> tasks, DateTime selectedDate) {
    return tasks.where((task) => _taskMatchesDate(task, selectedDate)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // Header avec date et bouton logout
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "ToDo Apps",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _handleLogout(context),
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Titre "Today" et bouton "+ Add Task"
              buttonAddTask(context),
              const SizedBox(height: 20),
              // Sélecteur de dates
              DateSelector(
                selectedDate: _selectedDate,
                onDateSelected: (date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
              ),
              const SizedBox(height: 20),
              // Liste des tâches
              Expanded(
                child: StreamBuilder<List<Task>>(
                  stream: todoData.tasksStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Erreur : ${snapshot.error}'),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: Text('Aucune tâche disponible'),
                      );
                    }

                    final allTasks = snapshot.data!;
                    final filteredTasks = _filterTasksByDate(allTasks, _selectedDate);

                    if (filteredTasks.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune tâche en cours',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        return TaskCard(
                          task: task,
                          onTap: () {
                            _showTaskActionsModal(context, task);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTaskActionsModal(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return TaskActionsModal(
          onComplete: () async {
            final success = await todoData.completeTask(task);
            if (success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tâche complétée avec succès'),
                  backgroundColor: Colors.green,
                ),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Erreur lors de la complétion de la tâche'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          onDelete: () async {
            // Confirmation avant suppression
            if (context.mounted) {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirmer la suppression'),
                    content: const Text('Êtes-vous sûr de vouloir supprimer cette tâche ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  );
                },
              );

              if (confirm == true) {
                final success = await todoData.deleteTask(task);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tâche supprimée avec succès'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Erreur lors de la suppression de la tâche'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            }
          },
          onClose: () {
            // Fermer le modal (fait automatiquement par Navigator.pop)
          },
        );
      },
    );
  }

  Widget buttonAddTask(BuildContext context) {
    // Formater la date manuellement
    final monthNames = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin',
                        'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
    final dayNames = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    final dateStr = '${dayNames[_selectedDate.weekday - 1]} ${_selectedDate.day} ${monthNames[_selectedDate.month - 1]} ${_selectedDate.year}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateStr,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Today",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: () {
            Navigator.pushNamed(context, '/Addtask');
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            "Add Task",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}