import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final name = controller.user?.name ?? controller.profile.name;
    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .take(2)
        .join()
        .toUpperCase();

    final recentDecrees = controller.decrees.take(4).toList();
    final upcomingExams = controller.upcomingExams.take(3).toList();
    final latestCertificates = controller.certificates.take(3).toList();
    final searchQuery = _searchController.text.toLowerCase();
    final suggestions = controller.searchSuggestions
        .where((suggestion) => suggestion.text.toLowerCase().contains(searchQuery))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F4),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppTheme.gold,
                              child: Text(
                                initials,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppTheme.primary,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.white70,
                                        ),
                                  ),
                                  Text(
                                    name,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: Colors.white,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
                              icon: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Icon(Icons.notifications_none_rounded, color: Colors.white),
                                  if (controller.unreadNotificationCount > 0)
                                    Positioned(
                                      top: -2,
                                      right: -2,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          '${controller.unreadNotificationCount}',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SearchField(
                          controller: _searchController,
                          hintText: 'Search decrees, exams, certificates...',
                          onChanged: (_) => setState(() {}),
                        ),
                        if (_searchController.text.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: suggestions
                                .map(
                                  (suggestion) => ActionChip(
                                    label: Text('${suggestion.text} | ${suggestion.type}'),
                                    onPressed: () => _searchController.text = suggestion.text,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.08,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: controller.quickStats.map((metric) {
                      return MetricCard(
                        label: metric.label,
                        value: metric.value,
                        icon: iconFromName(metric.iconName),
                        color: colorFromHex(metric.accentHex),
                        onTap: metric.route == null
                            ? null
                            : () => Navigator.of(context).pushNamed(metric.route!),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: 'Recent Decrees',
                    subtitle: 'Continue reading the most viewed public rulings.',
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.decrees),
                      child: const Text('View all'),
                    ),
                    child: Column(
                      children: recentDecrees.map((decree) {
                        return _HomeListTile(
                          title: decree.title,
                          subtitle: 'Decree #${decree.number} | ${decree.date}',
                          leadingIcon: Icons.description_rounded,
                          accent: AppTheme.primary,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.decreeDetail,
                            arguments: decree.id,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: 'Recommended for You',
                    subtitle: 'Derived from your reading and exam activity.',
                    child: Column(
                      children: controller.recommendedDecrees.map((decree) {
                        return _HomeListTile(
                          title: decree.title,
                          subtitle: 'Decree #${decree.number} | ${decree.category}',
                          leadingIcon: Icons.auto_awesome_rounded,
                          accent: AppTheme.gold,
                          trailing: Text(
                            decree.bookmarked ? 'Bookmarked' : 'Recommended',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.decreeDetail,
                            arguments: decree.id,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: 'Your Progress',
                    subtitle: 'Monthly reading and exam completion trend.',
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        SimpleLineChart(points: controller.homeProgress),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            _LegendDot(label: 'Decrees Read', color: AppTheme.primary),
                            SizedBox(width: 16),
                            _LegendDot(label: 'Exams Passed', color: AppTheme.gold),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: 'Upcoming Exams',
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.exams),
                      child: const Text('View all'),
                    ),
                    child: Column(
                      children: upcomingExams.map((exam) {
                        final isRegistered = controller.registeredExamIds.contains(exam.id);
                        return _HomeListTile(
                          title: exam.title,
                          subtitle: '${exam.availableDate} | ${exam.durationLabel}',
                          leadingIcon: Icons.school_rounded,
                          accent: Colors.blue,
                          trailing: isRegistered
                              ? StatusBadge(
                                  label: 'Registered',
                                  foreground: Colors.green.shade700,
                                  background: Colors.green.shade50,
                                )
                              : TextButton(
                                  onPressed: () {
                                    controller.registerExam(exam.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Registered for ${exam.title}.'),
                                      ),
                                    );
                                  },
                                  child: const Text('Register'),
                                ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: 'Latest Certificates',
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.certificates),
                      child: const Text('View all'),
                    ),
                    child: Column(
                      children: latestCertificates.map((certificate) {
                        return _HomeListTile(
                          title: certificate.decreeTitle,
                          subtitle: '${certificate.dateEarned} | ${certificate.score}%',
                          leadingIcon: Icons.workspace_premium_rounded,
                          accent: AppTheme.gold,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.certificateDetail,
                            arguments: certificate.id,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const AppBottomNav(currentRoute: AppRoutes.home),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _HomeListTile extends StatelessWidget {
  const _HomeListTile({
    required this.title,
    required this.subtitle,
    required this.leadingIcon,
    required this.accent,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData leadingIcon;
  final Color accent;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FBF9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8EDE8)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(leadingIcon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              trailing ?? const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
