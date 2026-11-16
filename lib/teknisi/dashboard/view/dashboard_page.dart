import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/responsive.dart';
import '../../customer/view/customer_page.dart';
import '../../genie_acs/view/genie_acs_page.dart';
import '../../home/view/home_page.dart';
import '../../profile/view/profile_page.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

/// Shell Android teknisi mengikuti footer pada frame Figma.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final dashboard = context.read<DashboardBloc>();
        return Scaffold(
          backgroundColor: AppColors.customerNavy,
          body: IndexedStack(
            index: state.activeMenu.index,
            children: const [
              HomePage(),
              CustomerPage(),
              GenieAcsPage(),
              ProfilePage(),
            ],
          ),
          bottomNavigationBar: Container(
            color: AppColors.customerNavy,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.rs(11),
                  context.rs(7),
                  context.rs(11),
                  context.rs(7),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _navItem(
                      context,
                      selected: state.activeMenu == TeknisiMenu.beranda,
                      icon: Icons.dashboard_rounded,
                      label: 'Dashboard',
                      onTap: () =>
                          dashboard.add(MenuChanged(TeknisiMenu.beranda)),
                    ),
                    _navItem(
                      context,
                      selected: state.activeMenu == TeknisiMenu.genieAcs,
                      icon: Icons.router_rounded,
                      label: 'GenieACS',
                      onTap: () =>
                          dashboard.add(MenuChanged(TeknisiMenu.genieAcs)),
                    ),
                    _navItem(
                      context,
                      selected: state.activeMenu == TeknisiMenu.customer,
                      icon: Icons.people_rounded,
                      label: 'Customer',
                      onTap: () =>
                          dashboard.add(MenuChanged(TeknisiMenu.customer)),
                    ),
                    _navItem(
                      context,
                      selected: state.activeMenu == TeknisiMenu.profil,
                      icon: Icons.person_rounded,
                      label: 'Profil',
                      onTap: () =>
                          dashboard.add(MenuChanged(TeknisiMenu.profil)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _navItem(
  BuildContext context, {
  required bool selected,
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) => AnimatedContainer(
  duration: const Duration(milliseconds: 220),
  curve: Curves.easeOut,
  width: context.rs(selected ? 140 : 50),
  height: context.rs(50),
  decoration: BoxDecoration(
    color: selected ? AppColors.customerBlue : Colors.white,
    borderRadius: BorderRadius.circular(context.rs(28)),
  ),
  child: Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.rs(28)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selected ? Colors.white : AppColors.customerNavy,
            size: context.rs(24),
          ),
          if (selected) ...[
            SizedBox(width: context.rs(8)),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.rs(12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  ),
);
