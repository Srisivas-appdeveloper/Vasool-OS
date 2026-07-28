import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/tokens/app_tokens.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.useGradient = false,
    super.key,
  });

  final bool expand;
  final IconData? icon;
  final bool isLoading;
  final String label;
  final VoidCallback? onPressed;
  final bool useGradient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Both the gradient variant and the default FilledButton put this text
    // on a primary-colored surface, so `onPrimary` is correct either way —
    // it's also what FilledButton would resolve to automatically, made
    // explicit here since this widget overrides the label's TextStyle.
    final Color onPrimary = theme.colorScheme.onPrimary;
    final Widget labelWidget = Text(
      label,
      style: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: onPrimary,
      ),
    );

    final Widget loadingWidget = SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(onPrimary),
      ),
    );

    if (useGradient && !isLoading && onPressed != null) {
      return Container(
        height: 52,
        width: expand ? double.infinity : null,
        decoration: BoxDecoration(
          gradient: AppGradients.primaryHeader,
          borderRadius: AppRadii.medium,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: AppRadii.medium,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      Icon(icon, color: onPrimary, size: 20),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    labelWidget,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final Widget child = isLoading ? loadingWidget : labelWidget;
    final Widget button = icon == null || isLoading
        ? FilledButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          )
        : FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: child,
          );

    return expand ? SizedBox(width: double.infinity, height: 52, child: button) : SizedBox(height: 52, child: button);
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    super.key,
  });

  final bool expand;
  final IconData? icon;
  final bool isLoading;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget child = isLoading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
          )
        : Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          );

    final Widget button = icon == null || isLoading
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: child,
          );

    return expand ? SizedBox(width: double.infinity, height: 52, child: button) : SizedBox(height: 52, child: button);
  }
}
