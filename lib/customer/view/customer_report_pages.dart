import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';
import '../bloc/customer_report_cubit.dart';

class CustomerReportListPage extends StatelessWidget {
  final VoidCallback onAdd;
  const CustomerReportListPage({super.key, required this.onAdd});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<CustomerReportCubit, CustomerReportState>(
    builder: (context, state) {
      final cubit = context.read<CustomerReportCubit>();
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.rs(20),
              context.rs(20),
              context.rs(20),
              context.rs(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(context.rs(16)),
                    child: InkWell(
                      onTap: onAdd,
                      borderRadius: BorderRadius.circular(context.rs(16)),
                      child: SizedBox(
                        height: context.rs(48),
                        child: Row(
                          children: [
                            SizedBox(
                              width: context.rs(48),
                              child: const Icon(
                                Icons.add,
                                color: AppColors.customerNavy,
                              ),
                            ),
                            const Expanded(
                              child: Text(
                                'Tambahkan laporan baru..',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9A9898),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: context.rs(12)),
                _SquareButton(
                  icon: Icons.search,
                  onTap: () => _showSearch(context, cubit),
                ),
              ],
            ),
          ),
          SizedBox(
            height: context.rs(38),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: context.rs(20)),
              children: ['Semua', 'Diproses', 'Selesai', 'Dibatalkan'].map((
                filter,
              ) {
                final selected = state.filter == filter;
                return Padding(
                  padding: EdgeInsets.only(right: context.rs(8)),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    onSelected: (_) => cubit.setFilter(filter),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF9A9898),
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                    selectedColor: AppColors.customerNavy,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? AppColors.customerNavy
                          : const Color(0xFFD5D5D5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.rs(12)),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: context.rs(9)),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: context.rs(12)),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Laporan belum dapat dimuat.'),
                        TextButton(
                          onPressed: cubit.load,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                : state.visible.isEmpty
                ? _EmptyReports(onAdd: onAdd)
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      context.rs(20),
                      0,
                      context.rs(20),
                      context.rs(16),
                    ),
                    itemCount: state.visible.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: context.rs(14)),
                    itemBuilder: (context, index) => _ReportTile(
                      report: state.visible[index],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CustomerReportDetailPage(
                            report: state.visible[index],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      );
    },
  );

  void _showSearch(BuildContext context, CustomerReportCubit cubit) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final controller = TextEditingController(text: cubit.state.query);
        return AlertDialog(
          title: const Text('Cari laporan'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Nomor tiket atau judul',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                cubit.search('');
                Navigator.pop(dialogContext);
              },
              child: const Text('Hapus'),
            ),
            FilledButton(
              onPressed: () {
                cubit.search(controller.text);
                Navigator.pop(dialogContext);
              },
              child: const Text('Cari'),
            ),
          ],
        );
      },
    );
  }
}

class _ReportTile extends StatelessWidget {
  final CustomerReport report;
  final VoidCallback onTap;
  const _ReportTile({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = _statusStyle(report.status);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.rs(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.rs(14)),
        child: Container(
          constraints: BoxConstraints(minHeight: context.rs(82)),
          padding: EdgeInsets.symmetric(
            horizontal: context.rs(22),
            vertical: context.rs(12),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.rs(14)),
            border: Border.all(color: const Color(0xFFD5D5D5)),
          ),
          child: Row(
            children: [
              Container(
                width: context.rs(46),
                height: context.rs(46),
                decoration: BoxDecoration(
                  color: AppColors.customerNavy,
                  borderRadius: BorderRadius.circular(context.rs(25)),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: Colors.white,
                  size: context.rs(27),
                ),
              ),
              SizedBox(width: context.rs(20)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      report.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: context.rs(12),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '#${report.id} - ${_shortDate(report.createdAt)}',
                      style: TextStyle(
                        color: const Color(0xFF707070),
                        fontSize: context.rs(10),
                      ),
                    ),
                    SizedBox(height: context.rs(3)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.rs(7),
                        vertical: context.rs(3),
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: context.rs(6), color: fg),
                          SizedBox(width: context.rs(4)),
                          Text(
                            label,
                            style: TextStyle(
                              color: fg,
                              fontSize: context.rs(8),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.rs(8)),
              Container(
                width: context.rs(24),
                height: context.rs(24),
                decoration: const BoxDecoration(
                  color: AppColors.customerPanel,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right,
                  size: context.rs(19),
                  color: AppColors.customerNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyReports extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyReports({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(context.rs(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.headset_mic_rounded,
            size: context.rs(80),
            color: AppColors.customerNavy,
          ),
          SizedBox(height: context.rs(12)),
          Text(
            'Belum ada laporan',
            style: TextStyle(
              fontSize: context.rs(20),
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          SizedBox(height: context.rs(8)),
          const Text(
            'Kalau ada kendala internet atau tagihan, laporkan di sini dan pantau penanganannya.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF616161), fontSize: 12),
          ),
          SizedBox(height: context.rs(18)),
          FilledButton(
            onPressed: onAdd,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.customerNavy,
            ),
            child: const Text('Buat laporan pertama'),
          ),
        ],
      ),
    ),
  );
}

class CustomerCreateReportPage extends StatefulWidget {
  const CustomerCreateReportPage({super.key});

  @override
  State<CustomerCreateReportPage> createState() =>
      _CustomerCreateReportPageState();
}

class _CustomerCreateReportPageState extends State<CustomerCreateReportPage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _photos = <String>[];
  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.customerNavy,
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.customerBlue, AppColors.customerNavy],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: context.rs(72),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      'Buat Laporan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.rs(23),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.customerPanelAlt,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(52)),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Form(
                        key: _formKey,
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            context.rs(29),
                            context.rs(30),
                            context.rs(29),
                            context.rs(18),
                          ),
                          children: [
                            Text(
                              'Ceritakan Masalahnya',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: context.rs(23),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: context.rs(6)),
                            const Text(
                              'Semakin jelas, semakin cepat teknisi dapat mengatasinya!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF616161),
                                fontSize: 11,
                              ),
                            ),
                            SizedBox(height: context.rs(25)),
                            _FormLabel(label: 'Judul Laporan'),
                            TextFormField(
                              controller: _title,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Judul wajib diisi'
                                  : null,
                              decoration: const InputDecoration(
                                hintText:
                                    'Contoh: WiFi selalu putus tiap malam',
                                hintStyle: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9A9898),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFFD5D5D5),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFFD5D5D5),
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 13,
                                ),
                              ),
                            ),
                            SizedBox(height: context.rs(21)),
                            _FormLabel(label: 'Penjelasan'),
                            TextFormField(
                              controller: _description,
                              minLines: 4,
                              maxLines: 4,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Penjelasan wajib diisi'
                                  : null,
                              decoration: const InputDecoration(
                                hintText: 'Sejak kapan terjadi, seberapa sering, dan lampu router yang menyala (misalnya LOS merah).',
                                hintStyle: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9A9898),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFFD5D5D5),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFFD5D5D5),
                                  ),
                                ),
                                contentPadding: EdgeInsets.all(16),
                              ),
                            ),
                            SizedBox(height: context.rs(21)),
                            const _FormLabel(label: 'Foto Pendukung'),
                            const Text(
                              'Opsional. Maksimal 2 foto, misalnya lampu router atau kabel yang bermasalah.',
                              style: TextStyle(
                                color: Color(0xFF616161),
                                fontSize: 11,
                              ),
                            ),
                            SizedBox(height: context.rs(12)),
                            Wrap(
                              spacing: context.rs(12),
                              runSpacing: context.rs(12),
                              children: [
                                for (var i = 0; i < _photos.length; i++)
                                  _PhotoPreview(
                                    path: _photos[i],
                                    onRemove: () =>
                                        setState(() => _photos.removeAt(i)),
                                  ),
                                if (_photos.length < 2)
                                  _AddPhotoTile(onTap: _pickPhoto),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.rs(29),
                        context.rs(5),
                        context.rs(29),
                        context.rs(24),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: context.rs(42),
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.customerNavy,
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'Kirim laporan',
                            style: TextStyle(fontWeight: FontWeight.w700),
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
    ),
  );

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file != null && mounted) setState(() => _photos.add(file.path));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Foto tidak dapat dibuka')));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      CustomerReport(
        id: '',
        title: _title.text.trim(),
        description: _description.text.trim(),
        createdAt: DateTime.now(),
        status: CustomerReportStatus.diproses,
        photos: List.unmodifiable(_photos),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;
  const _FormLabel({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.rs(7)),
    child: Text(
      label,
      style: TextStyle(
        color: AppColors.customerNavy,
        fontSize: context.rs(19),
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _PhotoPreview extends StatelessWidget {
  final String path;
  final VoidCallback onRemove;
  const _PhotoPreview({required this.path, required this.onRemove});

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(context.rs(20)),
        child: Image.file(
          File(path),
          width: context.rs(120),
          height: context.rs(120),
          fit: BoxFit.cover,
        ),
      ),
      Positioned(
        right: -5,
        top: -5,
        child: IconButton.filled(
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            minimumSize: const Size(30, 30),
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    ],
  );
}

class _AddPhotoTile extends StatelessWidget {
  final VoidCallback onTap;
  const _AddPhotoTile({required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(context.rs(24)),
    child: CustomPaint(
      foregroundPainter: const _DashedBorderPainter(
        color: AppColors.customerNavy,
      ),
      child: Container(
        width: context.rs(120),
        height: context.rs(120),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.rs(24)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt,
              color: AppColors.customerNavy,
              size: context.rs(37),
            ),
            SizedBox(height: context.rs(4)),
            Text(
              'Tambah',
              style: TextStyle(
                color: AppColors.customerNavy,
                fontSize: context.rs(14),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  const _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
      );
    for (final metric in path.computeMetrics()) {
      var offset = 0.0;
      while (offset < metric.length) {
        final end = (offset + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(offset, end), paint);
        offset += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PhotoPlaceholder extends StatelessWidget {
  final String label;
  const _PhotoPlaceholder({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    width: context.rs(150),
    height: context.rs(135),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.customerNavy,
      borderRadius: BorderRadius.circular(context.rs(24)),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: Colors.white,
        fontSize: context.rs(18),
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class CustomerReportDetailPage extends StatelessWidget {
  final CustomerReport report;
  const CustomerReportDetailPage({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final (status, fg, bg) = _statusStyle(report.status);
    return Scaffold(
      backgroundColor: AppColors.customerNavy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.customerBlue, AppColors.customerNavy],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: context.rs(72),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        'Detail Laporan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: context.rs(23),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    context.rs(18),
                    context.rs(22),
                    context.rs(18),
                    context.rs(24),
                  ),
                  children: [
                    _DetailSection(
                      title: 'Informasi Laporan',
                      children: [
                        _DetailField(
                          label: 'Nomor Tiket',
                          icon: Icons.confirmation_number_outlined,
                          value: '#${report.id}',
                        ),
                        _DetailField(
                          label: 'Judul Laporan',
                          icon: Icons.notes_rounded,
                          value: report.title,
                        ),
                        _DetailField(
                          label: 'Dibuat Pada',
                          icon: Icons.calendar_month_outlined,
                          value: _fullDate(report.createdAt),
                        ),
                        _DetailField(
                          label: 'Status',
                          icon: Icons.flag_outlined,
                          value: status,
                          valueColor: fg,
                          valueBackground: bg,
                        ),
                      ],
                    ),
                    SizedBox(height: context.rs(20)),
                    _DetailSection(
                      title: 'Deskripsi Masalah',
                      children: [
                        const Text(
                          'Penjelasan',
                          style: TextStyle(
                            color: Color(0xFF616161),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: context.rs(7)),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(context.rs(16)),
                          decoration: BoxDecoration(
                            color: AppColors.customerNavy,
                            borderRadius: BorderRadius.circular(context.rs(25)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                color: Colors.white,
                                size: context.rs(23),
                              ),
                              SizedBox(width: context.rs(18)),
                              Expanded(
                                child: Text(
                                  report.description,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: context.rs(12),
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: context.rs(12)),
                        const Text(
                          'Foto Pendukung',
                          style: TextStyle(
                            color: Color(0xFF616161),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: context.rs(8)),
                        Wrap(
                          spacing: context.rs(12),
                          runSpacing: context.rs(12),
                          children: report.photos.isEmpty
                              ? const [
                                  _PhotoPlaceholder(label: 'Foto 1'),
                                  _PhotoPlaceholder(label: 'Foto 2'),
                                ]
                              : [
                                  for (final photo in report.photos)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        context.rs(20),
                                      ),
                                      child: Image.file(
                                        File(photo),
                                        width: context.rs(150),
                                        height: context.rs(135),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                ],
                        ),
                      ],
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

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _DetailSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      context.rs(18),
      context.rs(24),
      context.rs(18),
      context.rs(18),
    ),
    decoration: BoxDecoration(
      color: AppColors.customerPanel,
      borderRadius: BorderRadius.circular(context.rs(36)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.black,
            fontSize: context.rs(18),
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: context.rs(14)),
        ...children,
      ],
    ),
  );
}

class _DetailField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final Color? valueColor;
  final Color? valueBackground;
  const _DetailField({
    required this.label,
    required this.icon,
    required this.value,
    this.valueColor,
    this.valueBackground,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.rs(8)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF616161),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: context.rs(5)),
        Container(
          constraints: BoxConstraints(minHeight: context.rs(46)),
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: context.rs(14),
            vertical: context.rs(11),
          ),
          decoration: BoxDecoration(
            color: valueBackground ?? AppColors.customerNavy,
            borderRadius: BorderRadius.circular(context.rs(26)),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: valueColor ?? Colors.white,
                size: context.rs(22),
              ),
              SizedBox(width: context.rs(20)),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: valueColor ?? Colors.white,
                    fontSize: context.rs(12),
                    fontWeight: FontWeight.w700,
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

(String, Color, Color) _statusStyle(CustomerReportStatus status) =>
    switch (status) {
      CustomerReportStatus.diproses => (
        'Diproses',
        const Color(0xFFBD5E0A),
        const Color(0xFFF0C9A7),
      ),
      CustomerReportStatus.selesai => (
        'Selesai',
        const Color(0xFF15803D),
        const Color(0xFFCEECDC),
      ),
      CustomerReportStatus.dibatalkan => (
        'Dibatalkan',
        const Color(0xFFB91C1C),
        const Color(0xFFFFC7C2),
      ),
    };

String _shortDate(DateTime date) => '${date.day} ${_month(date.month)}';

String _fullDate(DateTime date) {
  const weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${_month(date.month)} ${date.year}, ${date.hour.toString().padLeft(2, '0')}.${date.minute.toString().padLeft(2, '0')}';
}

String _month(int month) => const [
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
][month - 1];

class _SquareButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SquareButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(context.rs(16)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.rs(16)),
      child: SizedBox(
        width: context.rs(50),
        height: context.rs(48),
        child: Icon(icon, color: AppColors.customerNavy),
      ),
    ),
  );
}
