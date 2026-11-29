import 'package:get/get.dart';

import '../controllers/add_review_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../services/book_service.dart';

/// Binding utama aplikasi yang mendaftarkan Service dan Controller global
/// agar tersedia di seluruh halaman.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<BookService>(BookService(), permanent: true);
    Get.put<BookController>(BookController(), permanent: true);
  }
}

/// Binding khusus untuk alur Login & Register.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}

/// Binding khusus untuk halaman Tambah Ulasan.
class AddReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddReviewController>(() => AddReviewController());
  }
}
