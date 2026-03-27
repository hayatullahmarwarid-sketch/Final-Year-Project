import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _showUnreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final notifications = _showUnreadOnly
        ? controller.notifications.where((notification) => !notification.read).toList()
        : controller.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notificationSettings),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: !_showUnreadOnly,
                  onSelected: (_) => setState(() => _showUnreadOnly = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Unread (${controller.unreadNotificationCount})'),
                  selected: _showUnreadOnly,
                  onSelected: (_) => setState(() => _showUnreadOnly = true),
                ),
                const Spacer(),
                TextButton(
                  onPressed: controller.unreadNotificationCount == 0
                      ? null
                      : controller.markAllNotificationsRead,
                  child: const Text('Mark all read'),
                ),
              ],
            ),
          ),
          Expanded(
            child: notifications.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'All caught up',
                    message: 'No unread notifications at the moment.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _NotificationTile(notification: notification),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final settings = controller.notificationSettings;
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SectionCard(
            title: 'Notifications',
            child: Column(
              children: [
                _SettingSwitch(
                  label: 'Enable Notifications',
                  value: settings['enable_notifications'] ?? true,
                  onChanged: (value) =>
                      controller.updateNotificationSetting('enable_notifications', value),
                ),
                _SettingSwitch(
                  label: 'Show Badges',
                  value: settings['show_badges'] ?? true,
                  onChanged: (value) =>
                      controller.updateNotificationSetting('show_badges', value),
                ),
                _SettingSwitch(
                  label: 'Sound',
                  value: settings['sound'] ?? false,
                  onChanged: (value) =>
                      controller.updateNotificationSetting('sound', value),
                ),
                _SettingSwitch(
                  label: 'Vibration',
                  value: settings['vibration'] ?? true,
                  onChanged: (value) =>
                      controller.updateNotificationSetting('vibration', value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Appearance',
            child: _SettingSwitch(
              label: 'Dark Mode',
              value: settings['dark_mode'] ?? false,
              onChanged: (value) => controller.updateNotificationSetting('dark_mode', value),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
  });

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AppController>();
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        controller.markNotificationRead(notification.id);
        if (notification.targetRoute != null) {
          Navigator.of(context).pushNamed(
            notification.targetRoute!,
            arguments: notification.targetId,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.read ? Colors.white : AppTheme.primary.withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE7ECE7)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: _kindColor(notification.kind).withOpacity(0.12),
              child: Icon(_kindIcon(notification.kind), color: _kindColor(notification.kind)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(notification.time, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(notification.body, style: Theme.of(context).textTheme.bodySmall),
                  if (notification.badgeLabel != null) ...[
                    const SizedBox(height: 10),
                    StatusBadge(
                      label: notification.badgeLabel!,
                      foreground: AppTheme.primary,
                      background: AppTheme.primary.withOpacity(0.08),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}

Color _kindColor(NotificationKind kind) {
  switch (kind) {
    case NotificationKind.decree:
      return AppTheme.primary;
    case NotificationKind.exam:
      return Colors.blue;
    case NotificationKind.certificate:
      return AppTheme.gold;
    case NotificationKind.system:
      return Colors.purple;
  }
}

IconData _kindIcon(NotificationKind kind) {
  switch (kind) {
    case NotificationKind.decree:
      return Icons.description_rounded;
    case NotificationKind.exam:
      return Icons.school_rounded;
    case NotificationKind.certificate:
      return Icons.workspace_premium_rounded;
    case NotificationKind.system:
      return Icons.settings_rounded;
  }
}
