import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';
import '../bloc/customer_report_cubit.dart';

/// Halaman detail paket langganan pelanggan ("Paket Saya").
/// Mengembalikan `true` bila pengguna menekan "Lihat tagihan".
class CustomerPackagePage extends StatelessWidget {
  final CustomerOverview? overview;
  final VoidCallback? onOpenReports;

  const CustomerPackagePage({
    super.key,
    required this.overview,
    this.onOpenReports,
  });

  @override
  Widget build(BuildContext context) {
    final data = overview;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: context.rs(144),
            child: const ColoredBox(color: Color(0xFF257FAE)),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(
                  height: context.rs(80),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: context.rs(28),
                          ),
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints.tightFor(
                            width: context.rs(50),
                            height: context.rs(50),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Paket Saya',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: context.rs(24),
                            ),
                          ),
                        ),
                        SizedBox(width: context.rs(50)),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(bottom: context.rs(36)),
                    decoration: BoxDecoration(
                      color: AppColors.customerPanel,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(context.rs(30)),
                        bottom: Radius.circular(context.rs(50)),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 12.6,
                          offset: Offset(0, -14),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        context.rs(20),
                        context.rs(24),
                        context.rs(20),
                        context.rs(28),
                      ),
                      children: [
                        _ActivePackageHero(overview: data),
                        SizedBox(height: context.rs(26)),
                        _SubscriptionDetailsCard(overview: data),
                        SizedBox(height: context.rs(26)),
                        _PackageChangeNotice(
                          onTap: onOpenReports == null
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  onOpenReports!();
                                },
                        ),
                        SizedBox(height: context.rs(24)),
                        SizedBox(
                          height: context.rs(42),
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.customerNavy,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.rs(16),
                                ),
                              ),
                            ),
                            child: Text(
                              'Lihat tagihan',
                              style: TextStyle(
                                fontSize: context.rs(16),
                                fontWeight: FontWeight.w700,
                              ),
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
        ],
      ),
    );
  }
}

class _ActivePackageHero extends StatelessWidget {
  final CustomerOverview? overview;
  const _ActivePackageHero({required this.overview});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      context.rs(17),
      context.rs(12),
      context.rs(17),
      context.rs(14),
    ),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: [0.495, 1.0],
        colors: [AppColors.customerNavy, Color(0xFF148BE2)],
      ),
      borderRadius: BorderRadius.circular(context.rs(16)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Langganan aktif',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: context.rs(12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.rs(8),
                vertical: context.rs(2),
              ),
              decoration: BoxDecoration(
                color: AppColors.customerPanel,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                overview?.speed ?? '-- Mbps',
                style: TextStyle(
                  color: AppColors.customerNavy,
                  fontSize: context.rs(11),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: context.rs(6)),
        Text(
          overview?.planName ?? 'Memuat paket...',
          style: TextStyle(
            color: Colors.white,
            fontSize: context.rs(26),
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: context.rs(12)),
        Divider(
          color: Colors.white.withValues(alpha: 0.7),
          thickness: 1,
          height: 1,
        ),
        SizedBox(height: context.rs(12)),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: context.rs(16),
              fontWeight: FontWeight.w700,
            ),
            children: [
              TextSpan(
                text: overview?.monthlyPrice ?? '--',
                style: const TextStyle(color: Colors.white),
              ),
              TextSpan(
                text: ' /bulan',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.76)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SubscriptionDetailsCard extends StatelessWidget {
  final CustomerOverview? overview;
  const _SubscriptionDetailsCard({required this.overview});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Kecepatan', 'Hingga ${overview?.speed ?? '--'}'),
      ('Aktif sejak', overview?.activeSince ?? '--'),
      ('Tagihan berikutnya', overview?.nextBillingDate ?? '--'),
      ('Nomor pelanggan', overview?.customerNumber ?? '--'),
      ('Alamat pemasangan', overview?.address ?? '--'),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        context.rs(17),
        context.rs(15),
        context.rs(17),
        context.rs(16),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.rs(14)),
        border: Border.all(color: const Color(0xFFD5D5D5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail langganan',
            style: TextStyle(
              color: AppColors.customerNavy,
              fontSize: context.rs(16),
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: context.rs(14)),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(color: Color(0x40000000), height: 24, thickness: 1),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rows[i].$1,
                  style: TextStyle(
                    color: const Color(0x5C000000),
                    fontSize: context.rs(14),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: context.rs(12)),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: context.rs(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PackageChangeNotice extends StatelessWidget {
  final VoidCallback? onTap;
  const _PackageChangeNotice({this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF7B8C92),
    borderRadius: BorderRadius.circular(context.rs(16)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.rs(16)),
      child: Container(
        constraints: BoxConstraints(minHeight: context.rs(50)),
        padding: EdgeInsets.symmetric(
          horizontal: context.rs(20),
          vertical: context.rs(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_rounded,
              color: Colors.white,
              size: context.rs(30),
            ),
            SizedBox(width: context.rs(14)),
            Expanded(
              child: Text(
                'Ingin mengganti paket? Hubungi tim kami lewat menu Laporan!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.rs(12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
