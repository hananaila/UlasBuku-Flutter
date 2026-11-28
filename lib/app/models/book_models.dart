// Data class sederhana buat nyimpen info kategori buku (misal: Fantasi, Misteri, dll)
class Category {
  final int id;
  final String name;

  const Category({
    required this.id,
    required this.name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
    );
  }
}

// Satu balasan (reply) dari user ke sebuah review
// reviewId digunain buat nyambungin reply ini ke review mana
class Reply {
  final int id;
  final int reviewId;
  final String replierName;
  final String replyText;
  final String date;

  const Reply({
    required this.id,
    required this.reviewId,
    required this.replierName,
    required this.replyText,
    required this.date,
  });

  Reply copyWith({
    int? id,
    int? reviewId,
    String? replierName,
    String? replyText,
    String? date,
  }) {
    return Reply(
      id: id ?? this.id,
      reviewId: reviewId ?? this.reviewId,
      replierName: replierName ?? this.replierName,
      replyText: replyText ?? this.replyText,
      date: date ?? this.date,
    );
  }

  factory Reply.fromJson(Map<String, dynamic> json) {
    return Reply(
      id: (json['id'] as num).toInt(),
      reviewId: (json['reviewId'] as num).toInt(),
      replierName: (json['replierName'] as String?) ?? '',
      replyText: (json['replyText'] as String?) ?? '',
      date: (json['date'] as String?) ?? '',
    );
  }
}

// Data class buat nyimpen satu ulasan buku dari user
// agreeCount dan isAgreedByUser bisa berubah real-time pas user klik agree
// agreedUserIds nyimpen list ID user yang udah kasih agree, disimpen sebagai JSON di database
class Review {
  final int id;
  final int bookId;
  final String reviewerName;
  final double userRating;
  final String comment;
  final int agreeCount;
  final bool isAgreedByUser;
  final bool isAnonymous;
  final List<Reply> replies;
  final String date;
  final List<int> agreedUserIds;

  Review({
    required this.id,
    required this.bookId,
    required this.reviewerName,
    required this.userRating,
    required this.comment,
    this.agreeCount = 0,
    this.isAgreedByUser = false,
    this.isAnonymous = false,
    List<Reply>? replies,
    required this.date,
    List<int>? agreedUserIds,
  })  : replies = replies ?? <Reply>[],
        agreedUserIds = agreedUserIds ?? <int>[];

  Review copyWith({
    int? id,
    int? bookId,
    String? reviewerName,
    double? userRating,
    String? comment,
    int? agreeCount,
    bool? isAgreedByUser,
    bool? isAnonymous,
    List<Reply>? replies,
    String? date,
    List<int>? agreedUserIds,
  }) {
    return Review(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      reviewerName: reviewerName ?? this.reviewerName,
      userRating: userRating ?? this.userRating,
      comment: comment ?? this.comment,
      agreeCount: agreeCount ?? this.agreeCount,
      isAgreedByUser: isAgreedByUser ?? this.isAgreedByUser,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      replies: replies ?? List<Reply>.from(this.replies),
      date: date ?? this.date,
      agreedUserIds: agreedUserIds ?? List<int>.from(this.agreedUserIds),
    );
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['replies'] as List<dynamic>?;
    final rawAgreed = json['agreedUserIds'] as List<dynamic>?;
    return Review(
      id: (json['id'] as num).toInt(),
      bookId: (json['bookId'] as num).toInt(),
      reviewerName: (json['reviewerName'] as String?) ?? '',
      userRating: (json['userRating'] as num).toDouble(),
      comment: (json['comment'] as String?) ?? '',
      agreeCount: (json['agreeCount'] as num?)?.toInt() ?? 0,
      isAgreedByUser: (json['isAgreedByUser'] as bool?) ?? false,
      isAnonymous: (json['isAnonymous'] as bool?) ?? false,
      replies: rawReplies
              ?.map((e) => Reply.fromJson(e as Map<String, dynamic>))
              .toList() ??
          <Reply>[],
      date: (json['date'] as String?) ?? '',
      agreedUserIds:
          rawAgreed?.map((e) => (e as num).toInt()).toList() ?? <int>[],
    );
  }
}

// Data class utama buat representasi satu buku di aplikasi
// publisher dan releaseYear nullable karena data dari JSON kadang bisa kosong
class Book {
  final int id;
  final int categoryId;
  final String title;
  final String author;
  final String synopsis;
  final String isbn;
  final String coverImg;
  final String? publisher;
  final String? releaseYear;
  final List<Review> reviews;

  Book({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.author,
    required this.synopsis,
    required this.isbn,
    required this.coverImg,
    this.publisher = 'Gramedia Pustaka Utama',
    this.releaseYear = '2023',
    List<Review>? reviews,
  }) : reviews = reviews ?? <Review>[];

  // Hitung rata-rata rating dari semua review, kalau belum ada review return 0.0
  double get rating {
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<double>(0.0, (acc, r) => acc + r.userRating);
    return sum / reviews.length;
  }

  // Jumlah total review yang ada di buku ini
  int get totalReviews => reviews.length;

  // Fallback ke publisher default kalau datanya null atau kosong
  String get displayPublisher {
    final p = publisher;
    return (p == null || p.trim().isEmpty) ? 'Gramedia Pustaka Utama' : p;
  }

  // Fallback ke tahun default kalau data tahun rilis null atau kosong
  String get displayReleaseYear {
    final y = releaseYear;
    return (y == null || y.trim().isEmpty) ? '2023' : y;
  }

  // Kalau coverImg kosong, generate URL cover dari Open Library pake ISBN sebagai fallback
  String get displayCoverImg {
    return coverImg.trim().isEmpty
        ? 'https://covers.openlibrary.org/b/isbn/$isbn-M.jpg'
        : coverImg;
  }

  Book copyWith({
    int? id,
    int? categoryId,
    String? title,
    String? author,
    String? synopsis,
    String? isbn,
    String? coverImg,
    String? publisher,
    String? releaseYear,
    List<Review>? reviews,
  }) {
    return Book(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      author: author ?? this.author,
      synopsis: synopsis ?? this.synopsis,
      isbn: isbn ?? this.isbn,
      coverImg: coverImg ?? this.coverImg,
      publisher: publisher ?? this.publisher,
      releaseYear: releaseYear ?? this.releaseYear,
      reviews: reviews ?? List<Review>.from(this.reviews),
    );
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'] as List<dynamic>?;
    return Book(
      id: (json['id'] as num).toInt(),
      categoryId: (json['categoryId'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
      synopsis: (json['synopsis'] as String?) ?? '',
      isbn: (json['isbn'] as String?) ?? '',
      coverImg: (json['coverImg'] as String?) ?? '',
      publisher: (json['publisher'] as String?) ?? 'Gramedia Pustaka Utama',
      releaseYear: (json['releaseYear'] as String?) ?? '2023',
      reviews: rawReviews
              ?.map((e) => Review.fromJson(e as Map<String, dynamic>))
              .toList() ??
          <Review>[],
    );
  }
}

// Data class buat nyimpen info profil user yang login
// bookmarkedBookIds nyimpen list ID buku yang di-bookmark, disimpen sebagai JSON di database
class User {
  final int id;
  final String name;
  final String email;
  final String password;
  final String username;
  final String bio;
  final String joinedDate;
  final String favoriteGenre;
  final List<int> bookmarkedBookIds;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.password = 'password123',
    this.username = '@feizia_reads',
    this.bio = 'Pecinta buku & pembaca setia sastra Indonesia.',
    this.joinedDate = 'September 2026',
    this.favoriteGenre = 'Sastra & Drama',
    List<int>? bookmarkedBookIds,
  }) : bookmarkedBookIds = bookmarkedBookIds ?? <int>[1, 15, 27, 31, 39];

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? username,
    String? bio,
    String? joinedDate,
    String? favoriteGenre,
    List<int>? bookmarkedBookIds,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      joinedDate: joinedDate ?? this.joinedDate,
      favoriteGenre: favoriteGenre ?? this.favoriteGenre,
      bookmarkedBookIds:
          bookmarkedBookIds ?? List<int>.from(this.bookmarkedBookIds),
    );
  }
}

// Sealed class buat nampung histori aktivitas user: bisa berupa review atau balasan
// Dipake di halaman Histori buat nampilin semua riwayat aktivitas user dalam satu list
sealed class UserHistoryItem {
  Book get book;
}

// User nulis review ke sebuah buku
class ReviewHistoryItem extends UserHistoryItem {
  @override
  final Book book;
  final Review review;

  ReviewHistoryItem({
    required this.book,
    required this.review,
  });
}

// User nulis balasan ke review orang lain di sebuah buku
class ReplyHistoryItem extends UserHistoryItem {
  @override
  final Book book;
  final Review originalReview;
  final Reply reply;

  ReplyHistoryItem({
    required this.book,
    required this.originalReview,
    required this.reply,
  });
}
