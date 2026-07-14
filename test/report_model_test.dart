import 'package:fixtrack_flutter_crud/models/report_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ReportModel dapat dikonversi ke Map dan dikembalikan', () {
    final now = DateTime(2026, 7, 13, 10, 30);
    final report = ReportModel(
      id: 1,
      title: 'Lampu rusak',
      category: 'Fasilitas',
      description: 'Lampu ruang rapat tidak menyala.',
      location: 'Gedung A',
      priority: ReportPriority.high,
      status: ReportStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    final restored = ReportModel.fromMap(report.toMap());

    expect(restored.id, 1);
    expect(restored.title, 'Lampu rusak');
    expect(restored.priority, ReportPriority.high);
    expect(restored.createdAt, now);
  });
}
