import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/storage/asset_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/responsive.dart';
import '../../attendance/bloc/attendance_cubit.dart';
import 'attendance_detail_page.dart';

class AttendancePage extends StatefulWidget {
  final bool showReport;
  const AttendancePage({super.key, this.showReport = false});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final _lapScroll = ScrollController();
  String? _fotoDraftPath;
  bool _mengirimPresensi = false;

  bool get showReport => widget.showReport;

  @override
  void dispose() {
    _lapScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(showReport ? 'Laporan Kehadiran' : 'Kehadiran'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.customerBlue, AppColors.primary],
          ),
        ),
        child: Column(
          children: [
            // Ruang untuk separuh tombol foto (mode absen).
            if (!showReport) SizedBox(height: context.rs(72)),
            if (showReport) SizedBox(height: context.rs(16)),
            Expanded(
              child: BlocBuilder<AttendanceCubit, AttendanceState>(
                builder: (context, s) => showReport
                    ? _panelLaporan(context, s)
                    : Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Panel mentok bawah, atas round 30px.
                          Positioned.fill(
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: AppColors.customerPanel,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(30),
                                  topRight: Radius.circular(30),
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                20,
                                context.rs(72),
                                20,
                                20,
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _jamBox(
                                            'Masuk',
                                            s.izinHariIni != null
                                                ? (s.izinTipe ?? 'Izin')
                                                : (s.jamMasuk ?? '--:--'),
                                            s.fotoMasuk,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _jamBox(
                                            'Keluar',
                                            s.izinHariIni != null
                                                ? (s.izinTipe ?? 'Izin')
                                                : (s.jamKeluar ?? '--:--'),
                                            s.fotoKeluar,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed:
                                            _mengirimPresensi ||
                                                s.sudahCheckOut ||
                                                s.izinHariIni != null
                                            ? null
                                            : () => _fotoDanKirim(context, s),
                                        icon: _mengirimPresensi
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Icon(
                                                Icons.send_rounded,
                                                size: 18,
                                              ),
                                        label: Text(
                                          _mengirimPresensi
                                              ? 'Menyimpan presensi...'
                                              : _fotoDraftPath != null
                                              ? (s.sudahCheckIn
                                                    ? 'Kirim Check-Out'
                                                    : 'Kirim Check-In')
                                              : (s.sudahCheckIn
                                                    ? 'Foto & Check-Out'
                                                    : 'Foto & Check-In'),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.customerNavy,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                    if (_fotoDraftPath != null) ...[
                                      const SizedBox(height: 8),
                                      const Center(
                                        child: Text(
                                          'Foto siap dikirim',
                                          style: TextStyle(
                                            color: AppColors.success,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: AppColors.primary,
                                        ),
                                        onPressed:
                                            (s.sudahCheckIn ||
                                                s.izinHariIni != null)
                                            ? null
                                            : () => _formIzin(context),
                                        icon: const Icon(
                                          Icons.medical_services_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Izin'),
                                      ),
                                    ),
                                    if (s.sudahCheckIn &&
                                        s.izinHariIni == null) ...[
                                      const SizedBox(height: 6),
                                      const Center(
                                        child: Text(
                                          'Izin hanya dapat diajukan sebelum check-in.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: AppColors.textGrey,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (s.izinHariIni != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningBg,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          'Keterangan: ${s.izinHariIni}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.warning,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Tombol foto bulet: setengah di luar panel.
                          Positioned(
                            top: -context.rs(60),
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(100),
                                    onTap: () => _aksiFoto(context, s),
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: _avatarFoto(context, s),
                                    ),
                                  ),
                                  SizedBox(height: context.rs(5)),
                                  Text(
                                    'Ambil foto kehadiran',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: context.rs(12),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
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

  /// Avatar tombol foto: tampilkan foto masuk bila sudah
  /// check-in, sonst ikon kamera.
  Widget _avatarFoto(BuildContext context, AttendanceState s) {
    final r = context.rs(60);
    if (_fotoDraftPath != null) {
      return CircleAvatar(
        radius: r,
        backgroundImage: FileImage(File(_fotoDraftPath!)),
      );
    }
    if (s.fotoMasuk != null && !s.sudahCheckOut) {
      return CircleAvatar(
        radius: r,
        backgroundImage: FileImage(File(s.fotoMasuk!)),
      );
    }
    if (s.fotoKeluar != null) {
      return CircleAvatar(
        radius: r,
        backgroundImage: FileImage(File(s.fotoKeluar!)),
      );
    }
    return CircleAvatar(
      radius: r,
      backgroundColor: AppColors.primary,
      child: Icon(
        Icons.camera_alt_rounded,
        color: Colors.white,
        size: context.rs(44),
      ),
    );
  }

  /// Capture or replace a photo before the user sends the attendance record.
  void _aksiFoto(BuildContext context, AttendanceState state) {
    if (state.sudahCheckOut || state.izinHariIni != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Presensi hari ini sudah lengkap')),
      );
      return;
    }
    _fotoDulu(context);
  }

  /// Kotak jam ala versi sebelumnya: label + jam besar
  /// + thumbnail foto, putih di atas panel biru.
  Widget _jamBox(String label, String jam, String? foto) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
        ),
        Text(
          jam,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        if (foto != null) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(foto),
              height: 64,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ],
    ),
  );

  /// Panel laporan: rekap tanpa tombol absen —
  /// jumlah hadir, sakit, izin + riwayat per hari.
  Widget _panelLaporan(BuildContext context, AttendanceState s) {
    final sakit = s.riwayat
        .where(
          (r) =>
              r.jenis == PresensiJenis.izin &&
              (r.keterangan ?? '').startsWith('Sakit'),
        )
        .length;
    final grup = _perHari(s.riwayat);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.customerPanel,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ringkasan(context, s, sakit: sakit),
          const SizedBox(height: 16),
          const Text(
            'Riwayat',
            style: TextStyle(
              color: AppColors.customerNavy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Scrollbar(
              controller: _lapScroll,
              thumbVisibility: true,
              thickness: 6,
              radius: const Radius.circular(100),
              child: ListView.builder(
                controller: _lapScroll,
                padding: EdgeInsets.zero,
                itemCount: grup.length,
                itemBuilder: (_, i) => _hariTile(grup[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Kelompokkan riwayat per tanggal (terbaru dulu).
  List<MapEntry<DateTime, List<PresensiRecord>>> _perHari(
    List<PresensiRecord> semua,
  ) {
    final map = <DateTime, List<PresensiRecord>>{};
    for (final r in semua) {
      final t = r.tanggal;
      final kunci = DateTime(t.year, t.month, t.day);
      map.putIfAbsent(kunci, () => []).add(r);
    }
    final entri = map.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
    return entri;
  }

  /// Satu kartu hari: check-in jam X, check-out jam Y,
  /// atau keterangan izin.
  Widget _hariTile(MapEntry<DateTime, List<PresensiRecord>> grup) {
    PresensiRecord? pertama(PresensiJenis j) {
      for (final r in grup.value) {
        if (r.jenis == j) return r;
      }
      return null;
    }

    final masuk = pertama(PresensiJenis.checkIn);
    final pulang = pertama(PresensiJenis.checkOut);
    final izin = pertama(PresensiJenis.izin);

    // Penanda cepat di list — detail lengkap ada di halaman detail.
    final terlambat = masuk == null ? null : hitungTerlambatMenit(masuk.jam);
    String? statusTeks;
    Color? statusWarna;
    if (izin != null) {
      statusTeks = 'Izin';
      statusWarna = AppColors.info;
    } else if (terlambat != null) {
      if (terlambat > 0) {
        statusTeks = 'Terlambat';
        statusWarna = AppColors.danger;
      } else {
        statusTeks = 'Tepat Waktu';
        statusWarna = AppColors.success;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: AppStyles.card,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AttendanceDetailPage(
                  tanggal: grup.key,
                  records: grup.value,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _tgl(grup.key),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      if (statusTeks != null) ...[
                        Text(
                          statusTeks,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusWarna,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.textGrey,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (masuk != null)
                    _barisHari(
                      Icons.login,
                      AppColors.success,
                      'Check-In',
                      masuk.jam,
                    ),
                  if (pulang != null)
                    _barisHari(
                      Icons.logout,
                      AppColors.warning,
                      'Check-Out',
                      pulang.jam,
                    ),
                  if (izin != null)
                    _barisHari(
                      Icons.medical_services_outlined,
                      AppColors.info,
                      izin.keterangan ?? 'Izin',
                      izin.jam,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _barisHari(IconData icon, Color warna, String label, String jam) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, color: warna, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: AppStyles.caption)),
          Text(
            jam,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  String _tgl(DateTime d) {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${hari[d.weekday - 1]}, ${d.day} ${bulan[d.month - 1]} ${d.year}';
  }

  /// Ringkasan tanpa background/judul: kotak
  /// berwarna hijau (hadir), merah (sakit), kuning (izin).
  Widget _ringkasan(BuildContext context, AttendanceState s, {int? sakit}) {
    final hadir = s.riwayat
        .where((r) => r.jenis == PresensiJenis.checkIn)
        .length;
    final izin = s.riwayat.where((r) => r.jenis == PresensiJenis.izin).length;
    return Row(
      children: [
        Expanded(child: _kotak('$hadir', 'Hadir', AppColors.success)),
        const SizedBox(width: 10),
        Expanded(child: _kotak('${sakit ?? 0}', 'Sakit', AppColors.danger)),
        const SizedBox(width: 10),
        Expanded(child: _kotak('$izin', 'Izin', const Color(0xFFFFC107))),
      ],
    );
  }

  Widget _kotak(String nilai, String label, Color bg) {
    final gelap = bg == AppColors.warning || bg == const Color(0xFFFFC107);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: gelap ? AppColors.textDark : Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: gelap ? AppColors.textDark : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// The Figma flow captures a photo first, then sends it from the button.
  Future<void> _fotoDulu(BuildContext context) async {
    XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        imageQuality: 80,
      );
    } on PlatformException {
      if (!context.mounted) return;
      final useGallery = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Kamera tidak tersedia'),
          content: const Text('Pilih foto presensi dari galeri?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Pilih foto'),
            ),
          ],
        ),
      );
      if (useGallery != true || !context.mounted) return;
      try {
        file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 512,
          imageQuality: 80,
        );
      } on PlatformException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Foto tidak dapat dipilih: ${error.message ?? 'izin galeri ditolak'}',
              ),
            ),
          );
        }
        return;
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Kamera gagal dibuka: $error')));
      }
      return;
    }
    if (file == null || !context.mounted) return;

    final storage = AssetStorage();
    try {
      final path = await storage.simpanFotoAbsen(file, prefix: 'draft');
      if (!context.mounted) {
        await storage.hapusFile(path);
        return;
      }
      final oldDraft = _fotoDraftPath;
      setState(() => _fotoDraftPath = path);
      if (oldDraft != null) await storage.hapusFile(oldDraft);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto presensi gagal disimpan: $error')),
        );
      }
    }
  }

  Future<void> _kirimPresensi(
    BuildContext context,
    AttendanceState state,
  ) async {
    final photoPath = _fotoDraftPath;
    if (photoPath == null || _mengirimPresensi) return;
    setState(() => _mengirimPresensi = true);
    try {
      final cubit = context.read<AttendanceCubit>();
      if (state.sudahCheckIn) {
        await cubit.checkOut(photoPath);
      } else {
        await cubit.checkIn(photoPath);
      }
      if (!context.mounted) return;
      setState(() {
        _fotoDraftPath = null;
        _mengirimPresensi = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.sudahCheckIn ? 'Check-Out tercatat' : 'Check-In tercatat',
          ),
          behavior: SnackBarBehavior.floating,
          shape: const StadiumBorder(),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      setState(() => _mengirimPresensi = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Presensi gagal disimpan: $error')),
      );
    }
  }

  Future<void> _fotoDanKirim(
    BuildContext context,
    AttendanceState state,
  ) async {
    if (_fotoDraftPath == null) {
      await _fotoDulu(context);
      if (!context.mounted || _fotoDraftPath == null) return;
    }
    if (!context.mounted) return;
    await _kirimPresensi(context, state);
  }

  /// Form pengajuan izin: pilih Sakit/Izin + keterangan
  /// wajib diisi, baru bisa Apply.
  Future<void> _formIzin(BuildContext context) async {
    String tipe = 'Sakit';
    final ket = TextEditingController();
    // Context halaman (tetap hidup setelah sheet di-pop).
    final halaman = context;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pengajuan Izin', style: AppStyles.h2),
              const SizedBox(height: 12),
              Row(
                children: ['Sakit', 'Izin'].map((t) {
                  final aktif = tipe == t;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(t),
                      selected: aktif,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : AppColors.textDark,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: const StadiumBorder(
                        side: BorderSide(color: AppColors.border),
                      ),
                      onSelected: (_) => setSheet(() => tipe = t),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ket,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'Keterangan wajib diisi, mis. demam / urusan keluarga...',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (ket.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Keterangan wajib diisi dulu'),
                          behavior: SnackBarBehavior.floating,
                          shape: StadiumBorder(),
                        ),
                      );
                      return;
                    }
                    try {
                      await context.read<AttendanceCubit>().ajukanIzin(
                        tipe,
                        ket.text.trim(),
                      );
                    } catch (error) {
                      if (halaman.mounted) {
                        ScaffoldMessenger.of(halaman).showSnackBar(
                          SnackBar(
                            content: Text('Izin gagal disimpan: $error'),
                          ),
                        );
                      }
                      return;
                    }
                    if (!context.mounted || !halaman.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(halaman).showSnackBar(
                      SnackBar(
                        content: Text('Izin ($tipe) diajukan'),
                        behavior: SnackBarBehavior.floating,
                        shape: const StadiumBorder(),
                      ),
                    );
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    ket.dispose();
  }
}
