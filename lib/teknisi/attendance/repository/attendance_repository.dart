import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../bloc/attendance_cubit.dart';

/// Local presensi source. Replace with an API adapter when the endpoints are
/// configured; screens and cubit stay independent from the storage mechanism.
abstract class AttendanceRepository {
  Future<List<PresensiRecord>> fetchRiwayat();
  Future<void> simpanPresensi(PresensiRecord record);
}

class DummyAttendanceRepository implements AttendanceRepository {
  static const _key = 'sijalink_presensi_records';

  @override
  Future<List<PresensiRecord>> fetchRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_key);
    if (encoded != null) {
      try {
        final rows = jsonDecode(encoded) as List<dynamic>;
        return rows
            .map((row) => PresensiRecord.fromJson(row as Map<String, dynamic>))
            .toList();
      } catch (_) {
        await prefs.remove(_key);
      }
    }
    return const [];
  }

  @override
  Future<void> simpanPresensi(PresensiRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await fetchRiwayat();
    final date = record.tanggal;
    final next = [
      record,
      ...existing.where(
        (item) =>
            !(item.jenis == record.jenis &&
                item.tanggal.year == date.year &&
                item.tanggal.month == date.month &&
                item.tanggal.day == date.day),
      ),
    ];
    await prefs.setString(
      _key,
      jsonEncode(next.map((item) => item.toJson()).toList()),
    );
  }
}
