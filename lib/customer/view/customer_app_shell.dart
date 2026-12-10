import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/bloc/auth_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';
import '../bloc/customer_report_cubit.dart';
import 'customer_bills_page.dart';
import 'customer_guide_page.dart';
import 'customer_package_page.dart';
import 'customer_profile_page.dart';
import 'customer_report_pages.dart';

class CustomerAppShell extends StatelessWidget {
  const CustomerAppShell({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => CustomerReportCubit()),
      BlocProvider(
        create: (context) => CustomerOverviewCubit(
          customerId: context.read<AuthCubit>().state.user?.email ?? '',
        ),
      ),
    ],
    child: const _CustomerShellBody(),
  );
}

class _CustomerShellBody extends StatefulWidget {
  const _CustomerShellBody();

  @override
  State<_CustomerShellBody> createState() => _CustomerShellBodyState();
}

class _CustomerShellBodyState extends State<_CustomerShellBody> {
  int _tab = 0;
  bool _showingGuide = false;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final name = user?.nama ?? 'Hanni Christopher';
    final email = user?.email ?? '';

    final homeChild = _showingGuide
        ? CustomerGuideContent(onCreateReport: _buatLaporan)
        : _DashboardContent(
            onOpenPackage: _openMyPackage,
            onOpenNetwork: _showNetworkInfo,
            onOpenGuide: () => setState(() => _showingGuide = true),
            onOpenAllMenu: _showAllMenuSheet,
            onOpenReports: () => setState(() => _tab = 1),
            onOpenBills: () => setState(() => _tab = 2),
          );

    final pages = [
      homeChild,
      CustomerReportListPage(onAdd: _buatLaporan),
      const CustomerBillsContent(),
      const SizedBox.shrink(),
    ];

    final isProfileTab = _tab == 3;

    return Scaffold(
      backgroundColor: isProfileTab
          ? const Color(0xFF1389E0)
          : AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (isProfileTab)
              Expanded(
                child: ColoredBox(
                  color: const Color(0xFF257FAE),
                  child: CustomerProfileView(name: name, email: email),
                ),
              )
            else ...[
              SizedBox(
                height: context.rs(80),
                child: _tab == 0 && !_showingGuide
                    ? _CustomerWelcome(name: name)
                    : _CustomerTitle(
                        title: _showingGuide
                            ? 'Panduan'
                            : const [
                                'Dashboard',
                                'Riwayat Laporan',
                                'Tagihan',
                                'Profil',
                              ][_tab],
                        onBack: _showingGuide
                            ? () => setState(() => _showingGuide = false)
                            : (_tab == 1 || _tab == 2)
                            ? () => setState(() => _tab = 0)
                            : null,
                      ),
              ),
              Expanded(
                child: ColoredBox(
                  color: const Color(0xFF257FAE),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.customerPanel,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                        bottom: Radius.circular(50),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: IndexedStack(
                      index: _tab.clamp(0, 2),
                      children: pages.sublist(0, 3),
                    ),
                  ),
                ),
              ),
            ],
            _CustomerBottomNavigation(
              selectedIndex: _tab,
              onSelected: (index) => setState(() {
                _tab = index;
                if (index != 0 || _showingGuide) {
                  _showingGuide = false;
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMyPackage() async {
    final overview = context.read<CustomerOverviewCubit>().state;
    final openBills = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CustomerPackagePage(
          overview: overview,
          onOpenReports: () => setState(() {
            _showingGuide = false;
            _tab = 1;
          }),
        ),
      ),
    );
    if (openBills == true && mounted) {
      setState(() {
        _showingGuide = false;
        _tab = 2;
      });
    }
  }

  Future<void> _buatLaporan() async {
    final created = await Navigator.of(context).push<CustomerReport>(
      MaterialPageRoute(builder: (_) => const CustomerCreateReportPage()),
    );
    if (created != null && mounted) {
      try {
        await context.read<CustomerReportCubit>().add(
          title: created.title,
          description: created.description,
          photos: created.photos,
        );
        if (!mounted) return;
        setState(() {
          _showingGuide = false;
          _tab = 1;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan berhasil dikirim')),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan gagal dikirim. Coba lagi.')),
        );
      }
    }
  }

  void _showNetworkInfo() {
    final overview = context.read<CustomerOverviewCubit>().state;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.customerPanel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.rs(20)),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(context.rs(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status Jaringan',
                style: TextStyle(
                  color: AppColors.customerNavy,
                  fontSize: context.rs(18),
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: context.rs(12)),
              Container(
                padding: EdgeInsets.all(context.rs(16)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.rs(14)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wifi_rounded, color: AppColors.success),
                        SizedBox(width: context.rs(12)),
                        Expanded(
                          child: Text(
                            overview?.connectionStatus ?? 'Terhubung',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: context.rs(15),
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Text(
                          overview?.speed ?? '45 Mbps',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: context.rs(13),
                            color: AppColors.customerNavy,
                          ),
                        ),
                      ],
                    ),
                    if (overview?.maintenanceNotice != null &&
                        overview!.maintenanceNotice!.isNotEmpty) ...[
                      SizedBox(height: context.rs(12)),
                      Text(
                        'Info pemeliharaan: ${overview.maintenanceNotice}',
                        style: TextStyle(
                          fontSize: context.rs(12),
                          color: const Color(0xFFBD5E0A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: context.rs(14)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    setState(() => _showingGuide = true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.customerNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.rs(14)),
                    ),
                  ),
                  child: const Text('Buka Panduan Troubleshooting'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAllMenuSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.customerPanel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.rs(20)),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(context.rs(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Semua Layanan',
                style: TextStyle(
                  color: AppColors.customerNavy,
                  fontSize: context.rs(18),
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: context.rs(12)),
              Wrap(
                spacing: context.rs(12),
                runSpacing: context.rs(12),
                children: [
                  _MenuShortcut(
                    icon: Icons.router_rounded,
                    label: 'Paket Saya',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _openMyPackage();
                    },
                  ),
                  _MenuShortcut(
                    icon: Icons.wifi_rounded,
                    label: 'Jaringan',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showNetworkInfo();
                    },
                  ),
                  _MenuShortcut(
                    icon: Icons.help_outline_rounded,
                    label: 'Panduan',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      setState(() => _showingGuide = true);
                    },
                  ),
                  _MenuShortcut(
                    icon: Icons.headset_mic_rounded,
                    label: 'Riwayat Laporan',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      setState(() => _tab = 1);
                    },
                  ),
                  _MenuShortcut(
                    icon: Icons.add_circle_outline_rounded,
                    label: 'Buat Laporan',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _buatLaporan();
                    },
                  ),
                  _MenuShortcut(
                    icon: Icons.receipt_long_rounded,
                    label: 'Tagihan',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      setState(() => _tab = 2);
                    },
                  ),
                  _MenuShortcut(
                    icon: Icons.person_rounded,
                    label: 'Profil Akun',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      setState(() => _tab = 3);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerWelcome extends StatelessWidget {
  final String name;
  const _CustomerWelcome({required this.name});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 11
        ? 'Selamat pagi,'
        : hour < 15
        ? 'Selamat siang,'
        : hour < 19
        ? 'Selamat sore,'
        : 'Selamat malam,';
    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rs(22)),
      child: Row(
        children: [
          CircleAvatar(
            radius: context.rs(25),
            backgroundColor: Colors.white,
            child: Text(
              initials,
              style: TextStyle(
                color: AppColors.customerNavy,
                fontSize: context.rs(18),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: context.rs(10)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.rs(12),
                  ),
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.rs(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _IconButton(
            icon: Icons.notifications_rounded,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Belum ada notifikasi baru')),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  const _CustomerTitle({required this.title, this.onBack});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
    child: Row(
      children: [
        if (onBack != null)
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 50, height: 50),
          )
        else
          SizedBox(width: context.rs(50)),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: context.rs(22),
            ),
          ),
        ),
        SizedBox(width: context.rs(50)),
      ],
    ),
  );
}

class _DashboardContent extends StatelessWidget {
  final VoidCallback onOpenPackage;
  final VoidCallback onOpenNetwork;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenAllMenu;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenBills;
  const _DashboardContent({
    required this.onOpenPackage,
    required this.onOpenNetwork,
    required this.onOpenGuide,
    required this.onOpenAllMenu,
    required this.onOpenReports,
    required this.onOpenBills,
  });

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(
      context.rs(20),
      context.rs(16),
      context.rs(20),
      context.rs(24),
    ),
    children: [
      _PlanCard(),
      SizedBox(height: context.rs(19)),
      _PaymentCard(onTap: onOpenBills),
      SizedBox(height: context.rs(19)),
      _QuickActions(
        onOpenPackage: onOpenPackage,
        onOpenNetwork: onOpenNetwork,
        onOpenGuide: onOpenGuide,
        onOpenAllMenu: onOpenAllMenu,
      ),
      SizedBox(height: context.rs(19)),
      _MaintenanceNotice(),
      SizedBox(height: context.rs(19)),
      _ActiveReportCard(onTap: onOpenReports),
    ],
  );
}

class _PlanCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final overview = context.select<CustomerOverviewCubit, CustomerOverview?>(
      (cubit) => cubit.state,
    );
    return Container(
      constraints: BoxConstraints(minHeight: context.rs(93)),
      padding: EdgeInsets.fromLTRB(
        context.rs(17),
        context.rs(14),
        context.rs(17),
        context.rs(12),
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.customerNavy, Color(0xFF148BE2)],
        ),
        borderRadius: BorderRadius.circular(context.rs(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${overview?.connectionStatus ?? 'Memuat status'}  •  Paket aktif',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: context.rs(8)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.rs(8),
                  vertical: context.rs(3),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF8CABC1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  overview?.speed ?? '-- Mbps',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.rs(14)),
          Text(
            overview?.planName ?? 'Memuat paket...',
            style: TextStyle(
              color: Colors.white,
              fontSize: context.rs(26),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final VoidCallback onTap;
  const _PaymentCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final overview = context.select<CustomerOverviewCubit, CustomerOverview?>(
      (cubit) => cubit.state,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.rs(14)),
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                height: context.rs(37),
                padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
                color: AppColors.customerNavy,
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Riwayat Pembayaran',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: context.rs(24),
                    ),
                  ],
                ),
              ),
              Container(
                constraints: BoxConstraints(minHeight: context.rs(72)),
                padding: EdgeInsets.symmetric(
                  horizontal: context.rs(18),
                  vertical: context.rs(12),
                ),
                child: Row(
                  children: [
                    _IconTile(
                      icon: Icons.receipt_long_rounded,
                      bg: const Color(0xFFCEECDC),
                      fg: AppColors.success,
                    ),
                    SizedBox(width: context.rs(18)),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            overview?.planName ?? 'Memuat paket...',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            'Paket ${overview?.speed ?? '--'}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF8CABC1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      overview?.monthlyPrice ?? '--',
                      style: TextStyle(
                        fontSize: context.rs(16),
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onOpenPackage;
  final VoidCallback onOpenNetwork;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenAllMenu;
  const _QuickActions({
    required this.onOpenPackage,
    required this.onOpenNetwork,
    required this.onOpenGuide,
    required this.onOpenAllMenu,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.router_rounded, 'Paket Saya', onOpenPackage),
      (Icons.wifi_rounded, 'Jaringan', onOpenNetwork),
      (Icons.help_outline_rounded, 'Panduan', onOpenGuide),
      (Icons.grid_view_rounded, 'Semua', onOpenAllMenu),
    ];
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < actions.length; i++)
              SizedBox(
                width: context.rs(70),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: actions[i].$3,
                    borderRadius: BorderRadius.circular(context.rs(20)),
                    child: Column(
                      children: [
                        Container(
                          width: context.rs(70),
                          height: context.rs(70),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(context.rs(20)),
                            border: Border.all(color: const Color(0xFFD5D5D5)),
                          ),
                          child: Icon(
                            actions[i].$1,
                            size: context.rs(31),
                            color: AppColors.customerNavy,
                          ),
                        ),
                        SizedBox(height: context.rs(9)),
                        Text(
                          actions[i].$2,
                          maxLines: 1,
                          style: TextStyle(
                            color: AppColors.customerNavy,
                            fontSize: context.rs(12),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MaintenanceNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final notice = context.select<CustomerOverviewCubit, String?>(
      (cubit) => cubit.state?.maintenanceNotice,
    );
    if (notice == null || notice.isEmpty) return const SizedBox.shrink();
    return Container(
      constraints: BoxConstraints(minHeight: context.rs(60)),
      padding: EdgeInsets.symmetric(
        horizontal: context.rs(16),
        vertical: context.rs(8),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0C9A7),
        borderRadius: BorderRadius.circular(context.rs(14)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_rounded,
            size: context.rs(40),
            color: const Color(0xFFBD5E0A),
          ),
          SizedBox(width: context.rs(14)),
          Expanded(
            child: Text(
              notice,
              style: TextStyle(
                color: Color(0xFFBD5E0A),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveReportCard extends StatelessWidget {
  final VoidCallback onTap;
  const _ActiveReportCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final report = context.select<CustomerReportCubit, CustomerReport?>((
      cubit,
    ) {
      for (final item in cubit.state.reports) {
        if (item.status == CustomerReportStatus.diproses) return item;
      }
      return null;
    });
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.rs(14)),
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                height: context.rs(37),
                padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
                color: AppColors.customerNavy,
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Laporan aktif',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: context.rs(24),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: context.rs(72),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
                  child: Row(
                    children: [
                      _IconTile(
                        icon: Icons.confirmation_number_outlined,
                        bg: const Color(0xFFFFC7C2),
                        fg: AppColors.danger,
                      ),
                      SizedBox(width: context.rs(18)),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              report?.title ?? 'Belum ada laporan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              report == null
                                  ? 'Kirim laporan jika butuh bantuan'
                                  : '#${report.id}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF707070),
                              ),
                            ),
                          ],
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
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  const _IconTile({required this.icon, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) => Container(
    width: context.rs(46),
    height: context.rs(46),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(context.rs(12)),
    ),
    child: Icon(icon, size: context.rs(25), color: fg),
  );
}

class _MenuShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(context.rs(14)),
    child: Container(
      width: context.rs(96),
      padding: EdgeInsets.symmetric(
        vertical: context.rs(12),
        horizontal: context.rs(8),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.rs(14)),
        border: Border.all(color: const Color(0xFFD5D5D5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.customerNavy, size: context.rs(26)),
          SizedBox(height: context.rs(6)),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.customerNavy,
              fontSize: context.rs(11),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _CustomerBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const _CustomerBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.dashboard_rounded, 'Dashboard'),
      (Icons.headset_mic_rounded, 'Laporan'),
      (Icons.receipt_long_rounded, 'Tagihan'),
      (Icons.person_rounded, 'Profil'),
    ];
    return Container(
      color: const Color(0xFF257FAE),
      padding: EdgeInsets.fromLTRB(
        context.rs(11),
        context.rs(7),
        context.rs(11),
        context.rs(7),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < items.length; i++)
              InkWell(
                onTap: () => onSelected(i),
                borderRadius: BorderRadius.circular(30),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: context.rs(50),
                  width: selectedIndex == i ? context.rs(140) : context.rs(50),
                  padding: EdgeInsets.symmetric(horizontal: context.rs(8)),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? AppColors.customerNavy
                        : Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: selectedIndex == i
                        ? const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 5,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[i].$1,
                        color: selectedIndex == i
                            ? Colors.white
                            : AppColors.customerNavy,
                        size: context.rs(24),
                      ),
                      if (selectedIndex == i) ...[
                        SizedBox(width: context.rs(8)),
                        Flexible(
                          child: Text(
                            items[i].$2,
                            maxLines: 1,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: context.rs(12),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(context.rs(16)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.rs(16)),
      child: SizedBox(
        width: context.rs(50),
        height: context.rs(50),
        child: Icon(icon, color: AppColors.customerNavy),
      ),
    ),
  );
}
