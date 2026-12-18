import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  final String? url;
  final double width;
  final double height;

  const BookCover(
      {super.key, required this.url, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.book),
    );
    if (url == null) return placeholder;
    return Image.network(
      url!,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
