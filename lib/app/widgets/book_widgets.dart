import 'package:flutter/material.dart';

import '../models/book_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SHARED BOOK & REVIEW WIDGETS (MVC Widgets Layer)
// Seluruh desain, spacing, radius, dan shadow identik 100% dengan desain awal.
// ─────────────────────────────────────────────────────────────────────────────

String getCuratedCategoryTitle(String categoryName) {
  switch (categoryName) {
    case 'Fantasi & Petualangan':
      return 'Fantasi & Petualangan Pilihan';
    case 'Misteri & Thriller':
      return 'Misteri & Cerita Penuh Teka-Teki';
    case 'Inspiratif & Humaniora':
      return 'Kisah Inspiratif & Humaniora';
    case 'Sastra & Drama':
      return 'Karya Sastra & Drama Terbaik';
    case 'Non-Fiksi & Pengembangan Diri':
      return 'Pengembangan Diri & Wawasan';
    default:
      return categoryName;
  }
}

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 8, bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: const Icon(
                Icons.arrow_forward,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}

class CategoryChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChipPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.pastelBlueGradientStart
              : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: selected ? 0.14 : 0.08),
              blurRadius: selected ? 6 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Kartu buku vertikal — Apple Books style dengan efek tumpukan halaman
class BookCardVertical extends StatelessWidget {
  final Book book;
  final VoidCallback onClick;
  final double? width;

  const BookCardVertical({
    super.key,
    required this.book,
    required this.onClick,
    this.width = 150,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(6);
    final child = GestureDetector(
      onTap: onClick,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 0.67,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Layer paling bawah: halaman-halaman buku
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Container(color: const Color(0xFFE0DDD8)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 2, top: 2),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Container(color: const Color(0xFFEDEAE5)),
                  ),
                ),
                // Cover utama
                Container(
                  decoration: BoxDecoration(
                    color: getCategoryColor(book.categoryId),
                    borderRadius: radius,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.20),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (book.displayCoverImg.trim().isNotEmpty)
                          Image.network(
                            book.displayCoverImg,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Center(
                              child: Icon(
                                Icons.auto_stories,
                                color: Colors.white.withValues(alpha: 0.6),
                                size: 40,
                              ),
                            ),
                          )
                        else
                          Center(
                            child: Icon(
                              Icons.auto_stories,
                              color: Colors.white.withValues(alpha: 0.6),
                              size: 40,
                            ),
                          ),

                        // Rating pill (top-left)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pureWhite,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: AppColors.amberStar,
                                  size: 10,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  book.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Ulasan pill (bottom-left)
                        if (book.reviews.isNotEmpty)
                          Positioned(
                            bottom: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.60),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(
                                '${book.reviews.length} ulasan',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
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
          const SizedBox(height: 6),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return child;
  }
}

class AuthorAvatarCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final Color bgColor;
  final VoidCallback onClick;

  const AuthorAvatarCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.bgColor,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return GestureDetector(
      onTap: onClick,
      child: SizedBox(
        width: 90,
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                initial,
                style: TextStyle(
                  color: AppColors.textPrimary.withValues(alpha: 0.75),
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -2),
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris buku horizontal untuk halaman Pencarian (cover kiri, detail kanan)
class BookListRow extends StatelessWidget {
  final Book book;
  final VoidCallback onClick;

  const BookListRow({
    super.key,
    required this.book,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(6);
    return Column(
      children: [
        InkWell(
          onTap: onClick,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 100,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 3, top: 3),
                        child: ClipRRect(
                          borderRadius: radius,
                          child: Container(color: const Color(0xFFE0DDD8)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 1.5, top: 1.5),
                        child: ClipRRect(
                          borderRadius: radius,
                          child: Container(color: const Color(0xFFEDEAE5)),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: getCategoryColor(book.categoryId),
                          borderRadius: radius,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: radius,
                          child: book.displayCoverImg.trim().isNotEmpty
                              ? Image.network(
                                  book.displayCoverImg,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Center(
                                    child: Icon(
                                      Icons.auto_stories,
                                      color: AppColors.textPrimary
                                          .withValues(alpha: 0.55),
                                      size: 28,
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Icon(
                                    Icons.auto_stories,
                                    color: AppColors.textPrimary
                                        .withValues(alpha: 0.55),
                                    size: 28,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: AppColors.amberStar,
                            size: 13,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            book.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (book.reviews.isNotEmpty)
                            Text(
                              '  \u00b7  ${book.reviews.length} ulasan',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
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
        const Divider(
          height: 0.5,
          thickness: 0.5,
          indent: 106,
          endIndent: 20,
          color: AppColors.borderSubtle,
        ),
      ],
    );
  }
}

/// Kartu ulasan + thread balasan inline
class ReviewThreadCard extends StatefulWidget {
  final Review review;
  final VoidCallback onLikeClick;
  final ValueChanged<String> onSendReply;

  const ReviewThreadCard({
    super.key,
    required this.review,
    required this.onLikeClick,
    required this.onSendReply,
  });

  @override
  State<ReviewThreadCard> createState() => _ReviewThreadCardState();
}

class _ReviewThreadCardState extends State<ReviewThreadCard> {
  final TextEditingController _replyController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isReplying = false;

  @override
  void dispose() {
    _replyController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _toggleReplying() {
    setState(() => _isReplying = !_isReplying);
    if (_isReplying) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final reviewerInitial = review.isAnonymous
        ? '?'
        : (review.reviewerName.isNotEmpty
            ? review.reviewerName[0].toUpperCase()
            : '?');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Reviewer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.pastelYellowGradientStart,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        reviewerInitial,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review.isAnonymous
                                ? 'Pengulas Anonim'
                                : review.reviewerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            review.date,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.softGray,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: AppColors.amberStar,
                      size: 11,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      review.userRating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          Text(
            review.comment,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              height: 19 / 13,
            ),
          ),
          const SizedBox(height: 12),

          // Aksi: Suka & Balas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: widget.onLikeClick,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        review.isAgreedByUser
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: review.isAgreedByUser
                            ? AppColors.coralRed
                            : AppColors.textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${review.agreeCount} Suka',
                        style: TextStyle(
                          color: review.isAgreedByUser
                              ? AppColors.coralRed
                              : AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: _toggleReplying,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Text(
                    'Balas (${review.replies.length})',
                    style: const TextStyle(
                      color: AppColors.vividBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Thread Balasan
          if (review.replies.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.softGray,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < review.replies.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          review.replies[i].replierName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          review.replies[i].date,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      review.replies[i].replyText,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 15 / 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Input Balasan Inline
          if (_isReplying) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    focusNode: _focusNode,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: AppTheme.inputDecoration(
                      hintText: 'Tulis balasan...',
                      borderRadius: 50,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    final text = _replyController.text;
                    if (text.trim().isNotEmpty) {
                      widget.onSendReply(text);
                      _replyController.clear();
                      setState(() => _isReplying = false);
                    }
                  },
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.darkButton,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu ulasan milik user pada Profil & Histori Ulasan
class ProfileReviewCard extends StatelessWidget {
  final Book book;
  final Review review;
  final double? width;
  final EdgeInsetsGeometry margin;
  final VoidCallback onClick;

  const ProfileReviewCard({
    super.key,
    required this.book,
    required this.review,
    this.width,
    this.margin = const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClick,
      child: Container(
        width: width,
        margin: margin,
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(minHeight: 85),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: AppColors.amberStar,
                      size: 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${review.userRating}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                review.comment,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu balasan milik user pada Profil & Histori Ulasan
class ProfileReplyCard extends StatelessWidget {
  final Book book;
  final Review review;
  final Reply reply;
  final double? width;
  final EdgeInsetsGeometry margin;
  final VoidCallback onClick;

  const ProfileReplyCard({
    super.key,
    required this.book,
    required this.review,
    required this.reply,
    this.width,
    this.margin = const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClick,
      child: Container(
        width: width,
        margin: margin,
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(minHeight: 85),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Text(
                  'Membalas',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Membalas ulasan dari ${review.reviewerName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                reply.replyText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
