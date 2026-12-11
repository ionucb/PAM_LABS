import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/product_details.dart';
import '../../../widgets/app_network_image.dart';
import '../../../widgets/rating_stars.dart';

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.details});

  final ProductDetails details;

  @override
  Widget build(BuildContext context) {
    final rating = details.rating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rating != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('OUT OF 5',
                    style: TextStyle(color: AppColors.grey, fontSize: 12)),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RatingStars(rating: rating, size: 18),
                  const SizedBox(height: 4),
                  Text('${details.ratingCount} ratings',
                      style: const TextStyle(color: AppColors.grey)),
                ],
              ),
            ],
          ),
        const SizedBox(height: 12),
        for (final share in details.ratingBreakdown) _RatingBar(share: share),
        if (details.reviews.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '${details.reviewCount} reviews',
            style: const TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 8),
          for (final review in details.reviews) ReviewCard(review: review),
        ],
      ],
    );
  }
}

class _RatingBar extends StatelessWidget {
  const _RatingBar({required this.share});

  final RatingShare share;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text('${share.stars}',
                style: const TextStyle(color: AppColors.primary)),
          ),
          const Icon(Icons.star_rounded, size: 14, color: AppColors.star),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: share.percentage / 100,
                minHeight: 6,
                backgroundColor: AppColors.surface,
                color: AppColors.star,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${share.percentage}%',
              textAlign: TextAlign.right,
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppNetworkImage(
            url: review.avatarUrl,
            width: 40,
            height: 40,
            borderRadius: BorderRadius.circular(20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.author,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Text(review.createdAtLabel,
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                RatingStars(rating: review.rating, size: 14),
                const SizedBox(height: 6),
                Text(review.text,
                    style: const TextStyle(color: AppColors.grey, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
