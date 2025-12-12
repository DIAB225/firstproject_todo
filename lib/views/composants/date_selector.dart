import 'package:flutter/material.dart';

class DateSelector extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const DateSelector({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  State<DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<DateSelector> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedDate();
    });
  }

  @override
  void didUpdateWidget(DateSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelectedDate();
      });
    }
  }

  void _scrollToSelectedDate() {
    if (!_scrollController.hasClients) return;
    
    final dates = _getDatesAround(widget.selectedDate, 7, 7);
    final selectedIndex = dates.indexWhere((date) =>
        date.year == widget.selectedDate.year &&
        date.month == widget.selectedDate.month &&
        date.day == widget.selectedDate.day);

    if (selectedIndex != -1) {
      final itemWidth = 78.0; // 70 + 8 (margin)
      final scrollPosition = selectedIndex * itemWidth;
      
      // Attendre un frame supplémentaire pour s'assurer que le layout est complet
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients && _scrollController.position.hasContentDimensions) {
          final maxScroll = _scrollController.position.maxScrollExtent;
          final targetPosition = scrollPosition.clamp(0.0, maxScroll);
          
          _scrollController.animateTo(
            targetPosition,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<DateTime> _getDatesAround(DateTime date, int daysBefore, int daysAfter) {
    List<DateTime> dates = [];
    for (int i = -daysBefore; i <= daysAfter; i++) {
      dates.add(date.add(Duration(days: i)));
    }
    return dates;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    final dates = _getDatesAround(widget.selectedDate, 7, 7);

    return SizedBox(
      height: 90,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = _isSameDay(date, widget.selectedDate);
          
          // Formater la date
          final monthNames = ['JAN', 'FÉV', 'MAR', 'AVR', 'MAI', 'JUN', 
                              'JUL', 'AOÛ', 'SEP', 'OCT', 'NOV', 'DÉC'];
          final dayNames = ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];
          final monthStr = monthNames[date.month - 1];
          final dayStr = date.day.toString();
          final dayNameStr = dayNames[date.weekday - 1];

          return GestureDetector(
            onTap: () => widget.onDateSelected(date),
            child: Container(
              width: 70,
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF7367F0) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: isSelected ? null : Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Mois en haut
                    Text(
                      monthStr,
                      style: TextStyle(
                        color: isSelected ? Colors.white.withOpacity(0.8) : Colors.grey.shade600,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Jour au milieu
                    Text(
                      dayStr,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Jour de la semaine en bas
                    Text(
                      dayNameStr,
                      style: TextStyle(
                        color: isSelected ? Colors.white.withOpacity(0.8) : Colors.grey.shade600,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}