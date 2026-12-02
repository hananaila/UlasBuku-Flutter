import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/book_models.dart';
import '../services/book_service.dart';

// Pilihan tab utama pada navigasi bawah
enum MainTab {
  katalog('Beranda', Icons.auto_stories),
  search('Cari', Icons.search),
  profil('Profil', Icons.person);

  final String label;
  final IconData icon;
  const MainTab(this.label, this.icon);
}

// Untuk kembali ke halaman sebelumnya tanpa ikut menutup snackbar
void tutup<T>([T? result]) {
  Get.key.currentState?.pop<T>(result);
}

// Controller utama untuk mengatur data buku, pencarian, ulasan, dan akun
class BookController extends GetxController {
  final BookService _service = Get.find<BookService>();

  final RxList<Category> categories = <Category>[].obs;
  final RxList<Book> books = <Book>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  final Rxn<User> currentUser = Rxn<User>();
  final RxnString authError = RxnString();

  final RxString searchQuery = ''.obs;
  final RxnInt selectedCategoryId = RxnInt();
  final Rxn<Book> selectedBook = Rxn<Book>();

  final RxList<UserHistoryItem> userHistory = <UserHistoryItem>[].obs;
  final RxList<(Book, Review)> communityReviews = <(Book, Review)>[].obs;

  final RxInt activeTabIndex = 0.obs;
  final RxBool isEditBlurActive = false.obs;
  final TextEditingController searchTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadBooks();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  // Data turunan yang otomatis terfilter untuk tampilan beranda dan pencarian

  List<Book> get filteredBooks {
    final q = searchQuery.value.toLowerCase();
    final catId = selectedCategoryId.value;
    return books.where((book) {
      final matchesCategory = catId == null || book.categoryId == catId;
      final matchesQuery = searchQuery.value.trim().isEmpty ||
          book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q) ||
          book.isbn.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<Book> get searchResults {
    final query = searchQuery.value;
    if (query.trim().isEmpty) return <Book>[];
    final q = query.toLowerCase();
    return books.where((book) {
      return book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q) ||
          book.isbn.toLowerCase().contains(q) ||
          book.categoryId.toString() == query;
    }).toList();
  }

  List<Book> get bookmarkedBooks {
    final user = currentUser.value;
    if (user == null) return <Book>[];
    return books.where((b) => user.bookmarkedBookIds.contains(b.id)).toList();
  }

  Book? getBookById(int id) {
    for (final b in books) {
      if (b.id == id) return b;
    }
    return _service.getBookById(id);
  }

  // Mengambil data kategori dan buku saat aplikasi pertama kali dibuka

  Future<void> loadBooks() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final (loadedCategories, loadedBooks) = await _service.loadInitialData();
      categories.assignAll(loadedCategories);
      books.assignAll(loadedBooks);
      _updateUserData();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Untuk pindah tab di bottom navigation bar

  void changeTab(int index) {
    if (activeTabIndex.value == MainTab.search.index &&
        index != MainTab.search.index) {
      clearSearch();
    }
    activeTabIndex.value = index;
  }

  // Fungsi untuk proses login, daftar, keluar, dan ubah profil

  bool login(String identifier, String pass) {
    authError.value = null;
    if (identifier.trim().isEmpty || pass.trim().isEmpty) {
      authError.value = 'Identifier dan kata sandi wajib diisi.';
      return false;
    }
    final user = _service.login(identifier, pass);
    if (user != null) {
      currentUser.value = user;
      _refreshDataState();
      return true;
    } else {
      authError.value = 'Username/email atau kata sandi tidak cocok.';
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String pass,
  }) async {
    authError.value = null;
    if (name.trim().isEmpty ||
        username.trim().isEmpty ||
        email.trim().isEmpty ||
        pass.trim().isEmpty) {
      authError.value = 'Semua bidang wajib diisi.';
      return false;
    }
    if (!email.contains('@')) {
      authError.value = 'Format alamat email tidak valid.';
      return false;
    }
    if (pass.length < 6) {
      authError.value = 'Kata sandi minimal 6 karakter.';
      return false;
    }
    final user = await _service.register(
      name: name,
      username: username,
      email: email,
      pass: pass,
      favoriteGenre: 'Semua Genre',
    );
    if (user != null) {
      currentUser.value = user;
      _refreshDataState();
      return true;
    } else {
      authError.value = 'Username atau email sudah terdaftar.';
      return false;
    }
  }

  void logout() {
    _service.logout();
    currentUser.value = null;
    userHistory.clear();
    activeTabIndex.value = 0;
    selectedCategoryId.value = null;
    clearSearch();
    _refreshDataState();
  }

  Future<bool> updateProfile({
    required String name,
    required String username,
    required String bio,
    required String favoriteGenre,
  }) async {
    final success = await _service.updateProfile(
      name: name,
      username: username,
      bio: bio,
      favoriteGenre: favoriteGenre,
    );
    if (success) {
      currentUser.value = _service.getCurrentUser()?.copyWith();
      _refreshDataState();
    }
    return success;
  }

  void clearAuthError() {
    if (authError.value != null) {
      authError.value = null;
    }
  }

  // Untuk menyimpan atau menghapus bookmark buku

  Future<bool> toggleBookmark(int bookId) async {
    final result = await _service.toggleBookmark(bookId);
    currentUser.value = _service.getCurrentUser()?.copyWith();
    _refreshDataState();
    return result;
  }

  bool isBookmarked(int bookId) => _service.isBookmarked(bookId);

  // Untuk mengatur kata kunci pencarian dan filter kategori buku

  void onSearchQueryChange(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    if (searchTextController.text.isNotEmpty) {
      searchTextController.clear();
    }
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
    }
  }

  void onCategorySelect(int? categoryId) {
    selectedCategoryId.value =
        selectedCategoryId.value == categoryId ? null : categoryId;
  }

  void selectBook(Book book) {
    selectedBook.value = _service.getBookById(book.id) ?? book;
  }

  void clearSelectedBook() {
    selectedBook.value = null;
  }

  // Untuk menambah ulasan, menyukai ulasan, dan membalas ulasan

  Future<void> toggleAgree(int reviewId) async {
    final success = await _service.toggleAgree(reviewId);
    if (success) {
      _refreshDataState();
    }
  }

  Future<void> addReply({
    required int reviewId,
    required String replyText,
    String replierName = 'Pembaca UlasBuku',
  }) async {
    if (replyText.trim().isEmpty) return;
    final currentDate = _formatIndonesianDate(DateTime.now());
    final user = currentUser.value;
    final name = user != null ? user.name : replierName;
    final reply = await _service.addReply(
      reviewId: reviewId,
      replyText: replyText.trim(),
      replierName: name.trim(),
      date: currentDate,
    );
    if (reply != null) {
      _refreshDataState();
    }
  }

  Future<bool> addReview({
    required int bookId,
    required String reviewerName,
    required String reviewerEmail,
    required double rating,
    required String comment,
    bool isAnonymous = false,
  }) async {
    if (comment.trim().isEmpty) return false;
    final currentDate = _formatIndonesianDate(DateTime.now());
    final nameToUse = isAnonymous
        ? 'Pengulas Anonim'
        : (reviewerName.trim().isEmpty
            ? (currentUser.value?.name ?? 'Pembaca')
            : reviewerName);
    final review = await _service.addReview(
      bookId: bookId,
      reviewerName: nameToUse,
      userRating: rating,
      comment: comment.trim(),
      isAnonymous: isAnonymous,
      date: currentDate,
    );
    if (review != null) {
      _refreshDataState();
      return true;
    }
    return false;
  }

  void _updateUserData() {
    final user = currentUser.value;
    if (user != null) {
      userHistory.assignAll(_service.getUserHistory(user.name));
    } else {
      userHistory.clear();
    }
    communityReviews.assignAll(_service.getAllCommunityReviews());
  }

  void _refreshDataState() {
    categories.assignAll(_service.getCategories());
    books.assignAll(_service.getBooks());
    final currentSelected = selectedBook.value;
    if (currentSelected != null) {
      selectedBook.value = _service.getBookById(currentSelected.id);
    }
    _updateUserData();
  }

  static String _formatIndonesianDate(DateTime date) {
    const months = <String>[
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    return '$day $month ${date.year}';
  }
}
