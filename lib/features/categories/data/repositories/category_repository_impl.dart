import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../dao/category_dao.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryDao categoryDao;

  CategoryRepositoryImpl(this.categoryDao);

  @override
  Future<List<Category>> getAllCategories() async {
    return await categoryDao.getAllCategories();
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    return await categoryDao.getCategoryById(id);
  }

  @override
  Future<void> createCategory(Category category) async {
    return await categoryDao.insertCategory(category);
  }

  @override
  Future<void> updateCategory(Category category) async {
    return await categoryDao.updateCategory(category);
  }

  @override
  Future<void> deleteCategory(String id) async {
    return await categoryDao.deleteCategory(id);
  }
}
