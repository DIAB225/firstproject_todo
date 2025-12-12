import 'package:list_todo/services/notification_service.dart';
import 'package:list_todo/task.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskTodo {

  final _client = Supabase.instance.client;
  final _todo = Supabase.instance.client.from('tasks');

  // Créer une tache 
  Future<Task?> createTask(Task newTask) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('Utilisateur non authentifié');
      }

      final inserted = await _todo.insert({
        ...newTask.toMap(),
        'user_id': userId,
      }).select().single();

      final createdTask = Task.fromMap(inserted);
      await NotificationService.instance.scheduleTaskReminder(createdTask);
      return createdTask;
    } catch (e) {
      print('Erreur création: $e');
      return null;
    }
  }

  // Lire les taches en temps réel 
  Stream<List<Task>> get tasksStream {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return const Stream.empty();
    }

    return _todo
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map(
          (data) => data.map((taskMap) => Task.fromMap(taskMap)).toList(),
        );
  }

  // Modifier une tache 
  Future<bool> updateTask(
    Task oldTask, 
    String newTitle, 
    String newNote, 
    String newDateD,
    String newDateF,
    int newRemind,
    String newRepeat,
    String newColor
  ) async {
    try {
      await _todo.update({
        'title': newTitle,
        'note': newNote,
        'dateD': newDateD,
        'dateF': newDateF,
        'remind': newRemind,
        'repeat': newRepeat,
        'color': newColor,
      }).eq('id', oldTask.id!);

      final updatedTask = Task(
        id: oldTask.id,
        title: newTitle,
        note: newNote,
        dateD: newDateD,
        dateF: newDateF,
        remind: newRemind,
        repeat: newRepeat,
        color: newColor,
        completed: oldTask.completed,
        userId: oldTask.userId,
      );

      await NotificationService.instance.scheduleTaskReminder(updatedTask);
      return true;
    } catch (e) {
      print('Erreur mise à jour: $e');
      return false;
    }
  }

  //  Supprimer une tache 
  Future<bool> deleteTask(Task task) async {
    try {
      await _todo.delete().eq('id', task.id!);
      if (task.id != null) {
        await NotificationService.instance.cancelTaskReminder(task.id!);
      }
      return true;
    } catch (e) {
      print('Erreur suppression: $e');
      return false;
    }
  }

  //  Compléter une tache 
  Future<bool> completeTask(Task task) async {
    try {
      if (task.id == null) {
        print('Erreur: La tâche n\'a pas d\'ID');
        return false;
      }

      await _todo.update({
        'completed': true,
      }).eq('id', task.id!);

      await NotificationService.instance.cancelTaskReminder(task.id!);

      print('Tâche complétée avec succès dans Supabase. ID: ${task.id}');
      return true;
    } catch (e) {
      print('Erreur complétion dans Supabase: $e');
      return false;
    }
  }
}