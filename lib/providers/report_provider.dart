import 'dart:io';

import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/report_model.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;
  List<ReportModel> _reports = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ReportModel> get reports => List.unmodifiable(_reports);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalReports => _reports.length;
  int get pendingCount =>
      _reports.where((report) => report.status == ReportStatus.pending).length;
  int get inProgressCount => _reports
      .where((report) => report.status == ReportStatus.inProgress)
      .length;
  int get completedCount =>
      _reports.where((report) => report.status == ReportStatus.completed).length;

  List<ReportModel> get recentReports => _reports.take(5).toList();

  ReportModel? findById(int id) {
    for (final report in _reports) {
      if (report.id == id) return report;
    }
    return null;
  }

  Future<void> loadReports() async {
    _setLoading(true);
    try {
      _reports = await _databaseHelper.getReports();
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Gagal memuat laporan: $error';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addReport(ReportModel report) async {
    try {
      final id = await _databaseHelper.insertReport(report);
      _reports.insert(0, report.copyWith(id: id));
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Gagal menambahkan laporan: $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateReport(ReportModel report) async {
    try {
      final existingReport = report.id == null ? null : findById(report.id!);
      final affectedRows = await _databaseHelper.updateReport(report);
      if (affectedRows == 0) return false;

      final index = _reports.indexWhere((item) => item.id == report.id);
      if (index >= 0) {
        _reports[index] = report;
        _sortReports();
      } else {
        await loadReports();
      }
      if (existingReport?.photoPath != report.photoPath) {
        await _deletePhotoIfExists(existingReport?.photoPath);
      }
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Gagal memperbarui laporan: $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStatus(int id, String status) async {
    final report = findById(id);
    if (report == null) return false;
    return updateReport(
      report.copyWith(status: status, updatedAt: DateTime.now()),
    );
  }

  Future<bool> deleteReport(int id) async {
    try {
      final affectedRows = await _databaseHelper.deleteReport(id);
      if (affectedRows == 0) return false;
      final deletedReport = findById(id);
      _reports.removeWhere((report) => report.id == id);
      await _deletePhotoIfExists(deletedReport?.photoPath);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Gagal menghapus laporan: $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAllReports() async {
    try {
      final photoPaths = _reports.map((report) => report.photoPath).toList();
      await _databaseHelper.deleteAllReports();
      _reports.clear();
      for (final photoPath in photoPaths) {
        await _deletePhotoIfExists(photoPath);
      }
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Gagal menghapus seluruh laporan: $error';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _deletePhotoIfExists(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) return;
    try {
      final file = File(photoPath);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Kegagalan menghapus file tidak boleh membatalkan perubahan data SQLite.
    }
  }

  void _sortReports() {
    _reports.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
