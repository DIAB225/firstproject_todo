import 'package:flutter/material.dart';
import 'package:list_todo/task.dart';
import 'package:intl/intl.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
  });

  Color _parseColorFromHex(String hexColor) {
    try {
      // Supprimer le # si présent
      String hex = hexColor.replaceAll('#', '');
      // Gérer les formats 6 et 8 caractères
      if (hex.length == 6) {
        hex = 'FF$hex'; // Ajouter l'opacité
      }
      // Convertir en entier
      int colorValue = int.parse(hex, radix: 16);
      return Color(colorValue);
    } catch (e) {
      // Si erreur, retourner une couleur par défaut
      return Colors.grey;
    }
  }

  String _formatTimeRange(String dateD, String dateF) {
    try {
      // Format attendu: "dd/MM/yyyy à HH:mm"
      final dateFormat = DateFormat('dd/MM/yyyy \'à\' HH:mm');
      final timeFormat = DateFormat('h:mm a');
      
      DateTime? startDate;
      DateTime? endDate;

      // Essayer de parser dateD
      if (dateD.isNotEmpty) {
        if (dateD.contains('à')) {
          startDate = dateFormat.parse(dateD);
        } else {
          startDate = DateFormat('dd/MM/yyyy').parse(dateD);
        }
      }

      // Essayer de parser dateF
      if (dateF.isNotEmpty) {
        if (dateF.contains('à')) {
          endDate = dateFormat.parse(dateF);
        } else {
          endDate = DateFormat('dd/MM/yyyy').parse(dateF);
        }
      }

      if (startDate != null && endDate != null) {
        final startTime = timeFormat.format(startDate);
        final endTime = timeFormat.format(endDate);
        return '$startTime - $endTime';
      } else if (startDate != null) {
        return timeFormat.format(startDate);
      } else if (dateD.isNotEmpty) {
        return dateD;
      }
      
      return '';
    } catch (e) {
      // Si erreur de parsing, retourner les dates telles quelles
      if (dateD.isNotEmpty && dateF.isNotEmpty) {
        return '$dateD - $dateF';
      }
      return dateD.isNotEmpty ? dateD : '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskColor = _parseColorFromHex(task.color);
    final timeRange = _formatTimeRange(task.dateD, task.dateF);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: taskColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre
                  Text(
                    task.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Horloge et plage horaire
                  if (timeRange.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          timeRange,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  // Note
                  if (task.note != null && task.note!.isNotEmpty)
                    Text(
                      task.note!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Label TODO vertical
            RotatedBox(
              quarterTurns: 1,
              child: Text(
                'TODO',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

