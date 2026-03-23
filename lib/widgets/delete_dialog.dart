import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/product.provider.dart';
import '../utils/global_color.dart';
import 'app_snack_bar.dart';


class DeleteDialog extends StatelessWidget {
  final int postId;

  const DeleteDialog({super.key, required this.postId});

  /// Static helper — call this instead of showDialog directly
  static Future<void> show(BuildContext context, {required int postId}) {
    return showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => DeleteDialog(postId: postId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Icon
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.errorDim,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 28,
              ),
            ),
            const SizedBox(height: 18),

            // ── Title
            const Text(
              'Delete Post?',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            // ── Subtitle
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // ── Buttons
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final ok =
                    await context.read<ProductProvider>().deleteProduct(postId);
                    if (!context.mounted) return;
                    AppSnackBar.show(
                      context,
                      ok ? 'Post deleted' : 'Delete failed',
                      isError: !ok,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: const Text('Delete'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}