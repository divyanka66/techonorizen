import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/product_model.dart';
import '../provider/product.provider.dart';
import '../utils/global_color.dart';
import 'app_snack_bar.dart';
import 'custom_textfiled.dart';

class AddEditPostPage extends StatefulWidget {
  final ProductModel? post;

  const AddEditPostPage({super.key, this.post});

  static Future<void> open(BuildContext context, {ProductModel? post}) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditPostPage(post: post),
      ),
    );
  }

  @override
  State<AddEditPostPage> createState() => _AddEditPostPageState();
}

class _AddEditPostPageState extends State<AddEditPostPage> {
  late final TextEditingController idCtrl;
  late final TextEditingController titleCtrl;
  late final TextEditingController bodyCtrl;
  late TextEditingController descriptionCtrl;
  late TextEditingController priceCtrl;
  late TextEditingController ratingCtrl;
  late TextEditingController stockCtrl;
  bool _isSubmitting = false;

  bool get _isEdit => widget.post != null;

  @override
  void initState() {
    super.initState();
    //idCtrl = TextEditingController(text: widget.post?.id ?? '');
    titleCtrl = TextEditingController(text: widget.post?.title ?? '');
    bodyCtrl = TextEditingController(text: widget.post?.description ?? '');
    descriptionCtrl =
        TextEditingController(text: widget.post?.description ?? '');
    priceCtrl = TextEditingController(
      text: widget.post != null ? widget.post!.price.toString() : '',
    );
    ratingCtrl = TextEditingController(
      text: widget.post != null ? widget.post!.rating.toString() : '',
    );
    stockCtrl = TextEditingController(
      text: widget.post != null ? widget.post!.stock.toString() : '',
    );
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    bodyCtrl.dispose();
    descriptionCtrl.dispose();
    priceCtrl.dispose();
    ratingCtrl.dispose();
    stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final title = titleCtrl.text.trim();
    final description = descriptionCtrl.text.trim();
    final price = num.tryParse(priceCtrl.text.trim()) ?? 0;
    final rating = num.tryParse(ratingCtrl.text.trim()) ?? 0;
    final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;

    if (title.isEmpty || description.isEmpty) {
      AppSnackBar.error(context, 'Title and Description are required');
      return;
    }

    setState(() => _isSubmitting = true);

    final provider = context.read<ProductProvider>();
    bool ok;

    if (!_isEdit) {
      ok = await provider.addProduct(
        title: title,
        description: description,
        price: price,
        rating: rating,
        stock: stock,
        id: widget.post!.id,
      );
    } else {
      ok = await provider.updateProduct(
        id: widget.post!.id,
        title: title,
        description: description,
        price: price,
        rating: rating,
        stock: stock,
      );
    }

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    Navigator.pop(context);

    AppSnackBar.show(
      context,
      ok ? (_isEdit ? 'Product updated!' : 'Product added!') : 'Operation failed',
      isError: !ok,
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          _isEdit ? 'Edit Post' : 'New Post',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PageHeader(isEdit: _isEdit),
                const SizedBox(height: 22),

                CustomTextField(
                  controller: titleCtrl,
                  label: 'TITLE',
                  hint: 'Enter post title...',
                  prefixIcon: Icons.title_rounded,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: bodyCtrl,
                  label: 'Description',
                  hint: 'Write your content...',
                  prefixIcon: Icons.notes_rounded,
                  maxLines: 4,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: priceCtrl,
                  label: 'Price',
                  hint: 'Write your price',
                  prefixIcon: Icons.money,
                  maxLines: 1,
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: ratingCtrl,
                  label: 'Rating',
                  hint: 'Write your Rating',
                  prefixIcon: Icons.star_border,
                  maxLines: 1,
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: stockCtrl,
                  label: 'Stock',
                  hint: 'Write your Stock',
                  maxLines: 1,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _onSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(_isEdit ? 'Update' : 'Add Post'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final bool isEdit;

  const _PageHeader({required this.isEdit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isEdit ? Icons.edit_rounded : Icons.add_rounded,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Text(
          isEdit ? 'Edit Post' : 'New Post',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}