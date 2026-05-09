import 'dart:io';

import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  MODELS
// ─────────────────────────────────────────────────────────────────────────────

class Employee {
  final String id;
  final String name;
  final String department;

  const Employee({
    required this.id,
    required this.name,
    required this.department,
  });
}

class AttendanceRecord {
  final String employeeId;
  final String date;      // e.g. "2025-05-09"
  final String checkIn;   // e.g. "08:02" — empty string if absent
  final String checkOut;  // e.g. "17:05" — empty string if absent
  final AttendanceStatus status;

  const AttendanceRecord({
    required this.employeeId,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
  });
}

enum AttendanceStatus { present, late, absent }

extension AttendanceStatusLabel on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.absent:
        return 'Absent';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  IN-MEMORY DUMMY DATA
// ─────────────────────────────────────────────────────────────────────────────

final List<Employee> kEmployees = [
  const Employee(id: 'EMP001', name: 'Sara Ahmed',      department: 'Engineering'),
  const Employee(id: 'EMP002', name: 'Mohamed Hassan',  department: 'HR'),
  const Employee(id: 'EMP003', name: 'Layla Ibrahim',   department: 'Finance'),
  const Employee(id: 'EMP004', name: 'Omar Khalid',     department: 'Marketing'),
  const Employee(id: 'EMP005', name: 'Nour Elsayed',    department: 'Engineering'),
  const Employee(id: 'EMP006', name: 'Karim Mansour',   department: 'Operations'),
  const Employee(id: 'EMP007', name: 'Dina Fawzy',      department: 'IT Support'),
  const Employee(id: 'EMP008', name: 'Tarek Nabil',     department: 'Finance'),
];

final List<AttendanceRecord> kAttendanceRecords = [
  // ── 2025-05-09 ────────────────────────────────────────────
  const AttendanceRecord(employeeId: 'EMP001', date: '2025-05-09', checkIn: '08:02', checkOut: '17:05', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP002', date: '2025-05-09', checkIn: '09:45', checkOut: '18:00', status: AttendanceStatus.late),
  const AttendanceRecord(employeeId: 'EMP003', date: '2025-05-09', checkIn: '07:58', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP004', date: '2025-05-09', checkIn: '',      checkOut: '',      status: AttendanceStatus.absent),
  const AttendanceRecord(employeeId: 'EMP005', date: '2025-05-09', checkIn: '08:10', checkOut: '17:30', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP006', date: '2025-05-09', checkIn: '10:12', checkOut: '19:00', status: AttendanceStatus.late),
  const AttendanceRecord(employeeId: 'EMP007', date: '2025-05-09', checkIn: '08:00', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP008', date: '2025-05-09', checkIn: '',      checkOut: '',      status: AttendanceStatus.absent),
  // ── 2025-05-08 ────────────────────────────────────────────
  const AttendanceRecord(employeeId: 'EMP001', date: '2025-05-08', checkIn: '07:55', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP002', date: '2025-05-08', checkIn: '08:30', checkOut: '17:30', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP003', date: '2025-05-08', checkIn: '09:50', checkOut: '18:00', status: AttendanceStatus.late),
  const AttendanceRecord(employeeId: 'EMP004', date: '2025-05-08', checkIn: '08:00', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP005', date: '2025-05-08', checkIn: '',      checkOut: '',      status: AttendanceStatus.absent),
  const AttendanceRecord(employeeId: 'EMP006', date: '2025-05-08', checkIn: '08:15', checkOut: '17:15', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP007', date: '2025-05-08', checkIn: '08:05', checkOut: '17:05', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP008', date: '2025-05-08', checkIn: '10:30', checkOut: '19:30', status: AttendanceStatus.late),
  // ── 2025-05-07 ────────────────────────────────────────────
  const AttendanceRecord(employeeId: 'EMP001', date: '2025-05-07', checkIn: '08:00', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP002', date: '2025-05-07', checkIn: '10:05', checkOut: '18:30', status: AttendanceStatus.late),
  const AttendanceRecord(employeeId: 'EMP003', date: '2025-05-07', checkIn: '08:00', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP004', date: '2025-05-07', checkIn: '',      checkOut: '',      status: AttendanceStatus.absent),
  const AttendanceRecord(employeeId: 'EMP005', date: '2025-05-07', checkIn: '08:20', checkOut: '17:20', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP006', date: '2025-05-07', checkIn: '08:00', checkOut: '17:00', status: AttendanceStatus.present),
  const AttendanceRecord(employeeId: 'EMP007', date: '2025-05-07', checkIn: '09:35', checkOut: '18:00', status: AttendanceStatus.late),
  const AttendanceRecord(employeeId: 'EMP008', date: '2025-05-07', checkIn: '08:00', checkOut: '17:00', status: AttendanceStatus.present),
];

// ─────────────────────────────────────────────────────────────────────────────
//  COLORS & THEME CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────

const Color _kPrimary      = Color(0xFF1565C0);
const Color _kPrimaryDark  = Color(0xFF0D47A1);
const Color _kBg           = Color(0xFFF3F4F6);
const Color _kSurface      = Colors.white;
const Color _kBorder       = Color(0xFFE5E7EB);
const Color _kTextPrimary  = Color(0xFF111827);
const Color _kTextMuted    = Color(0xFF6B7280);
const Color _kHeaderBg     = Color(0xFFF9FAFB);

// Status colors
const Color _kPresentBg    = Color(0xFFECFDF5);
const Color _kPresentFg    = Color(0xFF065F46);
const Color _kLateBg       = Color(0xFFFFFBEB);
const Color _kLateFg       = Color(0xFF92400E);
const Color _kAbsentBg     = Color(0xFFFEF2F2);
const Color _kAbsentFg     = Color(0xFF991B1B);

// ─────────────────────────────────────────────────────────────────────────────
//  ATTENDANCE RECORDS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isExporting = false;

  // ── Helpers ───────────────────────────────────────────────────────────────

  Employee? _getEmployee(String id) {
    try {
      return kEmployees.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Returns filtered records based on the search query.
  List<AttendanceRecord> get _filteredRecords {
    final q = _searchQuery.trim().toUpperCase();
    if (q.isEmpty) return kAttendanceRecords;
    return kAttendanceRecords
        .where((r) => r.employeeId.toUpperCase().contains(q))
        .toList();
  }

  // ── Excel Export ──────────────────────────────────────────────────────────

  Future<void> _exportToExcel() async {
    setState(() => _isExporting = true);

    try {
      final records = _filteredRecords;
      final excel = Excel.createExcel();
      final sheet = excel['Attendance Records'];

      // ── Style helpers ─────────────────────────────────────────────────────
      CellStyle headerStyle() => CellStyle(
            bold: true,
            backgroundColorHex: ExcelColor.fromHexString('FF1565C0'),
            fontColorHex: ExcelColor.fromHexString('FFFFFFFF'),
            horizontalAlign: HorizontalAlign.Center,
            verticalAlign: VerticalAlign.Center,
            fontSize: 11,
            fontFamily: getFontFamily(FontFamily.Arial),
          );

      CellStyle dataStyle({bool centered = false}) => CellStyle(
            horizontalAlign:
                centered ? HorizontalAlign.Center : HorizontalAlign.Left,
            verticalAlign: VerticalAlign.Center,
            fontSize: 10,
            fontFamily: getFontFamily(FontFamily.Arial),
          );

      CellStyle presentStyle() => CellStyle(
            fontColorHex: ExcelColor.fromHexString('FF065F46'),
            backgroundColorHex: ExcelColor.fromHexString('FFECFDF5'),
            bold: true,
            horizontalAlign: HorizontalAlign.Center,
            verticalAlign: VerticalAlign.Center,
            fontSize: 10,
            fontFamily: getFontFamily(FontFamily.Arial),
          );

      CellStyle lateStyle() => CellStyle(
            fontColorHex: ExcelColor.fromHexString('FF92400E'),
            backgroundColorHex: ExcelColor.fromHexString('FFFFFBEB'),
            bold: true,
            horizontalAlign: HorizontalAlign.Center,
            verticalAlign: VerticalAlign.Center,
            fontSize: 10,
            fontFamily: getFontFamily(FontFamily.Arial),
          );

      CellStyle absentStyle() => CellStyle(
            fontColorHex: ExcelColor.fromHexString('FF991B1B'),
            backgroundColorHex: ExcelColor.fromHexString('FFFEF2F2'),
            bold: true,
            horizontalAlign: HorizontalAlign.Center,
            verticalAlign: VerticalAlign.Center,
            fontSize: 10,
            fontFamily: getFontFamily(FontFamily.Arial),
          );

      // ── Title row ─────────────────────────────────────────────────────────
      final titleCell = sheet.cell(CellIndex.indexByString('A1'));
      titleCell.value = TextCellValue('AttendTrack — Attendance Records Report');
      titleCell.cellStyle = CellStyle(
        bold: true,
        fontSize: 13,
        fontColorHex: ExcelColor.fromHexString('FF0D47A1'),
        fontFamily: getFontFamily(FontFamily.Arial),
      );

      final exportCell = sheet.cell(CellIndex.indexByString('A2'));
      exportCell.value = TextCellValue(
        'Exported: ${DateTime.now().toString().substring(0, 16)}'
        '${_searchQuery.isNotEmpty ? '   |   Filtered by ID: ${_searchQuery.toUpperCase()}' : ''}',
      );
      exportCell.cellStyle = CellStyle(
        fontSize: 9,
        fontColorHex: ExcelColor.fromHexString('FF6B7280'),
        fontFamily: getFontFamily(FontFamily.Arial),
      );

      // ── Column headers (row 4) ────────────────────────────────────────────
      const headers = [
        '#',
        'Employee ID',
        'Employee Name',
        'Department',
        'Date',
        'Check-In',
        'Check-Out',
        'Status',
      ];

      for (var col = 0; col < headers.length; col++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 3),
        );
        cell.value = TextCellValue(headers[col]);
        cell.cellStyle = headerStyle();
      }

      // ── Data rows (starting row 5) ────────────────────────────────────────
      for (var i = 0; i < records.length; i++) {
        final rec = records[i];
        final emp = _getEmployee(rec.employeeId);
        final rowIndex = i + 4;

        void setCell(int col, String value, {CellStyle? style}) {
          final cell = sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
          );
          cell.value = TextCellValue(value);
          cell.cellStyle = style ?? dataStyle();
        }

        setCell(0, '${i + 1}', style: dataStyle(centered: true));
        setCell(1, rec.employeeId, style: dataStyle(centered: true));
        setCell(2, emp?.name ?? 'Unknown');
        setCell(3, emp?.department ?? '—');
        setCell(4, rec.date, style: dataStyle(centered: true));
        setCell(5, rec.checkIn.isEmpty ? '—' : rec.checkIn, style: dataStyle(centered: true));
        setCell(6, rec.checkOut.isEmpty ? '—' : rec.checkOut, style: dataStyle(centered: true));

        // Status cell with colour coding
        final statusCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowIndex),
        );
        statusCell.value = TextCellValue(rec.status.label);
        statusCell.cellStyle = switch (rec.status) {
          AttendanceStatus.present => presentStyle(),
          AttendanceStatus.late    => lateStyle(),
          AttendanceStatus.absent  => absentStyle(),
        };
      }

      // ── Summary rows ──────────────────────────────────────────────────────
      final summaryRow = records.length + 5;
      final presentCount = records.where((r) => r.status == AttendanceStatus.present).length;
      final lateCount    = records.where((r) => r.status == AttendanceStatus.late).length;
      final absentCount  = records.where((r) => r.status == AttendanceStatus.absent).length;

      void setSummary(int row, String label, String value) {
        final labelCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row),
        );
        labelCell.value = TextCellValue(label);
        labelCell.cellStyle = CellStyle(
          bold: true,
          fontSize: 10,
          fontFamily: getFontFamily(FontFamily.Arial),
        );

        final valueCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row),
        );
        valueCell.value = TextCellValue(value);
        valueCell.cellStyle = CellStyle(
          fontSize: 10,
          fontFamily: getFontFamily(FontFamily.Arial),
        );
      }

      setSummary(summaryRow,     'Total Records:', '${records.length}');
      setSummary(summaryRow + 1, 'Present:',       '$presentCount');
      setSummary(summaryRow + 2, 'Late:',          '$lateCount');
      setSummary(summaryRow + 3, 'Absent:',        '$absentCount');

      // ── Column widths ─────────────────────────────────────────────────────
      sheet.setColumnWidth(0, 6);   // #
      sheet.setColumnWidth(1, 14);  // Employee ID
      sheet.setColumnWidth(2, 22);  // Name
      sheet.setColumnWidth(3, 16);  // Department
      sheet.setColumnWidth(4, 14);  // Date
      sheet.setColumnWidth(5, 12);  // Check-In
      sheet.setColumnWidth(6, 12);  // Check-Out
      sheet.setColumnWidth(7, 12);  // Status

      // Remove the default empty Sheet1 that Excel creates
      excel.delete('Sheet1');

      // ── Save & Share ──────────────────────────────────────────────────────
      final bytes = excel.encode();
      if (bytes == null) throw Exception('Failed to encode Excel file');

      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/attendance_$timestamp.xlsx');
      await file.writeAsBytes(bytes);

      if (!mounted) return;

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')],
        subject: 'Attendance Records — AttendTrack',
      );
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Export failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFC62828) : _kPrimary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final records = _filteredRecords;

    return Scaffold(
      backgroundColor: _kBg,
      appBar: _buildAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTopBar(records),
          _buildSearchBar(),
          _buildSummaryChips(records),
          Expanded(child: _buildTable(records)),
        ],
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _kPrimaryDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      title: const Row(
        children: [
          Icon(Icons.calendar_month_rounded, size: 20),
          SizedBox(width: 10),
          Text(
            'Attendance Records',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _isExporting
              ? const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                )
              : TextButton.icon(
                  onPressed: _filteredRecords.isEmpty ? null : _exportToExcel,
                  icon: const Icon(
                    Icons.download_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Export Excel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  // ── Top bar: record count + date ──────────────────────────────────────────

  Widget _buildTopBar(List<AttendanceRecord> records) {
    return Container(
      color: _kPrimaryDark,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: [
          _InfoChip(
            icon: Icons.list_alt_rounded,
            label: '${records.length} record${records.length == 1 ? '' : 's'}',
          ),
          const SizedBox(width: 8),
          _InfoChip(
            icon: Icons.today_rounded,
            label: 'As of ${DateTime.now().toString().substring(0, 10)}',
          ),
        ],
      ),
    );
  }

  // ── Search bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      color: _kSurface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: _kBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _kBorder),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(
                  fontSize: 14,
                  color: _kTextPrimary,
                  letterSpacing: 0.3,
                ),
                decoration: InputDecoration(
                  hintText: 'Search by Employee ID  (e.g. EMP001)',
                  hintStyle: TextStyle(
                    color: _kTextMuted.withOpacity(0.7),
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: _kTextMuted,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: _kTextMuted,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Summary chips ─────────────────────────────────────────────────────────

  Widget _buildSummaryChips(List<AttendanceRecord> records) {
    final present = records.where((r) => r.status == AttendanceStatus.present).length;
    final late    = records.where((r) => r.status == AttendanceStatus.late).length;
    final absent  = records.where((r) => r.status == AttendanceStatus.absent).length;

    return Container(
      color: _kSurface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: [
          _SummaryChip(label: 'Present', count: present, bg: _kPresentBg, fg: _kPresentFg),
          const SizedBox(width: 8),
          _SummaryChip(label: 'Late',    count: late,    bg: _kLateBg,    fg: _kLateFg),
          const SizedBox(width: 8),
          _SummaryChip(label: 'Absent',  count: absent,  bg: _kAbsentBg,  fg: _kAbsentFg),
        ],
      ),
    );
  }

  // ── Table ─────────────────────────────────────────────────────────────────

  Widget _buildTable(List<AttendanceRecord> records) {
    if (records.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ── Header row ──────────────────────────────────────
          _TableHeader(),
          // ── Data rows ───────────────────────────────────────
          Expanded(
            child: ListView.separated(
              physics: const ClampingScrollPhysics(),
              itemCount: records.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                color: _kBorder,
              ),
              itemBuilder: (context, index) {
                final rec = records[index];
                final emp = _getEmployee(rec.employeeId);
                return _TableRow(
                  index: index + 1,
                  record: rec,
                  employee: emp,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 56,
            color: _kTextMuted.withOpacity(0.4),
          ),
          const SizedBox(height: 14),
          Text(
            'No records found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _kTextMuted.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different employee ID',
            style: TextStyle(
              fontSize: 13,
              color: _kTextMuted.withOpacity(0.45),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TABLE HEADER
// ─────────────────────────────────────────────────────────────────────────────

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kHeaderBg,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: const Row(
        children: [
          _HeaderCell('#',            flex: 1,  centered: true),
          _HeaderCell('Employee ID',  flex: 3),
          _HeaderCell('Name',         flex: 5),
          _HeaderCell('Date',         flex: 4),
          _HeaderCell('Check-In',     flex: 3,  centered: true),
          _HeaderCell('Check-Out',    flex: 3,  centered: true),
          _HeaderCell('Status',       flex: 3,  centered: true),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final int flex;
  final bool centered;

  const _HeaderCell(this.label, {required this.flex, this.centered = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: centered ? TextAlign.center : TextAlign.left,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _kTextMuted,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TABLE ROW
// ─────────────────────────────────────────────────────────────────────────────

class _TableRow extends StatelessWidget {
  final int index;
  final AttendanceRecord record;
  final Employee? employee;

  const _TableRow({
    required this.index,
    required this.record,
    required this.employee,
  });

  @override
  Widget build(BuildContext context) {
    final isEven = index.isEven;

    return Container(
      color: isEven ? const Color(0xFFFAFAFC) : _kSurface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          // Index
          Expanded(
            flex: 1,
            child: Text(
              '$index',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: _kTextMuted,
              ),
            ),
          ),
          // Employee ID
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                record.employeeId,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1D4ED8),
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          // Name
          Expanded(
            flex: 5,
            child: Text(
              employee?.name ?? 'Unknown',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _kTextPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Date
          Expanded(
            flex: 4,
            child: Text(
              record.date,
              style: const TextStyle(
                fontSize: 12,
                color: _kTextMuted,
              ),
            ),
          ),
          // Check-In
          Expanded(
            flex: 3,
            child: Text(
              record.checkIn.isEmpty ? '—' : record.checkIn,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: record.checkIn.isEmpty ? _kTextMuted : _kTextPrimary,
                fontWeight: record.checkIn.isEmpty
                    ? FontWeight.w400
                    : FontWeight.w500,
              ),
            ),
          ),
          // Check-Out
          Expanded(
            flex: 3,
            child: Text(
              record.checkOut.isEmpty ? '—' : record.checkOut,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: record.checkOut.isEmpty ? _kTextMuted : _kTextPrimary,
                fontWeight: record.checkOut.isEmpty
                    ? FontWeight.w400
                    : FontWeight.w500,
              ),
            ),
          ),
          // Status badge
          Expanded(
            flex: 3,
            child: Center(child: _StatusBadge(record.status)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  STATUS BADGE
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final AttendanceStatus status;

  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      AttendanceStatus.present => (_kPresentBg, _kPresentFg),
      AttendanceStatus.late    => (_kLateBg,    _kLateFg),
      AttendanceStatus.absent  => (_kAbsentBg,  _kAbsentFg),
    };

    final icon = switch (status) {
      AttendanceStatus.present => Icons.check_circle_outline_rounded,
      AttendanceStatus.late    => Icons.schedule_rounded,
      AttendanceStatus.absent  => Icons.cancel_outlined,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SMALL REUSABLE WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white70),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color bg;
  final Color fg;

  const _SummaryChip({
    required this.label,
    required this.count,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}