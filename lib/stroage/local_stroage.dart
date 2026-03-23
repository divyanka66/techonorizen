import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/product_model.dart';

class PostLocalService {
  static const String postsKey = 'posts_list';

  Future<void> savePosts(List<ProductModel> posts) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> encodedList = posts
        .map((post) => jsonEncode(post.toJson()))
        .toList();

    await prefs.setStringList(postsKey, encodedList);
  }

  Future<List<ProductModel>> getPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? encodedList = prefs.getStringList(postsKey);

    if (encodedList == null || encodedList.isEmpty) {
      return [];
    }

    return encodedList
        .map((item) => ProductModel.fromJson(jsonDecode(item)))
        .toList();
  }

  Future<void> clearPosts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(postsKey);
  }
}