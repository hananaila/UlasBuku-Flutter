import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/book_widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HOME / BERANDA VIEW (MVC + GetX)
// Urutan: Greeting → Kategori → Buku Paling Banyak Diulas → Penulis → Genre Spesifik
// ─────────────────────────────────────────────────────────────────────────────
class BookListView extends GetView<BookController> {
  const BookListView({super.key});

  static const List<(String, String, int)> _sampleAuthors = [
    ('Tere Liye', 'Penulis Fiksi', 0),
    ('Andrea Hirata', 'Penulis Sastra', 1),
    ('Leila S. Chudori', 'Penulis Drama', 2),
    ('Dee Lestari', 'Penulis Novel', 3),
    ('Pramoedya Ananta Toer', 'Sastra Klasik', 0),
  ];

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
        titleSpacing: 16,
        title: Row(
          children: [
            SizedBox(
              height: 40,
              width: 39,
              child: Image.asset(
                'assets/images/buki_full.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'UlasBuku',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final error = controller.errorMessage.value;
        if (error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.coralRed),
              ),
            ),
          );
        }

        final allBooks = controller.books;
        final allCategories = controller.categories;
        final selectedCategoryId = controller.selectedCategoryId.value;
        final currentUser = controller.currentUser.value;

        final mostReviewedBooks = List<Book>.from(allBooks)
          ..sort((a, b) => b.reviews.length.compareTo(a.reviews.length));
        final topReviewedBooks = mostReviewedBooks.take(10).toList();

        final categoriesToDisplay = selectedCategoryId != null
            ? allCategories.where((c) => c.id == selectedCategoryId).toList()
            : allCategories;

        final firstName =
            (currentUser?.name.split(' ').firstOrNull ?? '').isNotEmpty
                ? currentUser!.name.split(' ').first
                : 'Pembaca';

        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // 1. GREETING HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $firstName',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Buku apa yang ingin kamu baca & ulas hari ini?',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // 2. PILIHAN KATEGORI
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                itemCount: allCategories.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final sel = selectedCategoryId == null;
                    return CategoryChipPill(
                      label: 'Semua',
                      selected: sel,
                      onTap: () => controller.onCategorySelect(null),
                    );
                  }
                  final cat = allCategories[index - 1];
                  final sel = selectedCategoryId == cat.id;
                  return CategoryChipPill(
                    label: cat.name,
                    selected: sel,
                    onTap: () => controller.onCategorySelect(cat.id),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            if (selectedCategoryId == null) ...[
              // 3. SECTION: BUKU PALING BANYAK DIULAS
              const HomeSectionHeader(
                title: 'Buku Paling Banyak Diulas',
              ),
              SizedBox(
                height: 274,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: topReviewedBooks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final book = topReviewedBooks[index];
                    return BookCardVertical(
                      book: book,
                      onClick: () => _openBookDetail(book),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 4. SECTION: PENULIS POPULER
              const HomeSectionHeader(title: 'Penulis Populer'),
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _sampleAuthors.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final (name, subtitle, colorIdx) = _sampleAuthors[index];
                    return AuthorAvatarCard(
                      name: name,
                      subtitle: subtitle,
                      bgColor: getAuthorAvatarBg(colorIdx),
                      onClick: () =>
                          Get.toNamed(AppRoutes.authorBooks, arguments: name),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
            ],

            // 5. SECTION: KATEGORI REKOMENDASI
            for (final cat in categoriesToDisplay) ...[
              Builder(
                builder: (context) {
                  final booksForCat =
                      allBooks.where((b) => b.categoryId == cat.id).toList();
                  if (booksForCat.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeSectionHeader(
                        title: getCuratedCategoryTitle(cat.name),
                      ),
                      if (selectedCategoryId == null)
                        SizedBox(
                          height: 274,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: booksForCat.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 16),
                            itemBuilder: (context, idx) {
                              final book = booksForCat[idx];
                              return BookCardVertical(
                                book: book,
                                onClick: () => _openBookDetail(book),
                              );
                            },
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: _TwoColumnBookGrid(
                            books: booksForCat,
                            onBookClick: _openBookDetail,
                          ),
                        ),
                      const SizedBox(height: 14),
                    ],
                  );
                },
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _TwoColumnBookGrid extends StatelessWidget {
  final List<Book> books;
  final ValueChanged<Book> onBookClick;

  const _TwoColumnBookGrid({
    required this.books,
    required this.onBookClick,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < books.length; i += 2) {
      final first = books[i];
      final second = (i + 1 < books.length) ? books[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BookCardVertical(
                book: first,
                width: null,
                onClick: () => onBookClick(first),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: second != null
                  ? BookCardVertical(
                      book: second,
                      width: null,
                      onClick: () => onBookClick(second),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
      if (i + 2 < books.length) {
        rows.add(const SizedBox(height: 16));
      }
    }
    return Column(children: rows);
  }
}
