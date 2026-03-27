import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class DecreeUploadDashboardScreen extends StatefulWidget {
  const DecreeUploadDashboardScreen({super.key});

  @override
  State<DecreeUploadDashboardScreen> createState() => _DecreeUploadDashboardScreenState();
}

class _DecreeUploadDashboardScreenState extends State<DecreeUploadDashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppController>().decreeUploadDashboard;
    final sections = [
      _decreeDashboardOverview(context, data),
      _decreeRecords(context, data),
      _decreeReports(context, data),
      _settingsPanel(context),
      _helpPanel(context, 'Upload', 'Use the dashboard or decree management section to add PDF decrees and metadata.'),
    ];

    return _AdminShell(
      title: 'Decree Upload Dashboard',
      subtitle: 'Manage decree publishing, analytics, and report exports',
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('Dashboard')),
        NavigationRailDestination(icon: Icon(Icons.description_rounded), label: Text('Decrees')),
        NavigationRailDestination(icon: Icon(Icons.bar_chart_rounded), label: Text('Reports')),
        NavigationRailDestination(icon: Icon(Icons.settings_rounded), label: Text('Settings')),
        NavigationRailDestination(icon: Icon(Icons.help_outline_rounded), label: Text('Help')),
      ],
      selectedIndex: _index,
      onSelected: (value) => setState(() => _index = value),
      body: sections[_index],
    );
  }
}

class InspectionDashboardScreen extends StatefulWidget {
  const InspectionDashboardScreen({super.key});

  @override
  State<InspectionDashboardScreen> createState() => _InspectionDashboardScreenState();
}

class _InspectionDashboardScreenState extends State<InspectionDashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppController>().inspectionDashboard;
    final sections = [
      _inspectionOverview(context, data),
      _formsPanel(context, data),
      _assignmentsPanel(context, data),
      _examPanel(context, data),
      _inspectionReports(context, data),
      _settingsPanel(context),
    ];

    return _AdminShell(
      title: 'Inspection Dashboard',
      subtitle: 'Assignments, field forms, implementation progress, and exam results',
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('Dashboard')),
        NavigationRailDestination(icon: Icon(Icons.list_alt_rounded), label: Text('Forms')),
        NavigationRailDestination(icon: Icon(Icons.assignment_rounded), label: Text('Assignments')),
        NavigationRailDestination(icon: Icon(Icons.school_rounded), label: Text('Exams')),
        NavigationRailDestination(icon: Icon(Icons.bar_chart_rounded), label: Text('Reports')),
        NavigationRailDestination(icon: Icon(Icons.settings_rounded), label: Text('Settings')),
      ],
      selectedIndex: _index,
      onSelected: (value) => setState(() => _index = value),
      body: sections[_index],
    );
  }
}

class SystemAdminDashboardScreen extends StatelessWidget {
  const SystemAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppController>().systemAdminData;
    return _AdminShell(
      title: 'System Admin Dashboard',
      subtitle: 'Platform health, alerts, active modules, and quick actions',
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('Overview')),
      ],
      selectedIndex: 0,
      onSelected: (_) {},
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: data.metrics.map((metric) {
              return SizedBox(
                width: 260,
                child: MetricCard(
                  label: metric.label,
                  value: metric.value,
                  icon: Icons.monitor_heart_rounded,
                  color: colorFromHex(metric.accentHex),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Alerts',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: data.alerts
                  .map((alert) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('- $alert'),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Active Modules',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: data.activeModules.map((module) => Chip(label: Text(module))).toList(),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Quick Actions',
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: data.quickActions
                  .map((action) => FilledButton.tonal(onPressed: () {}, child: Text(action)))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminShell extends StatelessWidget {
  const _AdminShell({
    required this.title,
    required this.subtitle,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
  });

  final String title;
  final String subtitle;
  final List<NavigationRailDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AppController>();
    return Scaffold(
      backgroundColor: AppTheme.adminBackground,
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelected,
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              destinations: destinations,
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    color: Colors.white,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: Theme.of(context).textTheme.headlineMedium),
                              const SizedBox(height: 4),
                              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            controller.logout();
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              AppRoutes.login,
                              (route) => false,
                            );
                          },
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Logout'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _decreeDashboardOverview(BuildContext context, DecreeUploadDashboardData data) {
  final published = data.records.where((record) => record.status == DecreeRecordStatus.published).length;
  final pending = data.records.where((record) => record.status == DecreeRecordStatus.pending).length;
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(width: 240, child: MetricCard(label: 'Published', value: '$published', icon: Icons.task_alt_rounded, color: AppTheme.primary)),
          SizedBox(width: 240, child: MetricCard(label: 'Pending', value: '$pending', icon: Icons.pending_actions_rounded, color: AppTheme.gold)),
          SizedBox(width: 240, child: MetricCard(label: 'Views', value: '${data.records.fold<int>(0, (sum, item) => sum + item.views)}', icon: Icons.visibility_rounded, color: Colors.blue)),
        ],
      ),
      const SizedBox(height: 20),
      SectionCard(title: 'Views Over Time', child: SimpleLineChart(points: data.viewsOverTime)),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Recent Activity',
        child: Column(
          children: data.activities.map((activity) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${activity.action} | ${activity.target}'),
              subtitle: Text('${activity.user} | ${activity.time}\n${activity.details}'),
              isThreeLine: true,
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _decreeRecords(BuildContext context, DecreeUploadDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: FilledButton.icon(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Upload New Decree'),
              content: const Text('This generated Flutter version includes the upload flow entry point and form boundary.'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
              ],
            ),
          ),
          icon: const Icon(Icons.upload_file_rounded),
          label: const Text('Upload New Decree'),
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Decree Records',
        child: DataTable(
          columns: const [
            DataColumn(label: Text('No.')),
            DataColumn(label: Text('Title')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Status')),
          ],
          rows: data.records.map((record) {
            return DataRow(
              cells: [
                DataCell(Text('${record.number}')),
                DataCell(Text(record.title)),
                DataCell(Text(record.category)),
                DataCell(Text(record.status.name)),
              ],
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _decreeReports(BuildContext context, DecreeUploadDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      SectionCard(
        title: 'Most Viewed',
        child: Column(
          children: data.mostViewedLabels.map((metric) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(iconFromName(metric.iconName), color: colorFromHex(metric.accentHex)),
              title: Text(metric.label),
              trailing: Text(metric.value),
            );
          }).toList(),
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Category Breakdown',
        child: Column(
          children: data.categoryBreakdown.map((category) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${category.label} | ${category.percentage}%'),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: category.percentage / 100,
                    color: colorFromHex(category.colorHex),
                    backgroundColor: colorFromHex(category.colorHex).withOpacity(0.12),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _inspectionOverview(BuildContext context, InspectionDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(width: 240, child: MetricCard(label: 'Provinces', value: '${data.provinces.length}', icon: Icons.map_rounded, color: AppTheme.primary)),
          SizedBox(width: 240, child: MetricCard(label: 'Assignments', value: '${data.assignments.length}', icon: Icons.assignment_rounded, color: Colors.blue)),
          SizedBox(width: 240, child: MetricCard(label: 'Exam Results', value: '${data.examResults.length}', icon: Icons.school_rounded, color: AppTheme.gold)),
        ],
      ),
      const SizedBox(height: 20),
      SectionCard(
        title: 'Province Implementation',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: data.provinces.map((province) {
            return SizedBox(
              width: 240,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(province.name, style: Theme.of(context).textTheme.titleMedium),
                      Text(province.localName, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: province.implementation / 100,
                        color: colorFromHex(province.colorHex),
                        backgroundColor: colorFromHex(province.colorHex).withOpacity(0.12),
                      ),
                      const SizedBox(height: 8),
                      Text('${province.implementation}% | ${province.activeInspections} active inspections'),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _formsPanel(BuildContext context, InspectionDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      SectionCard(
        title: 'Inspection Form Builder',
        subtitle: 'Reusable field types converted from the inspection dashboard tooling.',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: data.formFields.map((field) => Chip(label: Text(field))).toList(),
        ),
      ),
    ],
  );
}

Widget _assignmentsPanel(BuildContext context, InspectionDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      SectionCard(
        title: 'Assignments',
        child: Column(
          children: data.assignments.map((assignment) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(assignment.inspectorAvatar)),
              title: Text('${assignment.inspector} | ${assignment.decree}'),
              subtitle: Text('${assignment.province} | ${assignment.deadline}\n${assignment.notes}'),
              isThreeLine: true,
              trailing: Text('${assignment.progress}%'),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _examPanel(BuildContext context, InspectionDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      SectionCard(
        title: 'Inspector Exam Results',
        child: Column(
          children: data.examResults.map((result) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${result.inspector} | ${result.exam}'),
              subtitle: Text('${result.date} | ${result.decree} | ${result.duration}'),
              trailing: Text('${result.score}%'),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _inspectionReports(BuildContext context, InspectionDashboardData data) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      SectionCard(
        title: 'Decree Implementation',
        child: Column(
          children: data.decreeImplementation.map((metric) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(iconFromName(metric.iconName), color: colorFromHex(metric.accentHex)),
              title: Text(metric.label),
              trailing: Text(metric.value),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

Widget _settingsPanel(BuildContext context) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: const [
      SectionCard(
        title: 'Settings',
        child: Text('This generated Flutter project preserves the settings surface and leaves room for backend wiring and team-specific controls.'),
      ),
    ],
  );
}

Widget _helpPanel(BuildContext context, String title, String message) {
  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      SectionCard(
        title: 'Help',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
      ),
    ],
  );
}
