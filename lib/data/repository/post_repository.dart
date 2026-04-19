import '../api/api_client.dart';
import '../model/post.dart';

class PostRepository {
  final ApiClient apiClient;

  PostRepository({required this.apiClient});

  Future<List<Post>> getPosts() async {
    final data = await apiClient.get('posts');
    return (data as List).map((item) => Post.fromJson(item)).toList();
  }
}
