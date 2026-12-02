import 'package:get/get.dart';

import '../controllers/add_review_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../services/book_service.dart';

// Mendaftarkan service dan controller utama supaya bisa dipakai di semua halaman
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<BookService>(BookService(), permanent: true);
    Get.put<BookController>(BookController(), permanent: true);
  }
}

// Binding untuk halaman login dan register
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}

// Binding untuk halaman tambah ulasan
class AddReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddReviewController>(() => AddReviewController());
  }
}
