import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/report_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReportProvider>(
      builder: (context, provider, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE8ECF3)),
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xFFDBEAFE),
                    child: Icon(
                      Icons.person_rounded,
                      size: 46,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Pengguna FixTrack',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Pengelola laporan perbaikan',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _ProfileSection(
              title: 'Ringkasan data',
              children: [
                _ProfileTile(
                  icon: Icons.assignment_outlined,
                  title: 'Total laporan',
                  trailing: '${provider.totalReports}',
                ),
                _ProfileTile(
                  icon: Icons.task_alt_rounded,
                  title: 'Laporan selesai',
                  trailing: '${provider.completedCount}',
                ),
                _ProfileTile(
                  icon: Icons.pending_actions_rounded,
                  title: 'Belum selesai',
                  trailing:
                      '${provider.pendingCount + provider.inProgressCount}',
                  showDivider: false,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _ProfileSection(
              title: 'Aplikasi',
              children: [
                const _ProfileTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Versi aplikasi',
                  trailing: '1.0.0',
                ),
                _ProfileTile(
                  icon: Icons.delete_sweep_outlined,
                  title: 'Hapus seluruh data',
                  trailingIcon: Icons.chevron_right_rounded,
                  textColor: Colors.red,
                  showDivider: false,
                  onTap: provider.totalReports == 0
                      ? null
                      : () => _confirmDeleteAll(context),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Semua laporan tersimpan secara lokal pada perangkat menggunakan SQLite.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus seluruh data?'),
          content: const Text(
            'Semua laporan akan dihapus permanen dari perangkat ini.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus Semua'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    final success = await context.read<ReportProvider>().deleteAllReports();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Seluruh laporan berhasil dihapus.'
              : 'Gagal menghapus data.',
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 9),
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8ECF3)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.trailingIcon,
    this.textColor,
    this.showDivider = true,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final IconData? trailingIcon;
  final Color? textColor;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = textColor ?? const Color(0xFF0F172A);
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 2),
          onTap: onTap,
          enabled: onTap != null || trailing != null,
          leading: Icon(icon, color: textColor ?? const Color(0xFF2563EB)),
          title: Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
          trailing: trailing != null
              ? Text(
                  trailing!,
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontWeight: FontWeight.w800,
                  ),
                )
              : Icon(trailingIcon, color: textColor ?? const Color(0xFF64748B)),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
