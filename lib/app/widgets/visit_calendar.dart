import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fluttertelegram/app/models/property.dart';

class VisitCalendar extends StatefulWidget {
  final List<Property> properties;
  final Function(DateTime)? onDaySelected;

  const VisitCalendar({
    super.key,
    required this.properties,
    this.onDaySelected,
  });

  @override
  State<VisitCalendar> createState() => _VisitCalendarState();
}

class _VisitCalendarState extends State<VisitCalendar> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Property>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEvents();
  }

  @override
  void didUpdateWidget(covariant VisitCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.properties != widget.properties) {
      _loadEvents();
    }
  }

  void _loadEvents() {
    // Dans une vraie application, ces événements viendraient d'une base de données
    // Pour l'instant, nous allons créer des événements fictifs basés sur les propriétés
    final events = <DateTime, List<Property>>{};
    
    // Créer quelques événements fictifs pour démonstration
    for (int i = 0; i < widget.properties.length && i < 5; i++) {
      final date = DateTime.now().add(Duration(days: i * 2));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      
      if (events.containsKey(normalizedDate)) {
        events[normalizedDate]!.add(widget.properties[i]);
      } else {
        events[normalizedDate] = [widget.properties[i]];
      }
    }
    
    setState(() {
      _events = events;
    });
  }

  List<Property> _getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Calendrier des visites',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TableCalendar(
              firstDay: DateTime.now().subtract(const Duration(days: 365)),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              calendarFormat: _calendarFormat,
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                
                if (widget.onDaySelected != null) {
                  widget.onDaySelected!(selectedDay);
                }
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
              eventLoader: _getEventsForDay,
              calendarStyle: const CalendarStyle(
                markerDecoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
              ),
              startingDayOfWeek: StartingDayOfWeek.monday,
            ),
            const SizedBox(height: 20),
            if (_selectedDay != null) ...[
              const Text(
                'Visites prévues',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildEventList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEventList() {
    final events = _getEventsForDay(_selectedDay!);
    
    if (events.isEmpty) {
      return const Text(
        'Aucune visite prévue pour cette date',
        style: TextStyle(
          color: Colors.grey,
        ),
      );
    }
    
    return Column(
      children: events.map((property) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(property.name),
            subtitle: Text(property.location),
            trailing: Text('${property.price.toStringAsFixed(0)} FCFA'),
            onTap: () {
              // Navigation vers les détails de la propriété
              // À implémenter selon la navigation de l'application
            },
          ),
        );
      }).toList(),
    );
  }
}