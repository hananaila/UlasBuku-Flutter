import 'package:get/get.dart';

import '../controllers/add_review_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../services/book_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<BookService>(BookService(), permanent: true);
    Get.put<BookController>(BookController(), permanent: true);
  }
}

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}

class AddReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddReviewController>(() => AddReviewController());
  }
}
