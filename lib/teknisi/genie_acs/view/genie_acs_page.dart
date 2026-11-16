import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/responsive.dart';
import '../../../core/widgets/page_header.dart';
import '../bloc/genie_acs_cubit.dart';

class GenieAcsPage extends StatefulWidget {
  const GenieAcsPage({super.key});

  @override
  State<GenieAcsPage> createState() => _GenieAcsPageState();
}

class _GenieAcsPageState extends State<GenieAcsPage> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  String _filter = 'Semua';
  String _query = '';

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.customerBlue, AppColors.primary],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<GenieAcsCubit, GenieAcsState>(
          builder: (context, state) {
            final devices = state.devices.where((device) {
              final statusMatch =
                  _filter == 'Semua' ||
                  (_filter == 'Online' && device.online) ||
                  (_filter == 'Offline' && !device.online);
              final query = _query.toLowerCase();
              final searchMatch =
                  query.isEmpty ||
                  device.model.toLowerCase().contains(query) ||
                  device.serial.toLowerCase().contains(query) ||
                  device.customer.toLowerCase().contains(query);
              return statusMatch && searchMatch;
            }).toList();

            return Column(
              children: [
                SizedBox(height: context.rs(26)),
                const PageHeader(title: 'GenieACS'),
                SizedBox(height: context.rs(28)),
                _serverSummary(context, state),
                SizedBox(height: context.rs(20)),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.customerPanel,
                          AppColors.customerBlue,
                        ],
                        stops: [0.72, 1],
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(context.rs(30)),
                        bottom: const Radius.circular(50),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      context.rs(18),
                      context.rs(20),
                      context.rs(18),
                      context.rs(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _search,
                          onChanged: (value) =>
                              setState(() => _query = value.trim()),
                          decoration: InputDecoration(
                            hintText: 'Cari perangkat atau customer',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Hapus pencarian',
                                    onPressed: () {
                                      _search.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                        SizedBox(height: context.rs(12)),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['Semua', 'Online', 'Offline'].map((
                              filter,
                            ) {
                              final selected = _filter == filter;
                              return Padding(
                                padding: EdgeInsets.only(right: context.rs(8)),
                                child: ChoiceChip(
                                  label: Text(filter),
                                  selected: selected,
                                  onSelected: (_) =>
                                      setState(() => _filter = filter),
                                  selectedColor: AppColors.customerNavy,
                                  backgroundColor: Colors.white,
                                  checkmarkColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : AppColors.customerNavy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  shape: const StadiumBorder(
                                    side: BorderSide.none,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: context.rs(8)),
                        Row(
                          children: [
                            Text('Perangkat', style: AppStyles.h3),
                            const Spacer(),
                            Text(
                              '${devices.length} perangkat',
                              style: AppStyles.caption,
                            ),
                          ],
                        ),
                        SizedBox(height: context.rs(10)),
                        Expanded(
                          child: devices.isEmpty
                              ? _emptyState()
                              : Scrollbar(
                                  controller: _scroll,
                                  thumbVisibility: true,
                                  child: ListView.separated(
                                    controller: _scroll,
                                    padding: EdgeInsets.only(
                                      bottom: context.rs(12),
                                    ),
                                    itemCount: devices.length,
                                    separatorBuilder: (_, _) =>
                                        SizedBox(height: context.rs(10)),
                                    itemBuilder: (context, index) =>
                                        _deviceCard(context, devices[index]),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _serverSummary(BuildContext context, GenieAcsState state) {
    final offline = state.devices.length - state.onlineCount;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rs(18)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.rs(16)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.rs(24)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x180B4C7C),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: context.rs(48),
              height: context.rs(48),
              decoration: BoxDecoration(
                color: AppColors.infoBg,
                borderRadius: BorderRadius.circular(context.rs(16)),
              ),
              child: const Icon(
                Icons.cloud_done_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            SizedBox(width: context.rs(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GenieACS Server',
                    style: TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${state.onlineCount} online · $offline offline',
                    style: TextStyle(
                      color: AppColors.customerNavy,
                      fontSize: context.rs(16),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: AppColors.success),
                  SizedBox(width: 6),
                  Text(
                    'Aktif',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

  Widget _deviceCard(BuildContext context, AcsDevice device) {
    final statusColor = device.online ? AppColors.success : AppColors.textGrey;
    final statusBg = device.online ? AppColors.successBg : AppColors.background;
    return Container(
      padding: EdgeInsets.all(context.rs(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.rs(22)),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: context.rs(44),
                height: context.rs(44),
                decoration: BoxDecoration(
                  color: AppColors.infoBg,
                  borderRadius: BorderRadius.circular(context.rs(14)),
                ),
                child: const Icon(
                  Icons.router_rounded,
                  color: AppColors.customerNavy,
                ),
              ),
              SizedBox(width: context.rs(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.model,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.h3,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      device.serial,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.caption,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  device.online ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: context.rs(56), top: context.rs(10)),
            child: Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 16,
                  color: AppColors.textGrey,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    device.customer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (device.online)
                  TextButton.icon(
                    onPressed: () => _confirmReboot(context, device),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Reboot'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.customerNavy,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReboot(BuildContext context, AcsDevice device) async {
    final shouldReboot = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reboot perangkat?'),
        content: Text('Perangkat ${device.serial} akan dimulai ulang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reboot'),
          ),
        ],
      ),
    );
    if (shouldReboot != true || !context.mounted) return;
    context.read<GenieAcsCubit>().reboot(device.serial);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reboot ${device.serial} belum terhubung ke API GenieACS.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
      ),
    );
  }

  Widget _emptyState() => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.router_outlined, size: 44, color: AppColors.textGrey),
          SizedBox(height: 10),
          Text('Perangkat tidak ditemukan', style: AppStyles.h3),
          SizedBox(height: 4),
          Text(
            'Coba ubah filter atau kata pencarian.',
            textAlign: TextAlign.center,
            style: AppStyles.caption,
          ),
        ],
      ),
    ),
  );
}
