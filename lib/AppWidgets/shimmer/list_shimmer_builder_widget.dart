import 'package:flutter/material.dart';
import 'custom_shimmer_widget.dart';

class ListShimmerBuilderWidget extends StatelessWidget {
  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  const ListShimmerBuilderWidget({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 96,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => CustomShimmerWidget(width: double.infinity, height: itemHeight),
    );
  }
}
