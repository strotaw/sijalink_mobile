import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/responsive.dart';
import '../../attendance/bloc/attendance_cubit.dart';
import '../../notification/bloc/notification_cubit.dart';
import '../../notification/view/notification_page.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/sheet_page.dart';
import '../../profile/bloc/profile_cubit.dart';
import '../../ticket/bloc/ticket_cubit.dart';
import 'attendance_page.dart';
import 'mikrotik_page.dart';
import 'spk_page.dart';
import '../../ticket/view/ticket_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.customerBlue, AppColors.primary],
          stops: [0.0, 0.36],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.rs(22),
                0,
                context.rs(22),
                context.rs(47),
              ),
              child: SizedBox(
                height: context.rs(50),
                child: _profileHeader(context),
              ),
            ),
            Container(
              width: context.rs(313),
              height: context.rs(137),
              padding: EdgeInsets.fromLTRB(
                context.rs(25),
                context.rs(32),
                context.rs(25),
                context.rs(20),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(context.rs(28)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: _kehadiranRow(context),
            ),
            SizedBox(height: context.rs(35)),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.customerPanel, AppColors.customerBlue],
                    stops: [0.60, 1.0],
                  ),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(context.rs(30)),
                    bottom: const Radius.circular(50),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    context.rs(20),
                    context.rs(35),
                    context.rs(20),
                    context.rs(24),
                  ),
                  children: [
                    Center(
                      child: Text(
                        'Menu Utama',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: context.rs(24),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: context.rs(22)),
                    const _MenuCarousel(),
                    SizedBox(height: context.rs(32)),
                    _tiketAktif(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Foto profil kiri atas + sapaan kecil + lonceng notifikasi sebaris.
  Widget _profileHeader(BuildContext context) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, p) =>
              ProfileAvatar(profile: p, radius: context.rs(24)),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, profile) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Halo teknisi!',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                profile.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      Builder(
        builder: (triggerContext) => InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => showNotificationPopup(triggerContext),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: BlocBuilder<NotificationCubit, NotificationState>(
              builder: (context, n) => Badge(
                isLabelVisible: n.unreadCount > 0,
                label: Text('${n.unreadCount}'),
                backgroundColor: AppColors.danger,
                child: const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.customerNavy,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  /// "Jumat, 10 Oktober 2026" dalam Bahasa Indonesia.
  String _hariTanggal() {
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
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final now = DateTime.now();
    return '${hari[now.weekday - 1]}, ${now.day} '
        '${bulan[now.month - 1]} ${now.year}';
  }

  /// Ringkasan saja — absen dilakukan di halaman Kehadiran.
  /// Atas: hari + tanggal. Bawah: ikon ✓/✗ + "Check-In"
  /// + jam presensi / "Belum presensi".
  Widget _kehadiranRow(BuildContext context) =>
      BlocBuilder<AttendanceCubit, AttendanceState>(
        builder: (context, state) => InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => bukaHalamanSheet(context, const AttendancePage()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _hariTanggal(),
                style: TextStyle(
                  fontSize: context.rs(14),
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: context.rs(20)),
              Row(
                children: [
                  Container(
                    width: context.rs(38),
                    height: context.rs(38),
                    decoration: const BoxDecoration(
                      color: AppColors.customerNavy,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.login_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  SizedBox(width: context.rs(14)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHECK-IN',
                          style: TextStyle(
                            fontSize: context.rs(16),
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: context.rs(3)),
                        Text(
                          state.sudahCheckIn
                              ? 'Presensi masuk:'
                              : 'Belum presensi',
                          style: TextStyle(
                            fontSize: context.rs(10),
                            color: Colors.black.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.sudahCheckIn) ...[
                    Icon(
                      Icons.access_time_rounded,
                      size: context.rs(12),
                      color: AppColors.success,
                    ),
                    SizedBox(width: context.rs(4)),
                    Text(
                      state.jamMasuk ?? '--:--',
                      style: TextStyle(
                        fontSize: context.rs(11),
                        color: AppColors.success,
                      ),
                    ),
                    SizedBox(width: context.rs(10)),
                    Icon(
                      Icons.check_circle_rounded,
                      size: context.rs(27),
                      color: AppColors.success,
                    ),
                  ] else
                    Icon(
                      Icons.cancel_rounded,
                      size: context.rs(27),
                      color: AppColors.danger,
                    ),
                ],
              ),
            ],
          ),
        ),
      );

  /// Bubble tiket sendiri di dalam panel teknisi —
  /// hanya 1 tiket terbaru + tombol ke halaman Ticketing.
  Widget _tiketAktif(BuildContext context) =>
      BlocBuilder<TicketCubit, TicketState>(
        builder: (context, state) {
          final ticket = state.aktif.isEmpty ? null : state.aktif.first;
          final width = context.rs(309);
          return Center(
            child: SizedBox(
              width: width,
              height: context.rs(113),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: context.rs(62),
                    child: Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(context.rs(16)),
                      ),
                      child: InkWell(
                        onTap: () =>
                            bukaHalamanSheet(context, const TicketPage()),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(context.rs(16)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            context.rs(18),
                            context.rs(9),
                            context.rs(18),
                            0,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tiket Aktif',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: context.rs(15),
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white,
                                size: context.rs(22),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: context.rs(39),
                    height: context.rs(74),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(context.rs(18)),
                      child: InkWell(
                        onTap: () =>
                            bukaHalamanSheet(context, const TicketPage()),
                        borderRadius: BorderRadius.circular(context.rs(18)),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.rs(22),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: context.rs(46),
                                height: context.rs(46),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerBg,
                                  borderRadius: BorderRadius.circular(
                                    context.rs(12),
                                  ),
                                ),
                                child: Icon(
                                  ticket == null
                                      ? Icons.check_circle_rounded
                                      : Icons.report_rounded,
                                  color: ticket == null
                                      ? AppColors.success
                                      : AppColors.danger,
                                  size: context.rs(24),
                                ),
                              ),
                              SizedBox(width: context.rs(14)),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ticket?.judul ?? 'Tidak ada tiket aktif',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: context.rs(12),
                                      ),
                                    ),
                                    SizedBox(height: context.rs(3)),
                                    Text(
                                      ticket?.customer ??
                                          'Semua tiket sudah selesai',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: const Color(0xFF707070),
                                        fontSize: context.rs(11),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

/// Carousel 5 tombol: muat 4 di layar, bisa digeser.
/// Panah kiri hilang saat mentok kiri, panah kanan hilang
/// saat mentok kanan.
class _MenuCarousel extends StatefulWidget {
  const _MenuCarousel();

  @override
  State<_MenuCarousel> createState() => _MenuCarouselState();
}

class _MenuCarouselState extends State<_MenuCarousel> {
  final _scroll = ScrollController();
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    setState(() {
      _atEnd = max <= 0 || _scroll.offset >= max - 8;
    });
  }

  // Langkah snap = 1 ikon (diisi dinamis di build
  // agar 4 ikon pas selebar list).
  double _step = 64.0 + 8.0;

  void _geser(int arah) {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    final index = (_scroll.offset / _step).round() + arah;
    final target = (index * _step).clamp(0.0, max);
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.rs(110),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const arrowSlot = 16.0;
          final itemWidth = context.rs(68);
          final available = constraints.maxWidth - arrowSlot * 2;
          final gap = ((available - itemWidth * 4) / 3).clamp(2.0, 12.0);
          _step = itemWidth + gap;
          return Row(
            children: [
              SizedBox(
                width: arrowSlot,
                child: _panah(
                  context,
                  Icons.chevron_left_rounded,
                  () => _geser(-1),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  children: [
                    _item(
                      context,
                      Icons.co_present_rounded,
                      'Kehadiran',
                      const AttendancePage(),
                      gap,
                    ),
                    _item(
                      context,
                      Icons.analytics_rounded,
                      'Laporan Kehadiran',
                      const AttendancePage(showReport: true),
                      gap,
                    ),
                    _item(
                      context,
                      Icons.description_rounded,
                      'SPK',
                      const SpkPage(),
                      gap,
                    ),
                    _item(
                      context,
                      Icons.router_rounded,
                      'Mikrotik',
                      const MikrotikPage(),
                      gap,
                    ),
                    _item(
                      context,
                      Icons.confirmation_number_outlined,
                      'Tiket',
                      const TicketPage(),
                      0,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: arrowSlot,
                child: _atEnd
                    ? null
                    : _panah(
                        context,
                        Icons.chevron_right_rounded,
                        () => _geser(1),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _panah(BuildContext context, IconData icon, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        child: Icon(icon, color: AppColors.customerNavy, size: context.rs(22)),
      );

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    Widget page,
    double gap,
  ) => Padding(
    padding: EdgeInsets.only(right: gap),
    child: InkWell(
      borderRadius: BorderRadius.circular(context.rs(20)),
      onTap: () => bukaHalamanSheet(context, page),
      child: SizedBox(
        width: context.rs(68),
        child: Column(
          children: [
            Container(
              width: context.rs(68),
              height: context.rs(68),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(context.rs(20)),
                border: Border.all(color: const Color(0xFFD5D5D5)),
              ),
              child: Icon(
                icon,
                color: AppColors.customerNavy,
                size: context.rs(32),
              ),
            ),
            SizedBox(height: context.rs(8)),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.customerNavy,
                fontSize: context.rs(12),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
