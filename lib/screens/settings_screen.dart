import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;
    final dailyXp = auth.getDailyXp();

    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      appBar: AppBar(
        title: const Text("PROTOCOL SETTINGS"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            _buildProfileCard(user),
            
            const SizedBox(height: 32),
            _sectionLabel("ACTIVITY RADIUS"),
            const SizedBox(height: 16),
            
            
            _buildCalendar(dailyXp),
            
            const SizedBox(height: 32),
            _sectionLabel("SYSTEM CONFIG"),
            const SizedBox(height: 16),
            
            
            _settingsItem(Icons.person_pin_outlined, "Member Profile", "Aryan Darekar • ID: ${user?.id.split('_').last ?? 'N/A'}", () {}),
            _settingsItem(Icons.notifications_active_outlined, "Neural Alerts", "Haptic feedback and sound pulses", () {}),
            _settingsItem(Icons.auto_awesome_mosaic_outlined, "Lab Preferences", "Dark mode • high precision scan", () {}),
            _settingsItem(Icons.cloud_sync_outlined, "Sync Status", "Verified • v4 Core Engine", () {}),
            _settingsItem(Icons.help_outline_rounded, "Neural Support", "Documentation and signal help", () {}),
            
            const SizedBox(height: 40),
            
            
            _buildLogoutButton(auth, context),
            
            const SizedBox(height: 40),
            Center(
              child: Text(
                "ELECTROLENS V2.0.0-PRO\nBUILT BY GOOGLE DEEPMIND TEAM",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.1), fontSize: 9, letterSpacing: 2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(color: AppTheme.cyan, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2),
    );
  }

  Widget _buildProfileCard(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.cyan, width: 2),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.cyan.withOpacity(0.2),
              child: const Icon(Icons.bolt, color: AppTheme.cyan, size: 30),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? "Explorer", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(user?.email ?? "no-signal@electrolens.ai", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _miniStat("LVL ${user?.level ?? 1}"),
                    const SizedBox(width: 8),
                    _miniStat("${user?.points ?? 0} XP"),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.cyan, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildCalendar(Map<DateTime, int> dailyXp) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2026, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(color: AppTheme.purple.withOpacity(0.4), shape: BoxShape.circle),
              selectedDecoration: const BoxDecoration(color: AppTheme.cyan, shape: BoxShape.circle),
              defaultTextStyle: const TextStyle(color: Colors.white),
              weekendTextStyle: const TextStyle(color: Colors.white60),
              outsideDaysVisible: false,
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
              rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final normalizedDate = DateTime(date.year, date.month, date.day);
                if (dailyXp.containsKey(normalizedDate)) {
                  final xp = dailyXp[normalizedDate]!;
                  return Positioned(
                    bottom: 1,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: xp > 500 ? Colors.amber : AppTheme.cyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }
                return null;
              },
            ),
          ),
          if (_selectedDay != null) ...[
            const Divider(color: Colors.white10),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.bolt, color: dailyXp[DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day)] != null ? AppTheme.cyan : Colors.white24, size: 16),
                   const SizedBox(width: 8),
                   Text(
                     dailyXp[DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day)] != null 
                      ? "Earned ${dailyXp[DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day)]} XP on this day"
                      : "No activity records found",
                     style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                   ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogoutButton(AuthService auth, BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
      ),
      child: InkWell(
        onTap: () async {
          await auth.logout();
          if (context.mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 22),
            SizedBox(width: 12),
            Text("TERMINATE NEURAL LINK", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _settingsItem(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white24, fontSize: 11)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white10, size: 18),
      ),
    );
  }
}
