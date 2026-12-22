// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late bool _mealEnabled;
  late String _mealTime;
  late bool _waterEnabled;
  late String _waterTime;
  late bool _weighEnabled;
  late String _weighTime;

  @override
  void initState() {
    super.initState();
    final s = AppState.instance;
    _mealEnabled = s.mealReminderEnabled;
    _mealTime = s.mealReminderTime;
    _waterEnabled = s.waterReminderEnabled;
    _waterTime = s.waterReminderTime;
    _weighEnabled = s.weighReminderEnabled;
    _weighTime = s.weighReminderTime;
  }

  TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '12') ?? 12;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return TimeOfDay(
      hour: h.clamp(0, 23).toInt(),
      minute: m.clamp(0, 59).toInt(),
    );
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(String current, ValueChanged<String> onSelected) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(current),
    );
    if (picked != null) {
      setState(() => onSelected(_formatTime(picked)));
      await _persist();
    }
  }

  Future<void> _persist() async {
    await AppState.instance.updateReminders(
      mealEnabled: _mealEnabled,
      mealTime: _mealTime,
      waterEnabled: _waterEnabled,
      waterTime: _waterTime,
      weighEnabled: _weighEnabled,
      weighTime: _weighTime,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppState.instance.language;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(lang, 'notifications'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildReminderCard(
            icon: Icons.restaurant_outlined,
            title: AppStrings.of(lang, 'meal_reminder'),
            enabled: _mealEnabled,
            time: _mealTime,
            onToggle: (v) async {
              setState(() => _mealEnabled = v);
              await _persist();
            },
            onPickTime: () => _pickTime(_mealTime, (t) => _mealTime = t),
          ),
          const SizedBox(height: 12),
          _buildReminderCard(
            icon: Icons.water_drop_outlined,
            title: AppStrings.of(lang, 'water_reminder'),
            enabled: _waterEnabled,
            time: _waterTime,
            onToggle: (v) async {
              setState(() => _waterEnabled = v);
              await _persist();
            },
            onPickTime: () => _pickTime(_waterTime, (t) => _waterTime = t),
          ),
          const SizedBox(height: 12),
          _buildReminderCard(
            icon: Icons.monitor_weight_outlined,
            title: AppStrings.of(lang, 'weigh_reminder'),
            enabled: _weighEnabled,
            time: _weighTime,
            onToggle: (v) async {
              setState(() => _weighEnabled = v);
              await _persist();
            },
            onPickTime: () => _pickTime(_weighTime, (t) => _weighTime = t),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () {
              final active = <String>[
                if (_mealEnabled) '${AppStrings.of(lang, 'meal_reminder')} ($_mealTime)',
                if (_waterEnabled) '${AppStrings.of(lang, 'water_reminder')} ($_waterTime)',
                if (_weighEnabled) '${AppStrings.of(lang, 'weigh_reminder')} ($_weighTime)',
              ];
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    active.isEmpty
                        ? (lang == 'en' ? 'No active reminders.' : 'Aktif hatırlatıcı yok.')
                        : '${lang == 'en' ? 'Active:' : 'Aktif:'} ${active.join(' • ')}',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(
              lang == 'en'
                  ? 'Preview Active Reminders'
                  : 'Aktif Hatırlatıcıları Önizle',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard({
    required IconData icon,
    required String title,
    required bool enabled,
    required String time,
    required ValueChanged<bool> onToggle,
    required VoidCallback onPickTime,
  }) {
    final lang = AppState.instance.language;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            SwitchListTile(
              secondary: Icon(icon),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                enabled
                    ? (lang == 'en' ? 'Scheduled at $time' : 'Her gün saat $time')
                    : (lang == 'en' ? 'Disabled' : 'Kapalı'),
              ),
              value: enabled,
              onChanged: onToggle,
            ),
            if (enabled)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: onPickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        lang == 'en' ? 'Change Time ($time)' : 'Saati Seç ($time)',
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
