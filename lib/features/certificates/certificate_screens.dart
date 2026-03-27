import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({super.key});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final certificates = controller.certificates.where((certificate) {
      switch (_filter) {
        case 'advanced':
          return certificate.level == CertificateLevel.advanced;
        case 'intermediate':
          return certificate.level == CertificateLevel.intermediate;
        case 'basic':
          return certificate.level == CertificateLevel.basic;
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Certificates', style: Theme.of(context).textTheme.headlineMedium),
              ),
            ),
            Wrap(
              spacing: 8,
              children: const [
                ('all', 'All'),
                ('advanced', 'Advanced'),
                ('intermediate', 'Intermediate'),
                ('basic', 'Basic'),
              ].map((chip) {
                return ChoiceChip(
                  label: Text(chip.$2),
                  selected: _filter == chip.$1,
                  onSelected: (_) => setState(() => _filter = chip.$1),
                );
              }).toList(),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                itemCount: certificates.length,
                itemBuilder: (context, index) {
                  final certificate = certificates[index];
                  return _CertificateCard(
                    certificate: certificate,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.certificateDetail,
                      arguments: certificate.id,
                    ),
                  );
                },
              ),
            ),
            const AppBottomNav(currentRoute: AppRoutes.certificates),
          ],
        ),
      ),
    );
  }
}

class CertificateDetailScreen extends StatelessWidget {
  const CertificateDetailScreen({
    super.key,
    required this.certificateId,
  });

  final String certificateId;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final certificate = controller.certificateById(certificateId);
    if (certificate == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.workspace_premium_outlined,
          title: 'Certificate not found',
          message: 'The requested certificate is not available in the generated data.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Certificate')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 72,
                  color: _levelColor(certificate.level),
                ),
                const SizedBox(height: 16),
                Text(
                  'Certificate of Completion',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.primary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text('Awarded to ${certificate.holderName}', textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  certificate.decreeTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                StatusBadge(
                  label: _levelLabel(certificate.level),
                  foreground: _levelColor(certificate.level),
                  background: _levelColor(certificate.level).withOpacity(0.12),
                ),
                const SizedBox(height: 16),
                Text('Score: ${certificate.score}%'),
                Text('Issued: ${certificate.dateEarned}'),
                Text('Certificate ID: ${certificate.certificateId}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Verification',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hijri date: ${certificate.hijriDate}'),
                const SizedBox(height: 8),
                Text('Decree #: ${certificate.decreeNumber}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Certificate download started.')),
            ),
            icon: const Icon(Icons.download_rounded),
            label: const Text('Download PDF'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.certificateVerify,
              arguments: certificate.certificateId,
            ),
            icon: const Icon(Icons.verified_rounded),
            label: const Text('Verify Certificate'),
          ),
        ],
      ),
    );
  }
}

class CertificateVerifyScreen extends StatefulWidget {
  const CertificateVerifyScreen({
    super.key,
    this.prefilledCertificateId,
  });

  final String? prefilledCertificateId;

  @override
  State<CertificateVerifyScreen> createState() => _CertificateVerifyScreenState();
}

class _CertificateVerifyScreenState extends State<CertificateVerifyScreen> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.prefilledCertificateId ?? '');
  int _tab = 0;
  bool _loading = false;
  CertificateRecord? _result;
  bool _checked = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() {
      _loading = true;
      _checked = true;
    });
    final result = await context.read<AppController>().verifyCertificate(_controller.text.trim());
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Certificate')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Enter ID'), icon: Icon(Icons.keyboard_rounded)),
              ButtonSegment(value: 1, label: Text('Scan QR'), icon: Icon(Icons.qr_code_scanner_rounded)),
            ],
            selected: {_tab},
            onSelectionChanged: (selection) => setState(() => _tab = selection.first),
          ),
          const SizedBox(height: 20),
          if (_tab == 0)
            Column(
              children: [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    labelText: 'Certificate ID',
                    hintText: 'SHD-042-0001-2026',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loading ? null : _verify,
                  child: Text(_loading ? 'Verifying...' : 'Verify'),
                ),
              ],
            )
          else
            const SectionCard(
              child: Column(
                children: [
                  Icon(Icons.qr_code_scanner_rounded, size: 84, color: AppTheme.primary),
                  SizedBox(height: 16),
                  Text('QR scanner placeholder'),
                  SizedBox(height: 8),
                  Text('Connect a scanner package if you want live QR capture.'),
                ],
              ),
            ),
          const SizedBox(height: 20),
          if (_checked && !_loading)
            _result == null
                ? const EmptyState(
                    icon: Icons.gpp_bad_rounded,
                    title: 'Certificate not found',
                    message: 'No record matched the entered identifier.',
                  )
                : SectionCard(
                    title: 'Certificate Verified',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_result!.holderName, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(_result!.decreeTitle),
                        const SizedBox(height: 8),
                        Text('Score: ${_result!.score}%'),
                        Text('Issued: ${_result!.dateEarned}'),
                      ],
                    ),
                  ),
        ],
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.certificate,
    required this.onTap,
  });

  final CertificateRecord certificate;
  final VoidCallback onTap;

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
            Icon(Icons.workspace_premium_rounded, color: _levelColor(certificate.level), size: 42),
            const SizedBox(height: 16),
            Text(
              certificate.decreeTitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            StatusBadge(
              label: _levelLabel(certificate.level),
              foreground: _levelColor(certificate.level),
              background: _levelColor(certificate.level).withOpacity(0.12),
            ),
            const SizedBox(height: 12),
            Text('${certificate.dateEarned} | ${certificate.score}%',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

Color _levelColor(CertificateLevel level) {
  switch (level) {
    case CertificateLevel.basic:
      return Colors.blue;
    case CertificateLevel.intermediate:
      return AppTheme.primary;
    case CertificateLevel.advanced:
      return AppTheme.gold;
  }
}

String _levelLabel(CertificateLevel level) {
  switch (level) {
    case CertificateLevel.basic:
      return 'Basic';
    case CertificateLevel.intermediate:
      return 'Intermediate';
    case CertificateLevel.advanced:
      return 'Advanced';
  }
}
