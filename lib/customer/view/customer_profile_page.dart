import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/bloc/auth_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';
import '../bloc/customer_report_cubit.dart';

/// Halaman Profil Akun pelanggan lengkap dengan header gradien, avatar overlap,
/// kartu informasi pribadi, tombol ubah nomor telepon, dan tombol keluar.
class CustomerProfileView extends StatelessWidget {
  final String name;
  final String email;

  const CustomerProfileView({
    super.key,
    required this.name,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final overview = context.select<CustomerOverviewCubit, CustomerOverview?>(
      (cubit) => cubit.state,
    );
    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final avatarSize = context.rs(120);
    final headerHeight = context.rs(136);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1389E0), AppColors.primary],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Column(
                  children: [
                    SizedBox(
                      height: headerHeight,
                      child: Padding(
                        padding: EdgeInsets.only(top: context.rs(24)),
                        child: Text(
                          'Profil Akun',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.rs(24),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.customerPanel,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(context.rs(30)),
                            bottom: Radius.circular(context.rs(50)),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            context.rs(22),
                            avatarSize / 2 + context.rs(14),
                            context.rs(22),
                            context.rs(24),
                          ),
                          children: [
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: context.rs(22),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: context.rs(10)),
                            Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.rs(26),
                                  vertical: context.rs(7),
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.customerNavy,
                                  borderRadius: BorderRadius.circular(
                                    context.rs(18),
                                  ),
                                ),
                                child: Text(
                                  'No. pelanggan ${overview?.customerNumber ?? 'SLU-001234'}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: context.rs(13),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: context.rs(20)),
                            _ProfileInfoTile(
                              icon: Icons.router_rounded,
                              label: 'Nama',
                              value: name,
                            ),
                            SizedBox(height: context.rs(7)),
                            _ProfileInfoTile(
                              icon: Icons.alternate_email_rounded,
                              label: 'Email',
                              value: email.isEmpty ? '-' : email,
                            ),
                            SizedBox(height: context.rs(7)),
                            _ProfileInfoTile(
                              icon: Icons.phone_rounded,
                              label: 'Telepon',
                              value:
                                  overview?.phone ?? 'Memuat nomor telepon...',
                              trailing: overview == null
                                  ? null
                                  : Material(
                                      color: AppColors.customerPanel,
                                      borderRadius: BorderRadius.circular(8),
                                      child: InkWell(
                                        onTap: () => _showEditPhoneSheet(
                                          context,
                                          overview.phone,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: context.rs(15),
                                            vertical: context.rs(5),
                                          ),
                                          child: Text(
                                            'Ubah',
                                            style: TextStyle(
                                              color: AppColors.customerNavy,
                                              fontSize: context.rs(10),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                            SizedBox(height: context.rs(7)),
                            _ProfileInfoTile(
                              icon: Icons.location_on_rounded,
                              label: 'Alamat',
                              value: overview?.address ?? 'Memuat alamat...',
                            ),
                            SizedBox(height: context.rs(20)),
                            Container(
                              constraints: BoxConstraints(
                                minHeight: context.rs(50),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: context.rs(18),
                                vertical: context.rs(10),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF7B8C92),
                                borderRadius: BorderRadius.circular(
                                  context.rs(16),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_rounded,
                                    color: Colors.white,
                                    size: context.rs(24),
                                  ),
                                  SizedBox(width: context.rs(14)),
                                  Expanded(
                                    child: Text(
                                      'Nama, email, dan alamat hanya bisa diubah tim kami. Buat laporan bila ada yang perlu dikoreksi.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: context.rs(10),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: context.rs(20)),
                            SizedBox(
                              height: context.rs(42),
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    context.read<AuthCubit>().logout(),
                                icon: Icon(
                                  Icons.logout_rounded,
                                  color: const Color(0xFFB20101),
                                  size: context.rs(22),
                                ),
                                label: Text(
                                  'Keluar',
                                  style: TextStyle(
                                    color: const Color(0xFFB20101),
                                    fontSize: context.rs(16),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFEA1417),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      context.rs(15),
                                    ),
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
                Positioned(
                  top: headerHeight - avatarSize / 2,
                  child: Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.customerNavy,
                      border: Border.all(
                        color: AppColors.customerPanel,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials.isEmpty ? 'U' : initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.rs(38),
                        fontWeight: FontWeight.w700,
                      ),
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

  Future<void> _showEditPhoneSheet(
    BuildContext context,
    String currentPhone,
  ) async {
    final controller = TextEditingController(text: currentPhone);
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.customerPanel,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.rs(20)),
        ),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.rs(22),
              context.rs(16),
              context.rs(22),
              context.rs(22),
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ubah nomor telepon',
                    style: TextStyle(
                      color: AppColors.customerNavy,
                      fontSize: context.rs(16),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: context.rs(4)),
                  Text(
                    'Nomor ini dipakai tim kami untuk menghubungimu, misalnya untuk jadwal teknisi.',
                    style: TextStyle(
                      color: const Color(0xD9473636),
                      fontSize: context.rs(10),
                    ),
                  ),
                  SizedBox(height: context.rs(14)),
                  Text(
                    'Nomor telepon',
                    style: TextStyle(
                      color: AppColors.customerNavy,
                      fontSize: context.rs(10),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.rs(6)),
                  TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(
                      color: const Color(0xFF707070),
                      fontSize: context.rs(15),
                      fontWeight: FontWeight.w700,
                    ),
                    validator: (value) {
                      final cleaned = (value ?? '').trim();
                      if (cleaned.isEmpty) {
                        return 'Nomor telepon wajib diisi';
                      }
                      if (cleaned.replaceAll(RegExp(r'\D'), '').length < 8) {
                        return 'Nomor telepon minimal 8 digit';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: context.rs(18),
                        vertical: context.rs(10),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.rs(14)),
                        borderSide: const BorderSide(color: Color(0xFF707070)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.rs(14)),
                        borderSide: const BorderSide(color: Color(0xFF707070)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.rs(14)),
                        borderSide: const BorderSide(
                          color: AppColors.customerNavy,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: context.rs(16)),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: context.rs(38),
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.customerNavy,
                              side: const BorderSide(
                                color: AppColors.customerNavy,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.rs(14),
                                ),
                              ),
                            ),
                            child: Text(
                              'Batal',
                              style: TextStyle(
                                fontSize: context.rs(15),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: context.rs(14)),
                      Expanded(
                        child: SizedBox(
                          height: context.rs(38),
                          child: ElevatedButton(
                            onPressed: () {
                              if (!formKey.currentState!.validate()) return;
                              context.read<CustomerOverviewCubit>().updatePhone(
                                controller.text,
                              );
                              Navigator.pop(sheetContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Nomor telepon berhasil diperbarui',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.customerNavy,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.rs(14),
                                ),
                              ),
                            ),
                            child: Text(
                              'Simpan',
                              style: TextStyle(
                                fontSize: context.rs(15),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: context.rs(48)),
    padding: EdgeInsets.symmetric(
      horizontal: context.rs(12),
      vertical: context.rs(8),
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.rs(12)),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.primary, size: context.rs(22)),
        SizedBox(width: context.rs(18)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: const Color(0xFF707070),
                  fontSize: context.rs(10),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: context.rs(2)),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: context.rs(11),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: context.rs(8)),
          trailing!,
        ],
      ],
    ),
  );
}
