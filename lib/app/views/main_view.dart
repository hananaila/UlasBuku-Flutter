import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../theme/app_colors.dart';
import 'book_list_view.dart';
import 'profile_view.dart';
import 'search_view.dart';

// Halaman utama yang membungkus navigasi tab Beranda, Cari, dan Profil
class MainView extends GetView<BookController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activeIndex = controller.activeTabIndex.value;
      final activeTab = MainTab.values[activeIndex];

      return Scaffold(
        backgroundColor: AppColors.pureWhite,
        // Menampilkan halaman sesuai tab yang sedang dipilih
        body: switch (activeTab) {
          MainTab.katalog => const BookListView(),
          MainTab.search => const SearchView(),
          MainTab.profil => const ProfileView(),
        },
        // Menu navigasi bawah
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.pureWhite,
            border: Border(
              top: BorderSide(color: AppColors.borderSubtle, width: 1),
            ),
          ),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: AppColors.pureWhite,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              indicatorColor: AppColors.pastelBlueGradientStart,
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontFamily: 'Inter',
                  fontSize: selected ? 11 : 10,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                  color: selected ? AppColors.textPrimary : AppColors.textMuted,
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  size: selected ? 24 : 22,
                  color: selected ? AppColors.textPrimary : AppColors.textMuted,
                );
              }),
            ),
            child: NavigationBar(
              selectedIndex: activeIndex,
              onDestinationSelected: controller.changeTab,
              destinations: [
                for (final tab in MainTab.values)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
