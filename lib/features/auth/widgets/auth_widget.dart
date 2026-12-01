import 'package:emychat/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(color: AppColors.bg(context), child: child);
  }
}

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.subtitleSpan,
    this.green = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final InlineSpan? subtitleSpan;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final subStyle = TextStyle(
      fontSize: 13.5,
      color: AppColors.textSecondaryOf(context),
      height: 1.4,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: green
                ? AppColors.mint.withValues(alpha: 0.12)
                : AppColors.cardMutedOf(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: green
                  ? AppColors.mint.withValues(alpha: 0.25)
                  : AppColors.borderOf(context),
            ),
          ),
          child: Icon(
            icon,
            color: green ? AppColors.success : AppColors.textOf(context),
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOf(context),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              if (subtitleSpan != null)
                Text.rich(subtitleSpan!, style: subStyle)
              else if (subtitle != null)
                Text(subtitle!, style: subStyle),
            ],
          ),
        ),
      ],
    );
  }
}

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondaryOf(context),
      ),
    ),
  );
}

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.maxLength,
    this.letterSpacing,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;
  final double? letterSpacing;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryOf(context);
    return ListenableBuilder(
      listenable: _focusNode,
      builder: (context, _) {
        final isFocused = _focusNode.hasFocus;
        return Container(
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.inputOf(context),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isFocused ? primary : AppColors.inputBorderOf(context),
              width: isFocused ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              if (widget.prefixIcon != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    widget.prefixIcon,
                    size: 16,
                    color: isFocused ? primary : AppColors.textMutedOf(context),
                  ),
                ),
              ] else
                const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  autofillHints: widget.autofillHints,
                  textInputAction: widget.textInputAction,
                  onSubmitted: widget.onSubmitted,
                  maxLength: widget.maxLength,
                  cursorColor: primary,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textOf(context),
                    letterSpacing: widget.letterSpacing,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    counterText: '',
                    hintText: widget.hint,
                    hintStyle: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              if (widget.suffix != null) widget.suffix!,
            ],
          ),
        );
      },
    );
  }
}

class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.icon,
    this.gradient,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.iconAfter = false,
    this.shadowColor,
  });

  final String label;
  final IconData icon;
  final Gradient? gradient;
  final VoidCallback onPressed;
  final bool loading;
  final String? loadingLabel;
  final bool iconAfter;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryOf(context);
    final onPrimary = AppColors.onPrimaryOf(context);

    final text = Text(
      loading ? (loadingLabel ?? label) : label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: onPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
    );

    final leading = loading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: onPrimary,
            ),
          )
        : Icon(icon, color: onPrimary, size: 17);

    return SizedBox(
      width: double.infinity,
      height: 42,
      child: Material(
        color: primary,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: (AppColors.isDark(context) ? Colors.white : Colors.black)
              .withValues(alpha: 0.12),
          onTap: loading ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: iconAfter && !loading
                  ? [Flexible(child: text), const SizedBox(width: 8), leading]
                  : [leading, const SizedBox(width: 8), Flexible(child: text)],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryOf(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: AppColors.textSecondaryOf(context)),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sleek divider with centered text.
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.borderOf(context), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMutedOf(context),
              letterSpacing: 0.8,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.borderOf(context), thickness: 1)),
      ],
    );
  }
}
