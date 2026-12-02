import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';

import '../models/book_models.dart';

// Untuk menampung data awal kategori dan buku hasil baca dari assets/books.json
class SeedDataWrapper {
  final List<Category> categories;
  final List<Book> books;

  SeedDataWrapper({
    required this.categories,
    required this.books,
  });

  factory SeedDataWrapper.fromJson(Map<String, dynamic> json) {
    final cats = (json['categories'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
    final bks = (json['books'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => Book.fromJson(e as Map<String, dynamic>))
        .toList();
    return SeedDataWrapper(categories: cats, books: bks);
  }
}

// Untuk mengelola penyimpanan dan operasi database lokal menggunakan Hive
class AppDatabaseHelper {
  static const String boxCategories = 'categories';
  static const String boxBooks = 'books';
  static const String boxReviews = 'reviews';
  static const String boxReplies = 'replies';
  static const String boxUsers = 'users';
  static const String boxMeta = 'meta';

  static const String _seededKey = 'seeded';
  static bool _hiveInitialized = false;

  Future<void>? _initFuture;

  Future<void> _ensureInitialized() {
    return _initFuture ??= _initHive();
  }

  Future<void> _initHive() async {
    if (!_hiveInitialized) {
      await Hive.initFlutter();
      _hiveInitialized = true;
    }

    await Future.wait(<Future<Box<dynamic>>>[
      Hive.openBox<dynamic>(boxCategories),
      Hive.openBox<dynamic>(boxBooks),
      Hive.openBox<dynamic>(boxReviews),
      Hive.openBox<dynamic>(boxReplies),
      Hive.openBox<dynamic>(boxUsers),
      Hive.openBox<dynamic>(boxMeta),
    ]);

    final metaBox = Hive.box<dynamic>(boxMeta);
    if (metaBox.get(_seededKey) != true) {
      await _seedInitialData();
      await metaBox.put(_seededKey, true);
    }
  }

  // Mengisi data pengguna awal serta kategori dan buku dari assets/books.json
  Future<void> _seedInitialData() async {
    final usersBox = Hive.box<dynamic>(boxUsers);
    if (usersBox.isEmpty) {
      final defaultUser = User(
        id: 1,
        name: 'Feizia Azahra',
        email: 'feizia@ulasbuku.id',
        password: 'password123',
        username: '@feizia_reads',
        bio: 'Mahasiswa & penikmat sastra kontemporer serta fiksi spekulatif.',
        joinedDate: 'September 2026',
        favoriteGenre: 'Sastra & Drama',
        bookmarkedBookIds: <int>[1, 15, 27, 31, 39],
      );
      await usersBox.put(defaultUser.id, _userToMap(defaultUser));
    }

    try {
      final rawJson = await rootBundle.loadString('assets/books.json');
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final data = SeedDataWrapper.fromJson(decoded);

      final categoriesBox = Hive.box<dynamic>(boxCategories);
      final booksBox = Hive.box<dynamic>(boxBooks);
      final reviewsBox = Hive.box<dynamic>(boxReviews);
      final repliesBox = Hive.box<dynamic>(boxReplies);

      final catEntries = <int, Map<String, dynamic>>{};
      for (final cat in data.categories) {
        catEntries[cat.id] = <String, dynamic>{
          'id': cat.id,
          'name': cat.name,
        };
      }
      await categoriesBox.putAll(catEntries);

      final bookEntries = <int, Map<String, dynamic>>{};
      final reviewEntries = <int, Map<String, dynamic>>{};
      final replyEntries = <int, Map<String, dynamic>>{};

      for (final book in data.books) {
        bookEntries[book.id] = <String, dynamic>{
          'id': book.id,
          'category_id': book.categoryId,
          'title': book.title,
          'author': book.author,
          'synopsis': book.synopsis,
          'isbn': book.isbn,
          'cover_img': book.displayCoverImg,
          'publisher': book.displayPublisher,
          'release_year': book.displayReleaseYear,
        };

        for (final review in book.reviews) {
          reviewEntries[review.id] = _reviewToMap(review);
          for (final reply in review.replies) {
            replyEntries[reply.id] = _replyToMap(reply);
          }
        }
      }

      await booksBox.putAll(bookEntries);
      await reviewsBox.putAll(reviewEntries);
      await repliesBox.putAll(replyEntries);
    } catch (_) {
      // Abaikan jika gagal seed
    }
  }

  Map<String, dynamic> _userToMap(User user) {
    return <String, dynamic>{
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'password': user.password,
      'username': user.username,
      'bio': user.bio,
      'joined_date': user.joinedDate,
      'favorite_genre': user.favoriteGenre,
      'bookmarked_book_ids': List<int>.from(user.bookmarkedBookIds),
    };
  }

  Map<String, dynamic> _reviewToMap(Review review) {
    return <String, dynamic>{
      'id': review.id,
      'book_id': review.bookId,
      'reviewer_name': review.reviewerName,
      'user_rating': review.userRating,
      'comment': review.comment,
      'agree_count': review.agreeCount,
      'is_anonymous': review.isAnonymous,
      'date': review.date,
      'agreed_user_ids': List<int>.from(review.agreedUserIds),
    };
  }

  Map<String, dynamic> _replyToMap(Reply reply) {
    return <String, dynamic>{
      'id': reply.id,
      'review_id': reply.reviewId,
      'replier_name': reply.replierName,
      'reply_text': reply.replyText,
      'date': reply.date,
    };
  }

  List<int> _toIntList(dynamic raw) {
    if (raw is! List) return <int>[];
    return raw.map((e) => (e as num).toInt()).toList();
  }

  Future<List<Category>> getAllCategories() async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxCategories);
    final categories = box.values.map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      return Category(
        id: (map['id'] as num).toInt(),
        name: map['name'] as String,
      );
    }).toList();
    categories.sort((a, b) => a.id.compareTo(b.id));
    return categories;
  }

  // Mengambil semua data buku beserta ulasan dan balasannya dari Hive
  Future<List<Book>> getAllBooks() async {
    await _ensureInitialized();
    final booksBox = Hive.box<dynamic>(boxBooks);
    final reviewsBox = Hive.box<dynamic>(boxReviews);
    final repliesBox = Hive.box<dynamic>(boxReplies);

    final repliesByReview = <int, List<Reply>>{};
    for (final raw in repliesBox.values) {
      final map = Map<String, dynamic>.from(raw as Map);
      final reply = Reply(
        id: (map['id'] as num).toInt(),
        reviewId: (map['review_id'] as num).toInt(),
        replierName: map['replier_name'] as String,
        replyText: map['reply_text'] as String,
        date: map['date'] as String,
      );
      repliesByReview.putIfAbsent(reply.reviewId, () => <Reply>[]).add(reply);
    }
    for (final list in repliesByReview.values) {
      list.sort((a, b) => a.id.compareTo(b.id));
    }

    final reviewsByBook = <int, List<Review>>{};
    for (final raw in reviewsBox.values) {
      final map = Map<String, dynamic>.from(raw as Map);
      final reviewId = (map['id'] as num).toInt();
      final review = Review(
        id: reviewId,
        bookId: (map['book_id'] as num).toInt(),
        reviewerName: map['reviewer_name'] as String,
        userRating: (map['user_rating'] as num).toDouble(),
        comment: map['comment'] as String,
        agreeCount: (map['agree_count'] as num?)?.toInt() ?? 0,
        isAgreedByUser: false,
        isAnonymous: (map['is_anonymous'] as bool?) ?? false,
        replies: repliesByReview[reviewId] ?? <Reply>[],
        date: map['date'] as String,
        agreedUserIds: _toIntList(map['agreed_user_ids']),
      );
      reviewsByBook.putIfAbsent(review.bookId, () => <Review>[]).add(review);
    }
    for (final list in reviewsByBook.values) {
      list.sort((a, b) => b.id.compareTo(a.id));
    }

    final books = booksBox.values.map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      final bookId = (map['id'] as num).toInt();
      return Book(
        id: bookId,
        categoryId: (map['category_id'] as num).toInt(),
        title: map['title'] as String,
        author: map['author'] as String,
        synopsis: (map['synopsis'] as String?) ?? '',
        isbn: (map['isbn'] as String?) ?? '',
        coverImg: (map['cover_img'] as String?) ?? '',
        publisher:
            (map['publisher'] as String?) ?? 'Gramedia Pustaka Utama',
        releaseYear: (map['release_year'] as String?) ?? '2023',
        reviews: reviewsByBook[bookId] ?? <Review>[],
      );
    }).toList();
    books.sort((a, b) => a.id.compareTo(b.id));
    return books;
  }

  Future<List<User>> getAllUsers() async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxUsers);
    final users = box.values.map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      return User(
        id: (map['id'] as num).toInt(),
        name: map['name'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        username: map['username'] as String,
        bio: (map['bio'] as String?) ?? '',
        joinedDate: (map['joined_date'] as String?) ?? '',
        favoriteGenre: (map['favorite_genre'] as String?) ?? '',
        bookmarkedBookIds: _toIntList(map['bookmarked_book_ids']),
      );
    }).toList();
    users.sort((a, b) => a.id.compareTo(b.id));
    return users;
  }

  Future<int> insertUser(User user) async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxUsers);
    var userId = user.id;
    if (userId <= 0) {
      final maxId = box.keys.whereType<int>().fold<int>(
            0,
            (prev, key) => key > prev ? key : prev,
          );
      userId = maxId + 1;
    }
    final userToSave = user.id == userId ? user : user.copyWith(id: userId);
    await box.put(userId, _userToMap(userToSave));
    return userId;
  }

  Future<int> updateUser(User user) async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxUsers);
    await box.put(user.id, _userToMap(user));
    return 1;
  }

  Future<int> insertReview(Review review) async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxReviews);
    await box.put(review.id, _reviewToMap(review));
    return review.id;
  }

  Future<int> updateReview(Review review) async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxReviews);
    await box.put(review.id, _reviewToMap(review));
    return 1;
  }

  Future<int> insertReply(Reply reply) async {
    await _ensureInitialized();
    final box = Hive.box<dynamic>(boxReplies);
    await box.put(reply.id, _replyToMap(reply));
    return reply.id;
  }

  Future<void> updateReviewerAndReplierName(
    String oldName,
    String newName,
  ) async {
    await _ensureInitialized();
    final target = oldName.toLowerCase();

    final repliesBox = Hive.box<dynamic>(boxReplies);
    for (final key in repliesBox.keys) {
      final map = Map<String, dynamic>.from(repliesBox.get(key) as Map);
      if ((map['replier_name'] as String).toLowerCase() == target) {
        map['replier_name'] = newName;
        await repliesBox.put(key, map);
      }
    }

    final reviewsBox = Hive.box<dynamic>(boxReviews);
    for (final key in reviewsBox.keys) {
      final map = Map<String, dynamic>.from(reviewsBox.get(key) as Map);
      if ((map['reviewer_name'] as String).toLowerCase() == target) {
        map['reviewer_name'] = newName;
        await reviewsBox.put(key, map);
      }
    }
  }
}
