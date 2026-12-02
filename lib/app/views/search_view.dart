import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/book_widgets.dart';

// Halaman pencarian untuk mencari buku berdasarkan judul atau penulis
class SearchView extends GetView<BookController> {
  const SearchView({super.key});

  void _openBookDetail(Book book) {
    controller.selectBook(book);
    Get.toNamed(AppRoutes.bookDetail, arguments: book);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      appBar: AppBar(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Cari',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: Column(
        children: [
          // Kolom pencarian
          Container(
            color: AppColors.pureWhite,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
            child: Obx(
              () => TextField(
                controller: controller.searchTextController,
                onChanged: controller.onSearchQueryChange,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: AppTheme.inputDecoration(
                  hintText: 'Cari judul, penulis, atau ISBN...',
                  borderRadius: 50,
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: controller.searchQuery.value.trim().isNotEmpty
                      ? IconButton(
                          onPressed: controller.clearSearch,
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),

          const Divider(
            height: 0.5,
            thickness: 0.5,
            color: AppColors.borderSubtle,
          ),

          // Hasil pencarian
          Expanded(
            child: Obx(() {
              final searchQuery = controller.searchQuery.value;
              final isIdle = searchQuery.trim().isEmpty;

              if (isIdle) {
                final recommendedBooks = List<Book>.from(controller.books)
                  ..sort(
                    (a, b) => b.reviews.length.compareTo(a.reviews.length),
                  );
                final topRecommended = recommendedBooks.take(20).toList();

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 40),
                  itemCount: topRecommended.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return const Padding(
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 16,
                          bottom: 4,
                        ),
                        child: Text(
                          'Rekomendasi Untukmu',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      );
                    }
                    final book = topRecommended[index - 1];
                    return BookListRow(
                      book: book,
                      onClick: () => _openBookDetail(book),
                    );
                  },
                );
              }

              final results = controller.searchResults;
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 40),
                itemCount: results.isEmpty ? 2 : results.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Text(
                        results.isEmpty
                            ? 'Tidak ditemukan hasil untuk "$searchQuery"'
                            : '${results.length} hasil untuk "$searchQuery"',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }
                  if (results.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 56),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.search,
                              color: AppColors.textMuted,
                              size: 48,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Coba kata kunci lain',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final book = results[index - 1];
                  return BookListRow(
                    book: book,
                    onClick: () => _openBookDetail(book),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
