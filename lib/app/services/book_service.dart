import 'package:get/get.dart';

import '../models/book_models.dart';
import 'app_database_helper.dart';

// Service untuk menghubungkan controller dengan database SQLite
class BookService extends GetxService {
  final AppDatabaseHelper _dbHelper = AppDatabaseHelper();

  // Penyimpanan sementara di memori supaya tidak perlu terus query ke database
  final List<Category> _categories = <Category>[];
  final List<Book> _books = <Book>[];
  bool _isInitialized = false;

  // Data pengguna yang sedang login saat ini
  final List<User> _users = <User>[];
  User? _currentUser;

  Future<(List<Category>, List<Book>)> loadInitialData() async {
    if (!_isInitialized) {
      final loadedCategories = await _dbHelper.getAllCategories();
      final loadedBooks = await _dbHelper.getAllBooks();
      final loadedUsers = await _dbHelper.getAllUsers();

      _categories
        ..clear()
        ..addAll(loadedCategories);
      _books
        ..clear()
        ..addAll(loadedBooks);
      _users
        ..clear()
        ..addAll(loadedUsers);

      _isInitialized = true;
    }
    return (List<Category>.from(_categories), getBooks());
  }

  Review _mapReviewForCurrentUser(Review review) {
    final currentUserId = _currentUser?.id;
    final userIds = List<int>.from(review.agreedUserIds);
    final isAgreed = currentUserId != null && userIds.contains(currentUserId);
    return review.copyWith(
      agreedUserIds: userIds,
      isAgreedByUser: isAgreed,
      agreeCount: review.agreeCount,
    );
  }

  Book _mapBookForCurrentUser(Book book) {
    return book.copyWith(
      reviews: book.reviews.map(_mapReviewForCurrentUser).toList(),
    );
  }

  List<Book> getBooks() => _books.map(_mapBookForCurrentUser).toList();
  List<Category> getCategories() => List<Category>.from(_categories);

  Book? getBookById(int id) {
    for (final b in _books) {
      if (b.id == id) return _mapBookForCurrentUser(b);
    }
    return null;
  }

  User? getCurrentUser() => _currentUser;

  // Mengecek kecocokan akun saat login menggunakan email atau username
  User? login(String identifier, String pass) {
    final trimmed = identifier.trim();
    final trimmedNoAt =
        trimmed.startsWith('@') ? trimmed.substring(1) : trimmed;

    for (final u in _users) {
      final userNoAt =
          u.username.startsWith('@') ? u.username.substring(1) : u.username;
      final matchesIdentity =
          u.email.toLowerCase() == trimmed.toLowerCase() ||
              userNoAt.toLowerCase() == trimmedNoAt.toLowerCase();
      if (matchesIdentity && u.password == pass) {
        _currentUser = u;
        return u;
      }
    }
    return null;
  }

  // Mendaftarkan akun baru, mengembalikan null jika email atau username sudah dipakai
  Future<User?> register({
    required String name,
    required String username,
    required String email,
    required String pass,
    required String favoriteGenre,
  }) async {
    final cleanUsername = username.trim().replaceAll(RegExp(r'^@+'), '');
    final trimmedUsername =
        '@${cleanUsername.toLowerCase().replaceAll(' ', '_')}';
    final trimmedEmail = email.trim();

    if (_users.any((u) => u.email.toLowerCase() == trimmedEmail.toLowerCase())) {
      return null;
    }
    if (_users
        .any((u) => u.username.toLowerCase() == trimmedUsername.toLowerCase())) {
      return null;
    }

    final maxId = _users.fold<int>(0, (m, u) => u.id > m ? u.id : m);
    final newUser = User(
      id: maxId + 1,
      name: name.trim(),
      email: trimmedEmail,
      password: pass,
      username: trimmedUsername,
      bio: 'Pembaca aktif UlasBuku',
      joinedDate: 'Oktober 2026',
      favoriteGenre:
          favoriteGenre.trim().isEmpty ? 'Semua Genre' : favoriteGenre,
      bookmarkedBookIds: <int>[],
    );

    final insertedId = await _dbHelper.insertUser(newUser);
    final finalUser =
        insertedId > 0 ? newUser.copyWith(id: insertedId) : newUser;

    _users.add(finalUser);
    _currentUser = finalUser;
    return finalUser;
  }

  void logout() {
    _currentUser = null;
  }

  // Memperbarui profil akun beserta nama pengulas di riwayat ulasan jika nama berubah
  Future<bool> updateProfile({
    required String name,
    required String username,
    required String bio,
    required String favoriteGenre,
  }) async {
    final user = _currentUser;
    if (user == null) return false;
    final oldName = user.name;
    final trimmed = username.trim();
    final trimmedUsername = trimmed.startsWith('@') ? trimmed : '@$trimmed';

    final updatedUser = user.copyWith(
      name: name.trim(),
      username: trimmedUsername,
      bio: bio.trim(),
      favoriteGenre: favoriteGenre.trim(),
    );
    _currentUser = updatedUser;
    final idx = _users.indexWhere((u) => u.id == updatedUser.id);
    if (idx >= 0) _users[idx] = updatedUser;

    await _dbHelper.updateUser(updatedUser);

    if (oldName.toLowerCase() != updatedUser.name.toLowerCase()) {
      await _dbHelper.updateReviewerAndReplierName(oldName, updatedUser.name);
      for (final book in _books) {
        final updatedReviews = book.reviews.map((review) {
          final newReviewer =
              review.reviewerName.toLowerCase() == oldName.toLowerCase()
                  ? updatedUser.name
                  : review.reviewerName;
          final updatedReplies = review.replies.map((reply) {
            return reply.replierName.toLowerCase() == oldName.toLowerCase()
                ? reply.copyWith(replierName: updatedUser.name)
                : reply;
          }).toList();
          return review.copyWith(
            reviewerName: newReviewer,
            replies: updatedReplies,
          );
        }).toList();
        book.reviews
          ..clear()
          ..addAll(updatedReviews);
      }
    }
    return true;
  }

  bool setReadingStatus(int bookId, String status) => true;
  String getReadingStatus(int bookId) => 'NONE';

  // Menambah atau menghapus buku dari daftar simpan akun yang sedang login
  Future<bool> toggleBookmark(int bookId) async {
    final user = _currentUser;
    if (user == null) return false;

    final isBookmarked = user.bookmarkedBookIds.contains(bookId);
    final newBookmarkedList = List<int>.from(user.bookmarkedBookIds);

    if (isBookmarked) {
      newBookmarkedList.remove(bookId);
    } else {
      newBookmarkedList.add(bookId);
    }

    final newUser = user.copyWith(bookmarkedBookIds: newBookmarkedList);
    _currentUser = newUser;

    final userIndex = _users.indexWhere((u) => u.id == user.id);
    if (userIndex != -1) {
      _users[userIndex] = newUser;
    }

    await _dbHelper.updateUser(newUser);
    return !isBookmarked;
  }

  bool isBookmarked(int bookId) {
    return _currentUser?.bookmarkedBookIds.contains(bookId) ?? false;
  }

  // Mengambil daftar riwayat ulasan dan balasan milik pengguna tertentu
  List<UserHistoryItem> getUserHistory(String userName) {
    final results = <UserHistoryItem>[];
    for (final book in getBooks()) {
      for (final review in book.reviews) {
        if (review.reviewerName.toLowerCase() == userName.toLowerCase() ||
            (_currentUser != null &&
                review.reviewerName.toLowerCase() ==
                    _currentUser!.name.toLowerCase())) {
          results.add(ReviewHistoryItem(book: book, review: review));
        }
        for (final reply in review.replies) {
          if (reply.replierName.toLowerCase() == userName.toLowerCase() ||
              (_currentUser != null &&
                  reply.replierName.toLowerCase() ==
                      _currentUser!.name.toLowerCase())) {
            results.add(
              ReplyHistoryItem(
                book: book,
                originalReview: review,
                reply: reply,
              ),
            );
          }
        }
      }
    }
    return results;
  }

  List<(Book, Review)> getAllCommunityReviews() {
    final results = <(Book, Review)>[];
    for (final book in getBooks()) {
      for (final review in book.reviews) {
        results.add((book, review));
      }
    }
    return results.reversed.toList();
  }

  // Menambah atau membatalkan suka pada sebuah ulasan
  Future<bool> toggleAgree(int reviewId) async {
    final user = _currentUser;
    if (user == null) return false;

    for (var i = 0; i < _books.length; i++) {
      final book = _books[i];
      final reviewIndex = book.reviews.indexWhere((r) => r.id == reviewId);
      if (reviewIndex != -1) {
        final oldReview = book.reviews[reviewIndex];
        final userIds = List<int>.from(oldReview.agreedUserIds);
        final alreadyLiked = userIds.contains(user.id);
        int newAgreeCount;
        if (alreadyLiked) {
          userIds.remove(user.id);
          newAgreeCount =
              (oldReview.agreeCount - 1) < 0 ? 0 : oldReview.agreeCount - 1;
        } else {
          userIds.add(user.id);
          newAgreeCount = oldReview.agreeCount + 1;
        }
        final newReview = oldReview.copyWith(
          agreedUserIds: userIds,
          isAgreedByUser: !alreadyLiked,
          agreeCount: newAgreeCount,
        );

        final newReviewsList = List<Review>.from(book.reviews);
        newReviewsList[reviewIndex] = newReview;

        _books[i] = book.copyWith(reviews: newReviewsList);
        await _dbHelper.updateReview(newReview);
        return true;
      }
    }
    return false;
  }

  // Menyimpan balasan baru pada sebuah ulasan ke database
  Future<Reply?> addReply({
    required int reviewId,
    required String replyText,
    required String replierName,
    required String date,
  }) async {
    for (final book in _books) {
      final idx = book.reviews.indexWhere((r) => r.id == reviewId);
      if (idx != -1) {
        final review = book.reviews[idx];
        final newReplyId = DateTime.now().millisecondsSinceEpoch % 100000;
        final reply = Reply(
          id: newReplyId,
          reviewId: reviewId,
          replierName: replierName.trim().isEmpty
              ? 'Pembaca UlasBuku'
              : replierName,
          replyText: replyText,
          date: date,
        );
        review.replies.add(reply);
        await _dbHelper.insertReply(reply);
        return reply;
      }
    }
    return null;
  }

  // Menyimpan ulasan buku baru ke daftar dan database
  Future<Review?> addReview({
    required int bookId,
    required String reviewerName,
    required double userRating,
    required String comment,
    required bool isAnonymous,
    required String date,
  }) async {
    final idx = _books.indexWhere((b) => b.id == bookId);
    if (idx == -1) return null;
    final book = _books[idx];

    final newReviewId = DateTime.now().millisecondsSinceEpoch % 100000;
    final displayName = isAnonymous
        ? 'Pengulas Anonim 🤫'
        : (reviewerName.trim().isEmpty ? 'Pembaca' : reviewerName);
    final review = Review(
      id: newReviewId,
      bookId: bookId,
      reviewerName: displayName,
      userRating: userRating,
      comment: comment,
      agreeCount: 0,
      isAgreedByUser: false,
      isAnonymous: isAnonymous,
      replies: <Reply>[],
      date: date,
    );
    book.reviews.insert(0, review);
    await _dbHelper.insertReview(review);
    return review;
  }
}
