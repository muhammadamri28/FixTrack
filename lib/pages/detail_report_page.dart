import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/report_model.dart';
import '../providers/report_provider.dart';
import '../widgets/status_chip.dart';
import 'add_report_page.dart';

class DetailReportPage extends StatelessWidget {
  const DetailReportPage({
    super.key,
    required this.reportId,
  });

  final int reportId;

  @override
  Widget build(BuildContext context) {
    return Consumer<ReportProvider>(
      builder: (context, provider, _) {
        final report = provider.findById(reportId);
        if (report == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Laporan')),
            body: const Center(child: Text('Laporan tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Detail Laporan',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => _editReport(context, report),
                icon: const Icon(Icons.edit_outlined),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') _deleteReport(context, report);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Hapus laporan'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
            children: [
              _PhotoHeader(report: report),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      report.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  StatusChip(status: report.status),
                ],
              ),
              const SizedBox(height: 18),
              _InfoCard(
                children: [
                  _InfoRow(
                    icon: Icons.category_outlined,
                    label: 'Kategori',
                    value: report.category,
                  ),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: report.location,
                  ),
                  _InfoRow(
                    icon: Icons.flag_outlined,
                    label: 'Prioritas',
                    value: report.priority,
                  ),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Dibuat',
                    value: DateFormat('dd MMMM yyyy, HH:mm', 'id_ID')
                        .format(report.createdAt),
                  ),
                  _InfoRow(
                    icon: Icons.update_rounded,
                    label: 'Diperbarui',
                    value: DateFormat('dd MMMM yyyy, HH:mm', 'id_ID')
                        .format(report.updatedAt),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SectionCard(
                title: 'Deskripsi',
                child: Text(
                  report.description,
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    height: 1.6,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _SectionCard(
                title: 'Perbarui status',
                child: Column(
                  children: ReportStatus.values.map((status) {
                    final isSelected = report.status == status;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        leading: Radio<String>(
                          value: status,
                          groupValue: report.status,
                          onChanged: (value) {
                            if (value != null) {
                              provider.updateStatus(report.id!, value);
                            }
                          },
                        ),
                        title: Text(
                          status,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                        onTap: isSelected
                            ? null
                            : () => provider.updateStatus(report.id!, status),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editReport(BuildContext context, ReportModel report) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddReportPage(report: report)),
    );
  }

  Future<void> _deleteReport(
    BuildContext context,
    ReportModel report,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus laporan?'),
          content: const Text(
            'Data yang sudah dihapus tidak dapat dikembalikan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    final success = await context.read<ReportProvider>().deleteReport(report.id!);
    if (!context.mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dihapus.')),
      );
    }
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.report});

  final ReportModel report;

  @override
  Widget build(BuildContext context) {
    final path = report.photoPath;
    final hasPhoto = path != null && File(path).existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        width: double.infinity,
        height: 230,
        child: hasPhoto
            ? Image.file(File(path), fit: BoxFit.cover)
            : Container(
                color: const Color(0xFFEFF6FF),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.home_repair_service_rounded,
                      size: 64,
                      color: Color(0xFF2563EB),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Tidak ada foto',
                      style: TextStyle(
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8ECF3)),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: const Color(0xFF2563EB)),
              const SizedBox(width: 12),
              SizedBox(
                width: 88,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
