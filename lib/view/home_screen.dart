import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/product.provider.dart';
import '../utils/global_color.dart';
import '../widgets/add_edit_dialog.dart';
import '../widgets/custom_textfiled.dart';
import '../widgets/delete_dialog.dart';
import '../widgets/loading_view.dart';
import '../widgets/post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _fabAnim;

  @override
  void initState() {
    super.initState();

    _fabAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scrollController.addListener(_onScroll);

    Future.microtask(() async {
      await context.read<ProductProvider>().getProduct();
      _fabAnim.forward();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMorePosts();
    }
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    _scrollController.dispose();
    _fabAnim.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    context.read<ProductProvider>().updateSearchQuery(value);
    setState(() {});
  }

  void _onSearchClear() {
    searchCtrl.clear();
    context.read<ProductProvider>().updateSearchQuery('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Posts',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                if (!provider.isLoading && provider.errorMessage.isEmpty)
                  Text(
                    '${provider.filteredPostsList.length} posts',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () {
                  _onSearchClear();
                  provider.getProduct();
                },
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textSecondary,
                ),
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: ScaleTransition(
            scale: CurvedAnimation(
              parent: _fabAnim,
              curve: Curves.elasticOut,
            ),
            child: FloatingActionButton.extended(
              onPressed: () => AddEditPostPage.open(context),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 6,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'New Post',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: SearchTextField(
                  controller: searchCtrl,
                  hint: 'Search by title or body...',
                  onChanged: _onSearchChanged,
                  onClear: _onSearchClear,
                ),
              ),
              Expanded(
                child: _buildBody(provider),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.isLoading) {
      return const LoadingView();
    }
    if (provider.errorMessage.isNotEmpty) {
      return ErrorView(
        message: provider.errorMessage,
        onRetry: provider.getProduct,
      );
    }
    if (provider.filteredPostsList.isEmpty) {
      return EmptyView(isSearching: searchCtrl.text.isNotEmpty);
    }

    return PostList(provider: provider, scrollController: _scrollController);
  }
}

class PostList extends StatelessWidget {
  final ProductProvider provider;
  final ScrollController scrollController;

  const PostList({
    required this.provider,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: provider.visiblePosts.length + (provider.hasMore ? 1 : 0),
      itemBuilder: (ctx, i) {
        if (i < provider.visiblePosts.length) {
          final post = provider.visiblePosts[i];
          return PostCard(
            post: post,
            onEdit: () => AddEditPostPage.open(context, post: post),
            onDelete: () => DeleteDialog.show(context, postId: post.id),
          );
        }

        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}