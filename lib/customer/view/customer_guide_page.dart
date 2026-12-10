import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';

class _GuideItem {
  final String question;
  final List<String> steps;

  const _GuideItem({required this.question, required this.steps});
}

const List<_GuideItem> _guideItems = [
  _GuideItem(
    question: 'Internet terasa lambat, apa yang harus dilakukan?',
    steps: [
      'Cabut kabel listrik router',
      'Tunggu 30 detik, lalu colok kembali',
      'Tunggu sekitar 2 menit sampai semua lampu normal',
      'Coba lagi dari dekat router',
      'Kalau masih lambat, buat laporan supaya tim kami dapat memeriksanya',
    ],
  ),
  _GuideItem(
    question: 'Lampu indikator LOS di router menyala merah, kenapa ya?',
    steps: [
      'Periksa kabel fiber optik yang terhubung ke router apakah tertekuk atau longgar',
      'Pastikan kabel patch cord terpasang kencang di port PON/OPTICAL',
      'Restart router dengan mencabut daya selama 30 detik',
      'Jika lampu LOS tetap merah berkedip, segera buat laporan agar teknisi memeriksa jalur',
    ],
  ),
  _GuideItem(
    question: 'WiFi tidak muncul di HP atau laptop, bagaimana mengatasinya?',
    steps: [
      'Pastikan lampu Power dan WLAN pada router menyala hijau',
      'Matikan lalu nyalakan kembali WiFi pada perangkat Anda',
      'Coba hubungkan perangkat lain untuk memastikan jaringan aktif',
      'Jika masih tidak muncul, buat laporan untuk pemeriksaan perangkat',
    ],
  ),
  _GuideItem(
    question: 'Bagaimana cara membayar tagihan bulanan lewat aplikasi?',
    steps: [
      'Buka menu Tagihan di navigasi bawah aplikasi',
      'Tekan tombol Bayar sekarang pada kartu tagihan bulan berjalan',
      'Pilih metode Transfer Bank (VA), E-Wallet, atau Minimarket',
      'Salin nomor atau kode pembayaran lalu selesaikan transaksi dan tekan Saya sudah bayar',
    ],
  ),
  _GuideItem(
    question: 'Apakah saya bisa mengubah paket atau jadwal kunjungan teknisi?',
    steps: [
      'Buka menu Laporan melalui navigasi bawah',
      'Tekan Tambahkan laporan baru.. dan tulis permintaan ubah paket atau jadwal',
      'Pastikan nomor telepon di menu Profil aktif agar tim kami mudah menghubungi Anda',
    ],
  ),
];

/// Konten halaman Panduan pelanggan (pencarian + akordeon langkah + CTA laporan).
class CustomerGuideContent extends StatefulWidget {
  final VoidCallback onCreateReport;

  const CustomerGuideContent({super.key, required this.onCreateReport});

  @override
  State<CustomerGuideContent> createState() => _CustomerGuideContentState();
}

class _CustomerGuideContentState extends State<CustomerGuideContent> {
  final _searchController = TextEditingController();
  int? _expandedIndex;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _guideItems
        : _guideItems
              .where(
                (item) =>
                    item.question.toLowerCase().contains(q) ||
                    item.steps.any((step) => step.toLowerCase().contains(q)),
              )
              .toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.rs(21),
        context.rs(20),
        context.rs(20),
        context.rs(24),
      ),
      children: [
        Container(
          height: context.rs(46),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(context.rs(16)),
            border: Border.all(color: const Color(0xFFD5D5D5)),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            style: TextStyle(fontSize: context.rs(12), color: Colors.black),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: context.rs(13)),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: const Color(0xFF9A9898),
                size: context.rs(24),
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF9A9898),
                        size: 18,
                      ),
                    ),
              hintText: 'Cari informasi, misalnya: internet lambat',
              hintStyle: TextStyle(
                color: const Color(0xFF9A9898),
                fontSize: context.rs(12),
              ),
            ),
          ),
        ),
        SizedBox(height: context.rs(16)),
        if (filtered.isEmpty)
          Container(
            padding: EdgeInsets.all(context.rs(20)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(context.rs(16)),
              border: Border.all(color: const Color(0xFFD5D5D5)),
            ),
            child: Text(
              'Tidak ada panduan yang cocok dengan "$_query".',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF616161),
                fontSize: context.rs(12),
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            _GuideAccordionCard(
              item: filtered[i],
              expanded: _expandedIndex == i,
              onToggle: () => setState(
                () => _expandedIndex = _expandedIndex == i ? null : i,
              ),
              onCreateReport: widget.onCreateReport,
            ),
            SizedBox(height: context.rs(16)),
          ],
        _BottomHelpBanner(onCreateReport: widget.onCreateReport),
      ],
    );
  }
}

class _GuideAccordionCard extends StatelessWidget {
  final _GuideItem item;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onCreateReport;

  const _GuideAccordionCard({
    required this.item,
    required this.expanded,
    required this.onToggle,
    required this.onCreateReport,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.rs(16)),
      border: Border.all(color: const Color(0xFFD5D5D5)),
    ),
    child: Column(
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(context.rs(16)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.rs(20),
              vertical: context.rs(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: context.rs(12),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: context.rs(12)),
                Container(
                  width: context.rs(23),
                  height: context.rs(23),
                  decoration: const BoxDecoration(
                    color: AppColors.customerPanel,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.customerNavy,
                    size: context.rs(18),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (expanded) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.rs(20),
              0,
              context.rs(20),
              context.rs(16),
            ),
            child: Column(
              children: [
                for (var s = 0; s < item.steps.length; s++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: context.rs(18),
                        height: context.rs(18),
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.customerNavy,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${s + 1}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.rs(11),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: context.rs(10)),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: context.rs(2)),
                          child: Text(
                            item.steps[s],
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: context.rs(11),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (s < item.steps.length - 1) SizedBox(height: context.rs(8)),
                ],
                SizedBox(height: context.rs(14)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.rs(14),
                    vertical: context.rs(9),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.customerPanel,
                    borderRadius: BorderRadius.circular(context.rs(14)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Masalah belum selesai?',
                          style: TextStyle(
                            color: AppColors.customerNavy,
                            fontSize: context.rs(12),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: context.rs(8)),
                      ElevatedButton(
                        onPressed: onCreateReport,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.customerNavy,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: Size(0, context.rs(28)),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.rs(12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(context.rs(12)),
                          ),
                        ),
                        child: Text(
                          'Buat laporan',
                          style: TextStyle(
                            fontSize: context.rs(11),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _BottomHelpBanner extends StatelessWidget {
  final VoidCallback onCreateReport;
  const _BottomHelpBanner({required this.onCreateReport});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.rs(14),
      vertical: context.rs(12),
    ),
    decoration: BoxDecoration(
      color: AppColors.customerNavy,
      borderRadius: BorderRadius.circular(context.rs(14)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tidak menemukan jawabannya?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.rs(11),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: context.rs(2)),
              Text(
                'Ceritakan masalahmu, tim kami bantu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.rs(11),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: context.rs(10)),
        ElevatedButton(
          onPressed: onCreateReport,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.customerNavy,
            elevation: 0,
            minimumSize: Size(0, context.rs(31)),
            padding: EdgeInsets.symmetric(horizontal: context.rs(12)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.rs(12)),
            ),
          ),
          child: Text(
            'Buat laporan',
            style: TextStyle(
              fontSize: context.rs(11),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
