import 'package:flutter/material.dart';

class BookmarkIcon extends StatelessWidget {
  const BookmarkIcon({super.key, required this.isSaved, this.color});

  final bool isSaved;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        isSaved ? Icons.bookmark : Icons.bookmark_border,
        key: ValueKey(isSaved),
        color: isSaved ? color : null,
      ),
    );
  }
}
