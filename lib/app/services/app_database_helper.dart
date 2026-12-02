import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

// Untuk mengelola tabel dan operasi database SQLite (ulasbuku.db)
class AppDatabaseHelper {
  static const String _databaseName = 'ulasbuku.db';
  static const int _databaseVersion = 1;

  // Table Categories
  static const String tableCategories = 'categories';
  static const String colCatId = 'id';
  static const String colCatName = 'name';

  // Table Books
  static const String tableBooks = 'books';
  static const String colBookId = 'id';
  static const String colBookCatId = 'category_id';
  static const String colBookTitle = 'title';
  static const String colBookAuthor = 'author';
  static const String colBookSynopsis = 'synopsis';
  static const String colBookIsbn = 'isbn';
  static const String colBookCover = 'cover_img';
  static const String colBookPublisher = 'publisher';
  static const String colBookReleaseYear = 'release_year';

  // Table Reviews
  static const String tableReviews = 'reviews';
  static const String colRevId = 'id';
  static const String colRevBookId = 'book_id';
  static const String colRevName = 'reviewer_name';
  static const String colRevRating = 'user_rating';
  static const String colRevComment = 'comment';
  static const String colRevAgreeCount = 'agree_count';
  static const String colRevIsAnon = 'is_anonymous';
  static const String colRevDate = 'date';
  static const String colRevAgreedUserIds = 'agreed_user_ids';

  // Table Replies
  static const String tableReplies = 'replies';
  static const String colRepId = 'id';
  static const String colRepReviewId = 'review_id';
  static const String colRepName = 'replier_name';
  static const String colRepText = 'reply_text';
  static const String colRepDate = 'date';

  // Table Users
  static const String tableUsers = 'users';
  static const String colUserId = 'id';
  static const String colUserName = 'name';
  static const String colUserEmail = 'email';
  static const String colUserPassword = 'password';
  static const String colUserUsername = 'username';
  static const String colUserBio = 'bio';
  static const String colUserJoined = 'joined_date';
  static const String colUserGenre = 'favorite_genre';
  static const String colUserBookmarks = 'bookmarked_book_ids';

  Database? _database;

  // Penyimpanan sementara jika aplikasi dijalankan di browser (Web)
  final List<Category> _webCategories = <Category>[];
  final List<Book> _webBooks = <Book>[];
  final List<User> _webUsers = <User>[];
  bool _webInitialized = false;

  Future<Database?> get database async {
    if (kIsWeb) {
      await _initWebFallback();
      return null;
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<void> _initWebFallback() async {
    if (_webInitialized) return;
    _webUsers.add(
      User(
        id: 1,
        name: 'Feizia Azahra',
        email: 'feizia@ulasbuku.id',
        password: 'password123',
        username: '@feizia_reads',
        bio: 'Mahasiswa & penikmat sastra kontemporer serta fiksi spekulatif.',
        joinedDate: 'September 2026',
        favoriteGenre: 'Sastra & Drama',
        bookmarkedBookIds: <int>[1, 15, 27, 31, 39],
      ),
    );
    try {
      final rawJson = await rootBundle.loadString('assets/books.json');
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final seed = SeedDataWrapper.fromJson(decoded);
      _webCategories.addAll(seed.categories);
      _webBooks.addAll(seed.books);
    } catch (_) {}
    _webInitialized = true;
  }

  Future<Database> _initDatabase() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _databaseName);

    return openDatabase(
      fullPath,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Membuat tabel-tabel database saat aplikasi pertama kali di-install
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableCategories (
        $colCatId INTEGER PRIMARY KEY,
        $colCatName TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableBooks (
        $colBookId INTEGER PRIMARY KEY,
        $colBookCatId INTEGER NOT NULL,
        $colBookTitle TEXT NOT NULL,
        $colBookAuthor TEXT NOT NULL,
        $colBookSynopsis TEXT,
        $colBookIsbn TEXT,
        $colBookCover TEXT,
        $colBookPublisher TEXT,
        $colBookReleaseYear TEXT,
        FOREIGN KEY($colBookCatId) REFERENCES $tableCategories($colCatId)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableReviews (
        $colRevId INTEGER PRIMARY KEY,
        $colRevBookId INTEGER NOT NULL,
        $colRevName TEXT NOT NULL,
        $colRevRating REAL NOT NULL,
        $colRevComment TEXT NOT NULL,
        $colRevAgreeCount INTEGER DEFAULT 0,
        $colRevIsAnon INTEGER DEFAULT 0,
        $colRevDate TEXT NOT NULL,
        $colRevAgreedUserIds TEXT,
        FOREIGN KEY($colRevBookId) REFERENCES $tableBooks($colBookId)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableReplies (
        $colRepId INTEGER PRIMARY KEY,
        $colRepReviewId INTEGER NOT NULL,
        $colRepName TEXT NOT NULL,
        $colRepText TEXT NOT NULL,
        $colRepDate TEXT NOT NULL,
        FOREIGN KEY($colRepReviewId) REFERENCES $tableReviews($colRevId)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableUsers (
        $colUserId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colUserName TEXT NOT NULL,
        $colUserEmail TEXT NOT NULL UNIQUE,
        $colUserPassword TEXT NOT NULL,
        $colUserUsername TEXT NOT NULL UNIQUE,
        $colUserBio TEXT,
        $colUserJoined TEXT,
        $colUserGenre TEXT,
        $colUserBookmarks TEXT
      )
    ''');

    // Seed default user
    final defaultBookmarksJson = jsonEncode(<int>[1, 15, 27, 31, 39]);
    await db.insert(tableUsers, <String, Object?>{
      colUserId: 1,
      colUserName: 'Feizia Azahra',
      colUserEmail: 'feizia@ulasbuku.id',
      colUserPassword: 'password123',
      colUserUsername: '@feizia_reads',
      colUserBio: 'Mahasiswa & penikmat sastra kontemporer serta fiksi spekulatif.',
      colUserJoined: 'September 2026',
      colUserGenre: 'Sastra & Drama',
      colUserBookmarks: defaultBookmarksJson,
    });

    await _seedData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await db.execute('DROP TABLE IF EXISTS $tableReplies');
    await db.execute('DROP TABLE IF EXISTS $tableReviews');
    await db.execute('DROP TABLE IF EXISTS $tableBooks');
    await db.execute('DROP TABLE IF EXISTS $tableCategories');
    await db.execute('DROP TABLE IF EXISTS $tableUsers');
    await _onCreate(db, newVersion);
  }

  // Mengisi data awal kategori dan buku dari file JSON ke SQLite
  Future<void> _seedData(Database db) async {
    try {
      final rawJson = await rootBundle.loadString('assets/books.json');
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final data = SeedDataWrapper.fromJson(decoded);

      final batch = db.batch();

      for (final cat in data.categories) {
        batch.insert(
          tableCategories,
          <String, Object?>{
            colCatId: cat.id,
            colCatName: cat.name,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final book in data.books) {
        batch.insert(
          tableBooks,
          <String, Object?>{
            colBookId: book.id,
            colBookCatId: book.categoryId,
            colBookTitle: book.title,
            colBookAuthor: book.author,
            colBookSynopsis: book.synopsis,
            colBookIsbn: book.isbn,
            colBookCover: book.displayCoverImg,
            colBookPublisher: book.displayPublisher,
            colBookReleaseYear: book.displayReleaseYear,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        for (final review in book.reviews) {
          batch.insert(
            tableReviews,
            <String, Object?>{
              colRevId: review.id,
              colRevBookId: review.bookId,
              colRevName: review.reviewerName,
              colRevRating: review.userRating,
              colRevComment: review.comment,
              colRevAgreeCount: review.agreeCount,
              colRevIsAnon: review.isAnonymous ? 1 : 0,
              colRevDate: review.date,
              colRevAgreedUserIds: jsonEncode(review.agreedUserIds),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          for (final reply in review.replies) {
            batch.insert(
              tableReplies,
              <String, Object?>{
                colRepId: reply.id,
                colRepReviewId: reply.reviewId,
                colRepName: reply.replierName,
                colRepText: reply.replyText,
                colRepDate: reply.date,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      await batch.commit(noResult: true);
    } catch (_) {
      // Abaikan jika gagal seed
    }
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    if (db == null) return List<Category>.from(_webCategories);

    final rows = await db.rawQuery(
      'SELECT $colCatId, $colCatName FROM $tableCategories ORDER BY $colCatId ASC',
    );
    return rows
        .map(
          (row) => Category(
            id: (row[colCatId] as num).toInt(),
            name: row[colCatName] as String,
          ),
        )
        .toList();
  }

  // Mengambil semua data buku beserta ulasan dan balasannya dari database
  Future<List<Book>> getAllBooks() async {
    final db = await database;
    if (db == null) return List<Book>.from(_webBooks);

    final rows = await db.rawQuery(
      'SELECT * FROM $tableBooks ORDER BY $colBookId ASC',
    );
    final books = <Book>[];
    for (final row in rows) {
      final bookId = (row[colBookId] as num).toInt();
      final reviews = await _getReviewsForBook(db, bookId);
      books.add(
        Book(
          id: bookId,
          categoryId: (row[colBookCatId] as num).toInt(),
          title: row[colBookTitle] as String,
          author: row[colBookAuthor] as String,
          synopsis: (row[colBookSynopsis] as String?) ?? '',
          isbn: (row[colBookIsbn] as String?) ?? '',
          coverImg: (row[colBookCover] as String?) ?? '',
          publisher:
              (row[colBookPublisher] as String?) ?? 'Gramedia Pustaka Utama',
          releaseYear: (row[colBookReleaseYear] as String?) ?? '2023',
          reviews: reviews,
        ),
      );
    }
    return books;
  }

  Future<List<Review>> _getReviewsForBook(Database db, int bookId) async {
    final rows = await db.rawQuery(
      'SELECT * FROM $tableReviews WHERE $colRevBookId = ? ORDER BY $colRevId DESC',
      <Object?>[bookId],
    );
    final reviews = <Review>[];
    for (final row in rows) {
      final revId = (row[colRevId] as num).toInt();
      final agreedJson = row[colRevAgreedUserIds] as String?;
      final agreedUserIds = <int>[];
      if (agreedJson != null && agreedJson.trim().isNotEmpty) {
        try {
          final parsed = jsonDecode(agreedJson) as List<dynamic>;
          agreedUserIds.addAll(parsed.map((e) => (e as num).toInt()));
        } catch (_) {}
      }

      final replies = await _getRepliesForReview(db, revId);

      reviews.add(
        Review(
          id: revId,
          bookId: (row[colRevBookId] as num).toInt(),
          reviewerName: row[colRevName] as String,
          userRating: (row[colRevRating] as num).toDouble(),
          comment: row[colRevComment] as String,
          agreeCount: (row[colRevAgreeCount] as num?)?.toInt() ?? 0,
          isAgreedByUser: false,
          isAnonymous: ((row[colRevIsAnon] as num?)?.toInt() ?? 0) == 1,
          replies: replies,
          date: row[colRevDate] as String,
          agreedUserIds: agreedUserIds,
        ),
      );
    }
    return reviews;
  }

  Future<List<Reply>> _getRepliesForReview(Database db, int reviewId) async {
    final rows = await db.rawQuery(
      'SELECT * FROM $tableReplies WHERE $colRepReviewId = ? ORDER BY $colRepId ASC',
      <Object?>[reviewId],
    );
    return rows
        .map(
          (row) => Reply(
            id: (row[colRepId] as num).toInt(),
            reviewId: (row[colRepReviewId] as num).toInt(),
            replierName: row[colRepName] as String,
            replyText: row[colRepText] as String,
            date: row[colRepDate] as String,
          ),
        )
        .toList();
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    if (db == null) return List<User>.from(_webUsers);

    final rows = await db.rawQuery(
      'SELECT * FROM $tableUsers ORDER BY $colUserId ASC',
    );
    return rows.map((row) {
      final bookmarksJson = row[colUserBookmarks] as String?;
      final bookmarks = <int>[];
      if (bookmarksJson != null && bookmarksJson.trim().isNotEmpty) {
        try {
          final parsed = jsonDecode(bookmarksJson) as List<dynamic>;
          bookmarks.addAll(parsed.map((e) => (e as num).toInt()));
        } catch (_) {}
      }
      return User(
        id: (row[colUserId] as num).toInt(),
        name: row[colUserName] as String,
        email: row[colUserEmail] as String,
        password: row[colUserPassword] as String,
        username: row[colUserUsername] as String,
        bio: (row[colUserBio] as String?) ?? '',
        joinedDate: (row[colUserJoined] as String?) ?? '',
        favoriteGenre: (row[colUserGenre] as String?) ?? '',
        bookmarkedBookIds: bookmarks,
      );
    }).toList();
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    if (db == null) {
      _webUsers.add(user);
      return user.id;
    }
    return db.insert(tableUsers, <String, Object?>{
      colUserName: user.name,
      colUserEmail: user.email,
      colUserPassword: user.password,
      colUserUsername: user.username,
      colUserBio: user.bio,
      colUserJoined: user.joinedDate,
      colUserGenre: user.favoriteGenre,
      colUserBookmarks: jsonEncode(user.bookmarkedBookIds),
    });
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    if (db == null) return 1;
    return db.update(
      tableUsers,
      <String, Object?>{
        colUserName: user.name,
        colUserEmail: user.email,
        colUserPassword: user.password,
        colUserUsername: user.username,
        colUserBio: user.bio,
        colUserJoined: user.joinedDate,
        colUserGenre: user.favoriteGenre,
        colUserBookmarks: jsonEncode(user.bookmarkedBookIds),
      },
      where: '$colUserId = ?',
      whereArgs: <Object?>[user.id],
    );
  }

  Future<int> insertReview(Review review) async {
    final db = await database;
    if (db == null) return review.id;
    return db.insert(
      tableReviews,
      <String, Object?>{
        colRevId: review.id,
        colRevBookId: review.bookId,
        colRevName: review.reviewerName,
        colRevRating: review.userRating,
        colRevComment: review.comment,
        colRevAgreeCount: review.agreeCount,
        colRevIsAnon: review.isAnonymous ? 1 : 0,
        colRevDate: review.date,
        colRevAgreedUserIds: jsonEncode(review.agreedUserIds),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateReview(Review review) async {
    final db = await database;
    if (db == null) return 1;
    return db.update(
      tableReviews,
      <String, Object?>{
        colRevName: review.reviewerName,
        colRevRating: review.userRating,
        colRevComment: review.comment,
        colRevAgreeCount: review.agreeCount,
        colRevIsAnon: review.isAnonymous ? 1 : 0,
        colRevDate: review.date,
        colRevAgreedUserIds: jsonEncode(review.agreedUserIds),
      },
      where: '$colRevId = ?',
      whereArgs: <Object?>[review.id],
    );
  }

  Future<int> insertReply(Reply reply) async {
    final db = await database;
    if (db == null) return reply.id;
    return db.insert(
      tableReplies,
      <String, Object?>{
        colRepId: reply.id,
        colRepReviewId: reply.reviewId,
        colRepName: reply.replierName,
        colRepText: reply.replyText,
        colRepDate: reply.date,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateReviewerAndReplierName(
    String oldName,
    String newName,
  ) async {
    final db = await database;
    if (db == null) return;
    await db.update(
      tableReplies,
      <String, Object?>{colRepName: newName},
      where: 'LOWER($colRepName) = LOWER(?)',
      whereArgs: <Object?>[oldName],
    );
    await db.update(
      tableReviews,
      <String, Object?>{colRevName: newName},
      where: 'LOWER($colRevName) = LOWER(?)',
      whereArgs: <Object?>[oldName],
    );
  }
}
