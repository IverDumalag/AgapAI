import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/category_model.dart';

class CategoriesService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all categories
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final response = await _client
          .from('categories')
          .select('*')
          .order('category_name', ascending: true);

      return response
          .map<CategoryModel>((json) => CategoryModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print('CategoriesService: Error fetching categories: ${e.message}');
      return [];
    } catch (e) {
      print('CategoriesService: General error fetching categories: $e');
      return [];
    }
  }

  /// Get category by ID
  Future<CategoryModel?> getCategoryById(int categoryId) async {
    try {
      final response = await _client
          .from('categories')
          .select('*')
          .eq('category_id', categoryId)
          .single();

      return CategoryModel.fromJson(response);
    } on PostgrestException catch (e) {
      print(
          'CategoriesService: Error fetching category $categoryId: ${e.message}');
      return null;
    } catch (e) {
      print('CategoriesService: General error fetching category: $e');
      return null;
    }
  }

  /// Search categories by name
  Future<List<CategoryModel>> searchCategories(String searchTerm) async {
    try {
      final response = await _client
          .from('categories')
          .select('*')
          .ilike('category_name', '%$searchTerm%')
          .order('category_name', ascending: true);

      return response
          .map<CategoryModel>((json) => CategoryModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print('CategoriesService: Error searching categories: ${e.message}');
      return [];
    } catch (e) {
      print('CategoriesService: General error searching categories: $e');
      return [];
    }
  }

  /// Create a new category (admin function)
  Future<CategoryModel?> createCategory(String categoryName) async {
    try {
      final response = await _client
          .from('categories')
          .insert({'category_name': categoryName})
          .select('*')
          .single();

      return CategoryModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('CategoriesService: Error creating category: ${e.message}');
      rethrow;
    } catch (e) {
      print('CategoriesService: General error creating category: $e');
      rethrow;
    }
  }

  /// Update category name (admin function)
  Future<CategoryModel?> updateCategory(
      int categoryId, String newCategoryName) async {
    try {
      final response = await _client
          .from('categories')
          .update({'category_name': newCategoryName})
          .eq('category_id', categoryId)
          .select('*')
          .single();

      return CategoryModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('CategoriesService: Error updating category: ${e.message}');
      rethrow;
    } catch (e) {
      print('CategoriesService: General error updating category: $e');
      rethrow;
    }
  }

  /// Delete category (admin function)
  Future<bool> deleteCategory(int categoryId) async {
    try {
      await _client.from('categories').delete().eq('category_id', categoryId);

      return true;
    } on PostgrestException catch (e) {
      print('CategoriesService: Error deleting category: ${e.message}');
      return false;
    } catch (e) {
      print('CategoriesService: General error deleting category: $e');
      return false;
    }
  }

  /// Get categories with session count
  Future<List<Map<String, dynamic>>> getCategoriesWithSessionCount() async {
    try {
      final response = await _client
          .from('categories')
          .select('*, sessions(count)')
          .order('category_name', ascending: true);

      return response.map<Map<String, dynamic>>((json) {
        final category = CategoryModel.fromJson(json);
        final sessionCount =
            json['sessions'] != null && json['sessions'].isNotEmpty
                ? json['sessions'][0]['count'] as int? ?? 0
                : 0;

        return {
          'category': category,
          'sessionCount': sessionCount,
        };
      }).toList();
    } on PostgrestException catch (e) {
      print(
          'CategoriesService: Error fetching categories with count: ${e.message}');
      return [];
    } catch (e) {
      print(
          'CategoriesService: General error fetching categories with count: $e');
      return [];
    }
  }

  /// Get popular categories (ordered by session count)
  Future<List<Map<String, dynamic>>> getPopularCategories(
      {int limit = 10}) async {
    try {
      final response = await _client
          .from('categories')
          .select('*, sessions(count)')
          .order('sessions.count', ascending: false)
          .limit(limit);

      return response.map<Map<String, dynamic>>((json) {
        final category = CategoryModel.fromJson(json);
        final sessionCount =
            json['sessions'] != null && json['sessions'].isNotEmpty
                ? json['sessions'][0]['count'] as int? ?? 0
                : 0;

        return {
          'category': category,
          'sessionCount': sessionCount,
        };
      }).toList();
    } on PostgrestException catch (e) {
      print(
          'CategoriesService: Error fetching popular categories: ${e.message}');
      return [];
    } catch (e) {
      print('CategoriesService: General error fetching popular categories: $e');
      return [];
    }
  }
}
