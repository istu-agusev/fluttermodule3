import 'package:flutter/material.dart';
import '../../core/api/post_api_client.dart';
import '../../core/exceptions/api_exception.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final api = PostApiClient();

  List<Map<String, dynamic>> posts = [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  Future<void> loadPosts() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await api.getPosts();
      setState(() => posts = data);
    } on ApiException catch (e) {
      setState(() => error = e.message);
    } finally {
      setState(() => loading = false);
    }
  }

  // ---------- DIALOG ----------
  Future<Map<String, String>?> showPostDialog({
    String? initialTitle,
    String? initialBody,
  }) async {
    final titleController =
    TextEditingController(text: initialTitle ?? '');
    final bodyController =
    TextEditingController(text: initialBody ?? '');

    return await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(initialTitle == null ? 'Create Post' : 'Edit Post'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text.trim();
              final body = bodyController.text.trim();

              if (title.isEmpty || body.isEmpty) return;

              Navigator.pop(context, {
                'title': title,
                'body': body,
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------- CREATE ----------
  Future<void> createPost() async {
    final result = await showPostDialog();
    if (result == null) return;

    final tempPost = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'title': result['title'],
      'body': result['body'],
      'userId': 1,
    };

    setState(() => posts.insert(0, tempPost));

    try {
      final newPost = await api.createPost(
        result['title']!,
        result['body']!,
        1,
      );

      setState(() {
        final index =
        posts.indexWhere((p) => p['id'] == tempPost['id']);
        if (index != -1) posts[index] = newPost;
      });
    } catch (e) {
      setState(() => posts.remove(tempPost));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create failed')),
      );
    }
  }

  // ---------- EDIT ----------
  Future<void> editPost(Map<String, dynamic> post) async {
    final result = await showPostDialog(
      initialTitle: post['title'],
      initialBody: post['body'],
    );

    if (result == null) return;

    final index = posts.indexWhere((p) => p['id'] == post['id']);
    if (index == -1) return;

    final oldPost = Map<String, dynamic>.from(posts[index]);

    setState(() {
      posts[index] = {
        ...posts[index],
        'title': result['title'],
        'body': result['body'],
      };
    });

    try {
      final updated = await api.updatePost(
        post['id'],
        title: result['title'],
        body: result['body'],
      );

      setState(() => posts[index] = updated);
    } catch (e) {
      setState(() => posts[index] = oldPost);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Update failed')),
      );
    }
  }

  // ---------- DELETE ----------
  Future<void> deletePost(int id) async {
    final index = posts.indexWhere((p) => p['id'] == id);
    if (index == -1) return;

    final removed = posts[index];
    setState(() => posts.removeAt(index));

    try {
      await api.deletePost(id);
    } catch (e) {
      setState(() => posts.insert(index, removed));
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        actions: [
          IconButton(
            onPressed: createPost,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: posts.length,
        itemBuilder: (_, i) {
          final post = posts[i];

          return ListTile(
            title: Text(post['title'] ?? ''),
            subtitle: Text(post['body'] ?? ''),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => editPost(post),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => deletePost(post['id']),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}