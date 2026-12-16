import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../AppFunctions/app_colors.dart';
import '../../AppFunctions/app_dimensions.dart';

class CustomShimmerWidget extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const CustomShimmerWidget({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceVariant,
      highlightColor: const Color(0xFFE2E8F0),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: borderRadius ?? AppDimensions.roundedMd,
        ),
      ),
    );
  }
}

typedef ShimmerLoader = CustomShimmerWidget;
