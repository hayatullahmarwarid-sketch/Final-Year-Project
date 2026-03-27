import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final profile = controller.profile;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundImage: NetworkImage(profile.avatarUrl),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profile.name,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          profile.roleLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${profile.location} | Member since ${profile.memberSince}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text('Edit Profile'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white24),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.15,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      MetricCard(
                        label: 'Certificates',
                        value: '${profile.certificates}',
                        icon: Icons.workspace_premium_rounded,
                        color: AppTheme.gold,
                      ),
                      MetricCard(
                        label: 'Exams Taken',
                        value: '${profile.examsTaken}',
                        icon: Icons.fact_check_rounded,
                        color: Colors.blue,
                      ),
                      MetricCard(
                        label: 'Pass Rate',
                        value: '${profile.passRate}%',
                        icon: Icons.trending_up_rounded,
                        color: AppTheme.primary,
                      ),
                      MetricCard(
                        label: 'Bookmarks',
                        value: '${profile.bookmarks}',
                        icon: Icons.bookmark_rounded,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: 'Account',
                    child: Column(
                      children: [
                        _ProfileActionRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Personal Information',
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
                        ),
                        _ProfileActionRow(
                          icon: Icons.notifications_outlined,
                          label: 'Notification Settings',
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.notificationSettings),
                        ),
                        _ProfileActionRow(
                          icon: Icons.translate_rounded,
                          label: 'Language',
                          subtitle: controller.selectedLanguage.toUpperCase(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Activity',
                    child: Column(
                      children: [
                        _ProfileActionRow(
                          icon: Icons.workspace_premium_outlined,
                          label: 'My Certificates',
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.certificates),
                        ),
                        _ProfileActionRow(
                          icon: Icons.quiz_outlined,
                          label: 'Exam History',
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.exams),
                        ),
                        _ProfileActionRow(
                          icon: Icons.menu_book_outlined,
                          label: 'Bookmarked Decrees',
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.decrees),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () {
                      controller.logout();
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.login,
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
            const AppBottomNav(currentRoute: AppRoutes.profile),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _districtController;
  late String _province;
  late String _district;
  late String _gender;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppController>().profile;
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
    _districtController = TextEditingController(text: profile.district);
    _province = profile.province;
    _district = profile.district;
    _gender = profile.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AppController>();
    final profile = controller.profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundImage: NetworkImage(profile.avatarUrl),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Full Name'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _province,
            items: const [
              DropdownMenuItem(value: 'Kabul', child: Text('Kabul')),
              DropdownMenuItem(value: 'Kandahar', child: Text('Kandahar')),
              DropdownMenuItem(value: 'Herat', child: Text('Herat')),
              DropdownMenuItem(value: 'Balkh', child: Text('Balkh')),
            ],
            onChanged: (value) => setState(() => _province = value ?? _province),
            decoration: const InputDecoration(labelText: 'Province'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _districtController,
            onChanged: (value) => _district = value,
            decoration: const InputDecoration(labelText: 'District'),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: ['male', 'female'].map((gender) {
              return ChoiceChip(
                label: Text(gender.toUpperCase()),
                selected: _gender == gender,
                onSelected: (_) => setState(() => _gender = gender),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              controller.updateProfile(
                profile.copyWith(
                  name: _nameController.text.trim(),
                  phone: _phoneController.text.trim(),
                  email: _emailController.text.trim(),
                  province: _province,
                  district: _districtController.text.trim(),
                  gender: _gender,
                ),
              );
              Navigator.of(context).pop();
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primary.withOpacity(0.08),
              child: Icon(icon, size: 18, color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleMedium),
                  if (subtitle != null)
                    Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
