import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';
import '../bloc/customer_report_cubit.dart';

/// Konten tab Tagihan pelanggan, mengikuti frame MAIN - TAGIHAN & alur pembayaran.
class CustomerBillsContent extends StatelessWidget {
  const CustomerBillsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final overview = context.select<CustomerOverviewCubit, CustomerOverview?>(
      (cubit) => cubit.state,
    );
    final history = overview?.paymentHistory ?? const <CustomerPaymentRecord>[];
    final latestPayment = history.isNotEmpty ? history.first : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.rs(20),
        context.rs(21),
        context.rs(20),
        context.rs(24),
      ),
      children: [
        _BillSummaryCard(
          overview: overview,
          onPayTap: overview == null
              ? null
              : () => _showPaymentMethodSheet(context, overview),
          onDownloadReceiptTap: overview == null
              ? null
              : () => _showReceiptDialog(context, overview),
        ),
        SizedBox(height: context.rs(18)),
        _BillDetailsCard(overview: overview),
        SizedBox(height: context.rs(22)),
        _PaymentHistoryCard(
          record: latestPayment,
          fallbackPlan: overview?.planName ?? 'Memuat paket...',
          fallbackSpeed: 'Paket ${overview?.speed ?? '--'}',
          fallbackAmount: overview?.monthlyPrice ?? '--',
          onTapHeader: history.isEmpty
              ? null
              : () => _showAllHistorySheet(context, history),
        ),
      ],
    );
  }

  Future<void> _showPaymentMethodSheet(
    BuildContext context,
    CustomerOverview overview,
  ) async {
    final method = await showModalBottomSheet<CustomerPaymentMethod>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.customerPanel,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.rs(20)),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.rs(23),
            context.rs(19),
            context.rs(23),
            context.rs(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih cara bayar',
                style: TextStyle(
                  color: AppColors.customerNavy,
                  fontSize: context.rs(16),
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: context.rs(4)),
              Text(
                'Total ${overview.monthlyPrice} · ${overview.billingTitle}',
                style: TextStyle(
                  color: const Color(0xD9473636),
                  fontSize: context.rs(12),
                ),
              ),
              SizedBox(height: context.rs(18)),
              _PaymentMethodTile(
                icon: Icons.account_balance_rounded,
                title: 'Transfer Bank (Virtual Account)',
                subtitle: 'Dikonfirmasi otomatis',
                onTap: () => Navigator.pop(
                  sheetContext,
                  CustomerPaymentMethod.virtualAccount,
                ),
              ),
              SizedBox(height: context.rs(12)),
              _PaymentMethodTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'E-Wallet',
                subtitle: 'Dikonfirmasi otomatis',
                onTap: () => Navigator.pop(
                  sheetContext,
                  CustomerPaymentMethod.ewallet,
                ),
              ),
              SizedBox(height: context.rs(12)),
              _PaymentMethodTile(
                icon: Icons.storefront_outlined,
                title: 'Minimarket',
                subtitle: 'Bayar di kasir dengan kode',
                onTap: () => Navigator.pop(
                  sheetContext,
                  CustomerPaymentMethod.minimarket,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (method != null && context.mounted) {
      await _showCompletePaymentSheet(context, overview, method);
    }
  }

  Future<void> _showCompletePaymentSheet(
    BuildContext context,
    CustomerOverview overview,
    CustomerPaymentMethod method,
  ) async {
    final (instruction, codeLabel, codeValue) = switch (method) {
      CustomerPaymentMethod.virtualAccount => (
        'Bayar ${overview.monthlyPrice} sebelum ${overview.dueDate} dengan nomor ini.',
        'Nomor Virtual Account',
        '8808 1234 5678 9012',
      ),
      CustomerPaymentMethod.ewallet => (
        'Bayar ${overview.monthlyPrice} sebelum ${overview.dueDate} dengan nomor ini.',
        'Kode pembayaran e-wallet',
        '8808 1234 5678 9012',
      ),
      CustomerPaymentMethod.minimarket => (
        'Bayar ${overview.monthlyPrice} sebelum ${overview.dueDate} dengan menunjukkan kode ini ke kasir.',
        'Kode pembayaran',
        'SLU 2610 0012345',
      ),
    };

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.customerPanel,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.rs(20)),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.rs(23),
            context.rs(19),
            context.rs(23),
            context.rs(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.rs(8)),
                child: Text(
                  'Selesaikan pembayaran',
                  style: TextStyle(
                    color: AppColors.customerNavy,
                    fontSize: context.rs(16),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(height: context.rs(4)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.rs(8)),
                child: Text(
                  instruction,
                  style: TextStyle(
                    color: const Color(0xD9473636),
                    fontSize: context.rs(11),
                  ),
                ),
              ),
              SizedBox(height: context.rs(14)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.rs(20),
                  vertical: context.rs(10),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.rs(20)),
                  border: Border.all(color: const Color(0xFFD5D5D5)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            codeLabel,
                            style: TextStyle(
                              color: const Color(0xFF707070),
                              fontSize: context.rs(10),
                            ),
                          ),
                          SizedBox(height: context.rs(3)),
                          Text(
                            codeValue,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: context.rs(15),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: context.rs(10)),
                    InkWell(
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: codeValue));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Kode pembayaran disalin'),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.rs(16),
                          vertical: context.rs(5),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7B8C92),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Salin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.rs(10),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.rs(16)),
              SizedBox(
                width: double.infinity,
                height: context.rs(38),
                child: ElevatedButton(
                  onPressed: () {
                    context.read<CustomerOverviewCubit>().submitPayment(method);
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Pembayaran dikirim, menunggu konfirmasi admin.',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.customerNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.rs(22)),
                    ),
                  ),
                  child: Text(
                    'Saya sudah bayar',
                    style: TextStyle(
                      fontSize: context.rs(15),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.rs(10)),
              SizedBox(
                width: double.infinity,
                height: context.rs(38),
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.customerNavy,
                    side: const BorderSide(color: AppColors.customerNavy),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.rs(22)),
                    ),
                  ),
                  child: Text(
                    'Tutup',
                    style: TextStyle(
                      fontSize: context.rs(15),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, CustomerOverview overview) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Bukti Pembayaran'),
        content: Text(
          '${overview.billingTitle}\n'
          'Paket: ${overview.planName} (${overview.speed})\n'
          'Total: ${overview.monthlyPrice}\n'
          'Status: Lunas',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAllHistorySheet(
    BuildContext context,
    List<CustomerPaymentRecord> history,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.customerPanel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.rs(20)),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.rs(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat Pembayaran',
                style: TextStyle(
                  color: AppColors.customerNavy,
                  fontSize: context.rs(18),
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: context.rs(14)),
              for (final item in history) ...[
                Container(
                  padding: EdgeInsets.all(context.rs(14)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.rs(14)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: context.rs(42),
                        height: context.rs(42),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCEECDC),
                          borderRadius: BorderRadius.circular(context.rs(12)),
                        ),
                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: const Color(0xFF28954F),
                          size: context.rs(22),
                        ),
                      ),
                      SizedBox(width: context.rs(14)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.planName} · ${item.period}',
                              style: TextStyle(
                                fontSize: context.rs(13),
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              item.speed,
                              style: TextStyle(
                                fontSize: context.rs(11),
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF8CABC1),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        item.amount,
                        style: TextStyle(
                          fontSize: context.rs(14),
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.rs(10)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BillSummaryCard extends StatelessWidget {
  final CustomerOverview? overview;
  final VoidCallback? onPayTap;
  final VoidCallback? onDownloadReceiptTap;

  const _BillSummaryCard({
    required this.overview,
    required this.onPayTap,
    required this.onDownloadReceiptTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = overview?.billStatus ?? CustomerBillStatus.unpaid;
    final (badgeLabel, badgeBg, badgeFg) = switch (status) {
      CustomerBillStatus.unpaid => (
        'Belum Dibayar',
        const Color(0xFFF0C9A7),
        const Color(0xFFBD5E0A),
      ),
      CustomerBillStatus.pendingConfirmation => (
        'Menunggu Konfirmasi',
        AppColors.customerPanel,
        AppColors.customerNavy,
      ),
      CustomerBillStatus.paid => (
        'Lunas',
        AppColors.customerPanel,
        AppColors.customerNavy,
      ),
    };

    final subtitle = status == CustomerBillStatus.pendingConfirmation
        ? 'Pembayaran sedang dicek.'
        : 'Jatuh tempo ${overview?.dueDate ?? 'memuat...'}';

    return Container(
      padding: EdgeInsets.fromLTRB(
        context.rs(17),
        context.rs(12),
        context.rs(17),
        context.rs(15),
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
                  overview?.billingTitle ?? 'Tagihan bulan ini',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: context.rs(12),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.rs(10),
                  vertical: context.rs(2),
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    color: badgeFg,
                    fontSize: context.rs(11),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.rs(6)),
          Text(
            overview?.monthlyPrice ?? '--',
            style: TextStyle(
              color: Colors.white,
              fontSize: context.rs(26),
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: context.rs(2)),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: context.rs(11),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.rs(14)),
          SizedBox(
            width: double.infinity,
            height: context.rs(36),
            child: switch (status) {
              CustomerBillStatus.unpaid => ElevatedButton(
                onPressed: onPayTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.customerNavy,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.rs(22)),
                  ),
                ),
                child: Text(
                  'Bayar sekarang',
                  style: TextStyle(
                    fontSize: context.rs(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CustomerBillStatus.pendingConfirmation => ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  disabledBackgroundColor: const Color(0xFF7B8C92),
                  disabledForegroundColor: const Color(0xFFDBDBDB),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.rs(22)),
                  ),
                ),
                child: Text(
                  'Menunggu konfirmasi',
                  style: TextStyle(
                    fontSize: context.rs(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CustomerBillStatus.paid => ElevatedButton(
                onPressed: onDownloadReceiptTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.customerNavy,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.rs(22)),
                  ),
                ),
                child: Text(
                  'Unduh bukti bayar',
                  style: TextStyle(
                    fontSize: context.rs(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _BillDetailsCard extends StatelessWidget {
  final CustomerOverview? overview;
  const _BillDetailsCard({required this.overview});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Periode layanan', overview?.servicePeriod ?? '--', false),
      (
        'Paket',
        '${overview?.planName ?? '--'} • ${overview?.speed ?? '--'}',
        false,
      ),
      ('Harga paket', overview?.monthlyPrice ?? '--', false),
      ('Total tagihan', overview?.monthlyPrice ?? '--', true),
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rincian Tagihan',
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
                      fontSize: context.rs(rows[i].$3 ? 16 : 14),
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

class _PaymentHistoryCard extends StatelessWidget {
  final CustomerPaymentRecord? record;
  final String fallbackPlan;
  final String fallbackSpeed;
  final String fallbackAmount;
  final VoidCallback? onTapHeader;

  const _PaymentHistoryCard({
    required this.record,
    required this.fallbackPlan,
    required this.fallbackSpeed,
    required this.fallbackAmount,
    this.onTapHeader,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(context.rs(14)),
    child: Material(
      color: Colors.white,
      child: Column(
        children: [
          InkWell(
            onTap: onTapHeader,
            child: Container(
              height: context.rs(37),
              padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
              color: AppColors.customerNavy,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Riwayat Pembayaran',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: context.rs(16),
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
          ),
          Container(
            constraints: BoxConstraints(minHeight: context.rs(72)),
            padding: EdgeInsets.symmetric(
              horizontal: context.rs(18),
              vertical: context.rs(12),
            ),
            child: Row(
              children: [
                Container(
                  width: context.rs(45),
                  height: context.rs(45),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCEECDC),
                    borderRadius: BorderRadius.circular(context.rs(12)),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: const Color(0xFF28954F),
                    size: context.rs(25),
                  ),
                ),
                SizedBox(width: context.rs(18)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record?.planName ?? fallbackPlan,
                        style: TextStyle(
                          fontSize: context.rs(14),
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        record?.speed ?? fallbackSpeed,
                        style: TextStyle(
                          fontSize: context.rs(12),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8CABC1),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  record?.amount ?? fallbackAmount,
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
  );
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(context.rs(12)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.rs(12)),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.rs(20),
          vertical: context.rs(10),
        ),
        child: Row(
          children: [
            Container(
              width: context.rs(32),
              height: context.rs(32),
              decoration: BoxDecoration(
                color: AppColors.customerNavy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: context.rs(18)),
            ),
            SizedBox(width: context.rs(22)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: context.rs(12),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.rs(2)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFF707070),
                      fontSize: context.rs(10),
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
