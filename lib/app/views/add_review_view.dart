import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/add_review_controller.dart';
import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ADD REVIEW VIEW (MVC + GetX)
// ─────────────────────────────────────────────────────────────────────────────
class AddReviewView extends GetView<AddReviewController> {
  const AddReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final bookController = Get.find<BookController>();

    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      appBar: AppBar(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: tutup,
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          tooltip: 'Kembali',
        ),
        title: const Text(
          'Tulis Ulasan',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ),
      body: Obx(() {
        final allBooks = bookController.books;
        final fixedBookId = controller.initialBookId;
        final effectiveBookId = controller.selectedBookId.value ??
            (allBooks.isNotEmpty ? allBooks.first.id : null);

        Book? targetBook;
        if (fixedBookId != null) {
          for (final b in allBooks) {
            if (b.id == fixedBookId) {
              targetBook = b;
              break;
            }
          }
        }

        final rating = controller.userRating.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Info Buku ──
                if (fixedBookId != null && targetBook != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softGray,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mengulas Buku',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          targetBook.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          targetBook.author,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  const Text(
                    'Pilih Buku *',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    initialValue: effectiveBookId,
                    isExpanded: true,
                    decoration: AppTheme.inputDecoration(borderRadius: 12),
                    dropdownColor: AppColors.pureWhite,
                    items: allBooks
                        .map(
                          (book) => DropdownMenuItem<int>(
                            value: book.id,
                            child: Text(
                              '${book.title} — ${book.author}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: controller.setSelectedBook,
                  ),
                ],

                const SizedBox(height: 24),

                // ── Rating Bintang 1-5 ──
                const Text(
                  'Berikan Rating',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'Ketuk bintang untuk memberi penilaian',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var star = 1; star <= 5; star++)
                      GestureDetector(
                        onTap: () => controller.setRating(star),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            star <= rating ? Icons.star : Icons.star_border,
                            color: star <= rating
                                ? AppColors.amberStar
                                : AppColors.textMuted,
                            size: 36,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      '$rating/5',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Teks Ulasan ──
                const Text(
                  'Tulis Ulasanmu *',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.commentController,
                  minLines: 5,
                  maxLines: 10,
                  validator: controller.validateComment,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: AppTheme.inputDecoration(
                    hintText:
                        'Ceritakan pendapatmu tentang buku ini...\n(alur, karakter, pesan moral, gaya bahasa)',
                    borderRadius: 16,
                  ),
                ),

                const SizedBox(height: 16),

                // ── Tombol Submit ──
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: controller.submitReview,
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text(
                      'Kirim Ulasan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkButton,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                        side: const BorderSide(
                          color: AppColors.borderDark,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }),
    );
  }
}
