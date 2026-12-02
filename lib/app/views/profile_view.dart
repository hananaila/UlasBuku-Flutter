import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/book_widgets.dart';

// Halaman profil untuk menampilkan data akun, riwayat ulasan, dan buku yang disimpan
class ProfileView extends GetView<BookController> {
  const ProfileView({super.key});

  Future<void> _openEditProfileDialog(User? currentUser) async {
    controller.isEditBlurActive.value = true;
    await Get.dialog<void>(
      _EditProfileDialog(
        currentUser: currentUser,
        onSave: (name, username, bio, favGenre) async {
          await controller.updateProfile(
            name: name,
            username: username,
            bio: bio,
            favoriteGenre: favGenre,
          );
          tutup();
          Get.snackbar(
            'Profil Diperbarui',
            'Perubahan profil kamu telah disimpan.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.oldBurgundy,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          );
        },
      ),
    );
    controller.isEditBlurActive.value = false;
  }

  Future<void> _openLogoutDialog() async {
    await Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.pureWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Keluar dari Akun',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun ini?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: tutup,
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              tutup();
              controller.logout();
              Get.offAllNamed(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: const Text(
              'Keluar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _openBookDetail(Book book) {
    controller.selectBook(book);
    Get.toNamed(AppRoutes.bookDetail, arguments: book);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentUser = controller.currentUser.value;
      final userHistory = controller.userHistory.reversed.take(5).toList();
      final bookmarkedBooks = controller.bookmarkedBooks.take(5).toList();
      final isEditBlurActive = controller.isEditBlurActive.value;

      final initial = (currentUser?.name.isNotEmpty ?? false)
          ? currentUser!.name[0].toUpperCase()
          : '?';
      final favGenre = (currentUser?.favoriteGenre.trim().isNotEmpty ?? false)
          ? currentUser!.favoriteGenre
          : 'Sastra & Drama';

      Widget content = Scaffold(
        backgroundColor: AppColors.pureWhite,
        appBar: AppBar(
          backgroundColor: AppColors.pureWhite,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            'Profil Saya',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          actions: [
            IconButton(
              onPressed: _openLogoutDialog,
              icon: const Icon(
                Icons.exit_to_app,
                color: AppColors.textMuted,
                size: 24,
              ),
              tooltip: 'Keluar dari Akun',
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const SizedBox(height: 12),

            // Kartu profil pengguna
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              padding: const EdgeInsets.all(20),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar Initial
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.pastelYellowGradientStart,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          currentUser?.name ?? 'Pengguna',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      GestureDetector(
                        onTap: () => _openEditProfileDialog(currentUser),
                        child: Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.softGray,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: AppColors.textPrimary,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  Text(
                    currentUser?.username ?? '@feizia_reads',
                    style: const TextStyle(
                      color: AppColors.vividBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    '"${currentUser?.bio ?? ''}"',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softGray,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bookmark,
                          color: AppColors.vividBlue,
                          size: 12,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          favGenre,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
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

            const SizedBox(height: 20),

            // Judul histori ulasan
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Histori Ulasan Saya',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.reviewHistory),
                    child: const Text(
                      'Semua',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Daftar histori ulasan
            if (userHistory.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Center(
                  child: Text(
                    'Belum ada ulasan yang kamu tulis. Mulai ulas buku favoritmu!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 6,
                  ),
                  itemCount: userHistory.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final item = userHistory[index];
                    return switch (item) {
                      ReviewHistoryItem() => ProfileReviewCard(
                          key: ValueKey('review_${item.review.id}'),
                          book: item.book,
                          review: item.review,
                          width: 260,
                          margin: EdgeInsets.zero,
                          onClick: () => _openBookDetail(item.book),
                        ),
                      ReplyHistoryItem() => ProfileReplyCard(
                          key: ValueKey('reply_${item.reply.id}'),
                          book: item.book,
                          review: item.originalReview,
                          reply: item.reply,
                          width: 260,
                          margin: EdgeInsets.zero,
                          onClick: () => _openBookDetail(item.book),
                        ),
                    };
                  },
                ),
              ),

            const SizedBox(height: 20),

            // Daftar buku yang disimpan
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Buku Disimpan',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.savedBooks),
                    child: const Text(
                      'Semua',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (bookmarkedBooks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Center(
                  child: Text(
                    'Belum ada buku yang disimpan. Simpan buku favoritmu!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 274,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: bookmarkedBooks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final book = bookmarkedBooks[index];
                    return BookCardVertical(
                      book: book,
                      onClick: () => _openBookDetail(book),
                    );
                  },
                ),
              ),
          ],
        ),
      );

      if (isEditBlurActive) {
        content = ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: content,
        );
      }

      return content;
    });
  }
}

class _EditProfileDialog extends StatefulWidget {
  final User? currentUser;
  final Future<void> Function(
    String name,
    String username,
    String bio,
    String favGenre,
  ) onSave;

  const _EditProfileDialog({
    required this.currentUser,
    required this.onSave,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _genreController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.currentUser?.name ?? '');
    _usernameController = TextEditingController(
      text: widget.currentUser?.username ?? '@feizia_reads',
    );
    _bioController =
        TextEditingController(text: widget.currentUser?.bio ?? '');
    _genreController = TextEditingController(
      text: widget.currentUser?.favoriteGenre ?? 'Sastra & Drama',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.pureWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Edit Profil Pengguna',
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nama tampilan wajib diisi'
                    : null,
                decoration: AppTheme.inputDecoration(
                  labelText: 'Nama Tampilan',
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _usernameController,
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Username wajib diisi'
                    : null,
                decoration: AppTheme.inputDecoration(
                  labelText: 'Username (@username)',
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _bioController,
                maxLines: 2,
                decoration: AppTheme.inputDecoration(
                  labelText: 'Bio Ringkas',
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _genreController,
                decoration: AppTheme.inputDecoration(
                  labelText: 'Genre Favorit',
                  borderRadius: 12,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: tutup,
          child: const Text(
            'Batal',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            widget.onSave(
              _nameController.text,
              _usernameController.text,
              _bioController.text,
              _genreController.text,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.darkButton,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          child: const Text(
            'Simpan Perubahan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
