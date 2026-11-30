import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/book_widgets.dart';

/// Halaman yang nampilin semua buku dari penulis tertentu (MVC + GetX).
class AuthorBooksView extends GetView<BookController> {
  const AuthorBooksView({super.key});

  @override
  Widget build(BuildContext context) {
    final authorName = (Get.arguments as String?) ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(
                left: 12,
                right: 24,
                top: 8,
                bottom: 8,
              ),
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
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Karya oleh',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          authorName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Grid Content
            Expanded(
              child: Obx(() {
                final authorBooks = controller.books
                    .where(
                      (b) => b.author
                          .toLowerCase()
                          .contains(authorName.toLowerCase()),
                    )
                    .toList();

                return GridView.builder(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 8,
                    bottom: 100,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: authorBooks.length,
                  itemBuilder: (context, index) {
                    final book = authorBooks[index];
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
