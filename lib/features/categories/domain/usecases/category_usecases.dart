import '../entities/category.dart';
import '../repositories/category_repository.dart';

class GetAllCategories {
  final CategoryRepository repository;

  GetAllCategories(this.repository);

  Future<List<Category>> call() async {
    return await repository.getAllCategories();
  }
}

class GetCategoryById {
  final CategoryRepository repository;

  GetCategoryById(this.repository);

  Future<Category?> call(String id) async {
    return await repository.getCategoryById(id);
  }
}

class CreateCategory {
  final CategoryRepository repository;

  CreateCategory(this.repository);

  Future<void> call(Category category) async {
    return await repository.createCategory(category);
  }
}

class UpdateCategory {
  final CategoryRepository repository;

  UpdateCategory(this.repository);

  Future<void> call(Category category) async {
    return await repository.updateCategory(category);
  }
}

class DeleteCategory {
  final CategoryRepository repository;

  DeleteCategory(this.repository);

  Future<void> call(String id) async {
    return await repository.deleteCategory(id);
  }
}
