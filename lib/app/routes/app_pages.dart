import 'package:get/get.dart';

import '../bindings/app_bindings.dart';
import '../views/add_review_view.dart';
import '../views/all_reviews_view.dart';
import '../views/author_books_view.dart';
import '../views/book_detail_view.dart';
import '../views/login_view.dart';
import '../views/main_view.dart';
import '../views/register_view.dart';
import '../views/review_history_view.dart';
import '../views/saved_books_view.dart';
import '../views/splash_view.dart';
import 'app_routes.dart';

// Menghubungkan setiap route dengan halaman dan binding-nya
class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.main,
      page: () => const MainView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.bookDetail,
      page: () => const BookDetailView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.allReviews,
      page: () => const AllReviewsView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.authorBooks,
      page: () => const AuthorBooksView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.savedBooks,
      page: () => const SavedBooksView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.reviewHistory,
      page: () => const ReviewHistoryView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.addReview,
      page: () => const AddReviewView(),
      binding: AddReviewBinding(),
    ),
  ];
}
