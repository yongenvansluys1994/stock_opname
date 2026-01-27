import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_constants.dart';

/// Widget helper untuk membuat container dengan gradient
class GradientContainer extends StatelessWidget {
  final Widget child;
  final LinearGradient? gradient;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;

  const GradientContainer({
    Key? key,
    required this.child,
    this.gradient,
    this.borderRadius,
    this.padding,
    this.margin,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient ?? AppColors.primaryGradient,
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: child,
    );
  }
}

/// Widget helper untuk AppBar dengan gradient
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? titleWidget; // optional custom title widget
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final LinearGradient? gradient;
  final double? titleFontSize; // optional custom title size
  final IconThemeData? iconTheme; // tambahan: custom icon theme
  final double? toolbarHeight; // custom toolbar height

  const GradientAppBar({
    Key? key,
    required this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.gradient,
    this.titleFontSize,
    this.iconTheme,
    this.toolbarHeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: preferredSize,
      child: GradientContainer(
        gradient: gradient ?? AppColors.primaryGradient,
        borderRadius: BorderRadius.zero,
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0.5,
          centerTitle: centerTitle,
          leading: leading,
          title: titleWidget != null
              ? titleWidget!
              : Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize:
                        titleFontSize ?? ResponsiveDimensions.fontSizeTitle,
                    fontWeight: FontWeight.bold,
                  ),
                ),
          actions: actions,
          toolbarHeight: preferredSize.height,
          iconTheme:
              iconTheme ?? const IconThemeData(color: AppColors.iconWhite),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? ResponsiveDimensions.appBarHeight);
}
