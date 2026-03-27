import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class DecreesScreen extends StatefulWidget {
  const DecreesScreen({super.key});

  @override
  State<DecreesScreen> createState() => _DecreesScreenState();
}

class _DecreesScreenState extends State<DecreesScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final categories = <String>{
      'All',
      ...controller.decrees.map((decree) => decree.category),
    }.toList();
    final decrees = _filter == 'All'
        ? controller.decrees
        : controller.decrees.where((decree) => decree.category == _filter).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Decrees', style: Theme.of(context).textTheme.headlineMedium),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _filter == category,
                      onSelected: (_) => setState(() => _filter = category),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: decrees.length,
                itemBuilder: (context, index) {
                  final decree = decrees[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DecreeCard(
                      decree: decree,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.decreeDetail,
                        arguments: decree.id,
                      ),
                      onToggleBookmark: () => controller.toggleDecreeBookmark(decree.id),
                    ),
                  );
                },
              ),
            ),
            const AppBottomNav(currentRoute: AppRoutes.decrees),
          ],
        ),
      ),
    );
  }
}

class DecreeDetailScreen extends StatelessWidget {
  const DecreeDetailScreen({
    super.key,
    required this.decreeId,
  });

  final String decreeId;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final decree = controller.decreeById(decreeId);
    if (decree == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.description_outlined,
          title: 'Decree not found',
          message: 'The selected decree is not available in the generated Flutter data set.',
        ),
      );
    }

    final related = controller.decrees
        .where((item) => item.id != decree.id && item.category == decree.category)
        .take(3)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Decree #${decree.number}'),
        actions: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share link copied.')),
            ),
            icon: const Icon(Icons.share_rounded),
          ),
          IconButton(
            onPressed: () => controller.toggleDecreeBookmark(decree.id),
            icon: Icon(
              decree.bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: decree.bookmarked ? AppTheme.gold : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  SectionCard(
                    title: decree.title,
                    subtitle: '${decree.date} | ${decree.category} | ${decree.version}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: decree.content.map((block) {
                        switch (block.type) {
                          case 'section-header':
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                block.text,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppTheme.primary,
                                    ),
                              ),
                            );
                          case 'quran-verse':
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(block.text, style: Theme.of(context).textTheme.bodyMedium),
                                  if (block.reference != null) ...[
                                    const SizedBox(height: 8),
                                    Text(block.reference!, style: Theme.of(context).textTheme.bodySmall),
                                  ],
                                ],
                              ),
                            );
                          default:
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(block.text, style: Theme.of(context).textTheme.bodyMedium),
                            );
                        }
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'PDF Attachment',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(child: Icon(Icons.picture_as_pdf_rounded)),
                      title: Text('Decree_No_${decree.number}_Full.pdf'),
                      subtitle: const Text('2.4 MB'),
                      trailing: FilledButton.tonal(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Download started.')),
                        ),
                        child: const Text('Download'),
                      ),
                    ),
                  ),
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Related Decrees',
                      child: Column(
                        children: related.map((item) {
                          return _DecreeCard(
                            decree: item,
                            onTap: () => Navigator.of(context).pushReplacementNamed(
                              AppRoutes.decreeDetail,
                              arguments: item.id,
                            ),
                            onToggleBookmark: () => controller.toggleDecreeBookmark(item.id),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Share link copied.')),
                        ),
                        icon: const Icon(Icons.share_rounded),
                        label: const Text('Share'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed(
                          AppRoutes.exams,
                        ),
                        icon: const Icon(Icons.school_rounded),
                        label: const Text('Take Exam'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecreeCard extends StatelessWidget {
  const _DecreeCard({
    required this.decree,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final Decree decree;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE7ECE7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: 'No. ${decree.number}',
                  foreground: Colors.white,
                  background: AppTheme.primary,
                ),
                const Spacer(),
                IconButton(
                  onPressed: onToggleBookmark,
                  icon: Icon(
                    decree.bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: decree.bookmarked ? AppTheme.gold : const Color(0xFF90A090),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(decree.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(decree.preview, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Text(
              '${decree.category} | ${decree.date}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
