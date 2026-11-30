import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/book_widgets.dart';

/// Halaman buat nampilin semua buku yang sudah di-bookmark user (MVC + GetX).
class SavedBooksView extends GetView<BookController> {
  const SavedBooksView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: tutup,
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                    ),
                    tooltip: 'Kembali',
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Semua Buku Disimpan',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                final bookmarkedBooks = controller.bookmarkedBooks;

                if (bookmarkedBooks.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada buku yang disimpan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    bottom: 24,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: bookmarkedBooks.length,
                  itemBuilder: (context, index) {
                    final book = bookmarkedBooks[index];
                    return BookCardVertical(
                      book: book,
                      width: null,
                      onClick: () {
                        controller.selectBook(book);
                        Get.toNamed(AppRoutes.bookDetail, arguments: book);
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
