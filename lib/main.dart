import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/api/api_client.dart';
import 'data/repository/post_repository.dart';
import 'ui/viewmodel/post_viewmodel.dart';

void main() {
  // 의존성 설정: ApiClient와 PostRepository 인스턴스를 생성합니다.
  final apiClient = ApiClient(baseUrl: 'https://jsonplaceholder.typicode.com');
  final postRepository = PostRepository(apiClient: apiClient);

  runApp(
    // 앱의 최상위 위젯에서 PostViewModel을 제공합니다.
    ChangeNotifierProvider(
      create: (context) => PostViewModel(postRepository: postRepository),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Architecture Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const PostScreen(),
    );
  }
}

// 게시물 목록을 보여주는 화면입니다.
class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  @override
  void initState() {
    super.initState();
    // 위젯이 빌드된 후 첫 프레임에서 게시물을 가져옵니다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PostViewModel>(context, listen: false).fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
      ),
      // Consumer 위젯을 사용하여 PostViewModel의 변경 사항을 구독합니다.
      body: Consumer<PostViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.posts.isEmpty) {
            return const Center(child: Text('No posts found.'));
          }

          return ListView.builder(
            itemCount: viewModel.posts.length,
            itemBuilder: (context, index) {
              final post = viewModel.posts[index];
              return ListTile(
                title: Text(post.title),
                subtitle: Text(post.body),
              );
            },
          );
        },
      ),
    );
  }
}
