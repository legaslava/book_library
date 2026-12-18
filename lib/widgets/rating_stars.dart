import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;

  const RatingStars(
      {super.key, required this.rating, this.size = 32, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= 5; star++)
          InkWell(
            onTap: onChanged == null ? null : () => onChanged!(star),
            child: Icon(
              star <= rating ? Icons.star : Icons.star_border,
              size: size,
              color: Colors.amber.shade700,
            ),
          ),
      ],
    );
  }
}
