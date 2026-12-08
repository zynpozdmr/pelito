import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'product_image.dart';

const double kCardInset = 12;

class ProductCard extends StatelessWidget {
  final Products product;
  final VoidCallback onTap;

  final Widget? topLeft;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.topLeft,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: ProductImage(url: product.thumbnail)),
                  if (topLeft != null)
                    Positioned(top: kCardInset, left: kCardInset, child: topLeft!),
                  Positioned(
                    top: kCardInset,
                    right: kCardInset,
                    child: RatingBadge(rating: product.rating ?? 0),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(kCardInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description ?? ApiService.categoryLabel(product.category),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${(product.price ?? 0).toStringAsFixed(2)}',
                    style: AppTextStyles.price,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RatingBadge extends StatelessWidget {
  final double rating;
  final bool large;

  const RatingBadge({super.key, required this.rating, this.large = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 10 : 8, vertical: large ? 5 : 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: large ? 16 : 14, color: AppColors.star),
          SizedBox(width: large ? 3 : 2),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(fontSize: large ? 13 : 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
