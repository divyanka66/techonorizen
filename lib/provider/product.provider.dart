import 'package:flutter/cupertino.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../model/product_model.dart';
import '../repository/product_repo.dart';
import '../stroage/local_stroage.dart';

class ProductProvider extends ChangeNotifier {
  final Dio _dio  = Dio(
    BaseOptions(
      baseUrl: ProductRepo.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  final PostLocalService _localService = PostLocalService();

  static const int pageSize = 10;

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  String errorMessage = '';
  String searchQuery = '';

  List<ProductModel> postsList = [];
  List<ProductModel> filteredPostsList = [];
  List<ProductModel> visiblePosts = [];

  AuthProvider() {
    // _dio = Dio(
    //   BaseOptions(
    //     baseUrl: ProductRepo.baseUrl,
    //     connectTimeout: const Duration(seconds: 10),
    //     receiveTimeout: const Duration(seconds: 10),
    //     headers: {
    //       'Accept': 'application/json',
    //       'Content-Type': 'application/json',
    //     },
    //   ),
    // );
  }

  Future<void> getProduct({int limit = 10, int skip = 0}) async {
    isLoading = true;
    errorMessage = '';
    if (skip == 0) {
      hasMore = true;
      postsList = [];
      filteredPostsList = [];
      visiblePosts = [];
    }
    notifyListeners();

    try {
      final response = await _dio.get(
        '${ProductRepo.posts}?limit=$limit&skip=$skip',
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data;

        final List products = data['products'] ?? [];

        final List<ProductModel> fetchedProducts = products
            .map((e) => ProductModel.fromJson(e))
            .toList();

        if (skip == 0) {
          postsList = fetchedProducts;
        } else {
          postsList.addAll(fetchedProducts);
        }
        await _localService.savePosts(postsList);
        _applyFilter(resetVisible: true);
        final int total = data['total'] ?? 0;
        hasMore = postsList.length < total;
      } else {
        errorMessage = 'Failed with status: ${response.statusCode}';
      }
    } on DioException catch (e) {
      errorMessage = 'Network error: ${e.message}';
      if (skip == 0) {
        await _tryLoadLocal();
      }
    } catch (e) {
      if (skip == 0) {
        await _tryLoadLocal(fallback: e.toString());
      } else {
        errorMessage = e.toString();
      }
    }
    isLoading = false;
    notifyListeners();
  }

  Future<bool> addProduct({
    required String title,
    required String description,
    required num price,
    required num rating,
    required int stock,
    required int id,
  }) async {
    try {
      final response = await _dio.post(
        '${ProductRepo.posts}/add',
        data: {
          'id': id,
          'title': title,
          'description': description,
          'price': price,
          'rating': rating,
          'stock': stock,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final newProduct = ProductModel.fromJson(
          Map<String, dynamic>.from(response.data),
        );

        postsList.insert(
          0,
          newProduct.copyWith(
            id: newProduct.id == 0
                ? DateTime.now().millisecondsSinceEpoch
                : newProduct.id,
          ),
        );

        await _localService.savePosts(postsList);
        _applyFilter(resetVisible: true);
        notifyListeners();
        return true;
      } else {
        errorMessage = 'Add failed with status: ${response.statusCode}';
        notifyListeners();
      }
    } on DioException catch (e) {
      errorMessage = 'Add failed: ${e.response?.data ?? e.message}';
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }

    return false;
  }

  Future<bool> updateProduct({
    required int id,
    required String title,
    required String description,
    required num price,
    required num rating,
    required int stock,
  }) async {
    try {
      final response = await _dio.put(
        '${ProductRepo.posts}/$id',
        data: {
          'id':id,
          'title': title,
          'description': description,
          'price': price,
          'rating': rating,
          'stock': stock,
        },
      );

      if (response.statusCode == 200) {
        final updated = ProductModel.fromJson(
          Map<String, dynamic>.from(response.data),
        );

        final index = postsList.indexWhere((p) => p.id == id);

        if (index != -1) {
          postsList[index] = updated;
          await _localService.savePosts(postsList);
          _applyFilter(resetVisible: false);
          notifyListeners();
        }
        return true;
      }
    } on DioException catch (e) {
      errorMessage = 'Update failed: ${e.response?.data ?? e.message}';
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
    return false;
  }
  Future<bool> deleteProduct(int id) async {
    try {
      final response = await _dio.delete('${ProductRepo.posts}/$id');

      if (response.statusCode == 200 || response.statusCode == 204) {
        postsList.removeWhere((p) => p.id == id);
        await _localService.savePosts(postsList);
        _applyFilter(resetVisible: false);
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      errorMessage = 'Delete failed: ${e.message}';
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
    return false;
  }

  void updateSearchQuery(String value) {
    searchQuery = value;
    _applyFilter(resetVisible: true);
    notifyListeners();
  }

  void _applyFilter({required bool resetVisible}) {
    if (searchQuery.trim().isEmpty) {
      filteredPostsList = List.from(postsList);
    } else {
      final q = searchQuery.toLowerCase().trim();
      filteredPostsList = postsList.where((p) {
        return p.title.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
      }).toList();
    }
    if (resetVisible) {
      visiblePosts = filteredPostsList.take(pageSize).toList();
    } else {
      final currentLength = visiblePosts.length;
      visiblePosts = filteredPostsList.take(currentLength).toList();
    }

    hasMore = visiblePosts.length < filteredPostsList.length;
  }

  Future<void> loadMorePosts() async {
    if (isLoadingMore || !hasMore) return;

    isLoadingMore = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final nextCount = visiblePosts.length + pageSize;
    visiblePosts = filteredPostsList.take(nextCount).toList();
    hasMore = visiblePosts.length < filteredPostsList.length;

    isLoadingMore = false;
    notifyListeners();
  }

  Future<void> _tryLoadLocal({String? fallback}) async {
    final local = await _localService.getPosts();
    if (local.isNotEmpty) {
      postsList = local;
      errorMessage = '';
      _applyFilter(resetVisible: true);
    } else {
      errorMessage = fallback ?? errorMessage;
    }
  }

  Future<void> loadLocalPosts() async {
    isLoading = true;
    notifyListeners();

    final local = await _localService.getPosts();
    postsList = local;
    _applyFilter(resetVisible: true);

    isLoading = false;
    notifyListeners();
  }
}
