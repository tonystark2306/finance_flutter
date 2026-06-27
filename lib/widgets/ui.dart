// shadcn/ui-style primitives ported to Flutter widgets.
import 'package:flutter/material.dart';
import '../theme.dart';

// ----------------------------- Card -----------------------------
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? foreground;
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget content = child;
    if (foreground != null) {
      content = DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: content,
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: content,
    );
  }
}

// ----------------------------- Button -----------------------------
enum BtnVariant { primary, destructive, outline, ghost, secondary }

enum BtnSize { normal, icon }

class AppButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final BtnVariant variant;
  final BtnSize size;
  final bool fullWidth;
  const AppButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = BtnVariant.primary,
    this.size = BtnSize.normal,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Color bg;
    Color fg;
    BoxBorder? border;
    switch (variant) {
      case BtnVariant.primary:
        bg = p.primary;
        fg = p.primaryForeground;
        break;
      case BtnVariant.destructive:
        bg = p.danger;
        fg = Colors.white;
        break;
      case BtnVariant.secondary:
        bg = p.muted;
        fg = p.foreground;
        break;
      case BtnVariant.outline:
        bg = Colors.transparent;
        fg = p.foreground;
        border = Border.all(color: p.border);
        break;
      case BtnVariant.ghost:
        bg = Colors.transparent;
        fg = p.foreground;
        break;
    }
    final disabled = onPressed == null;
    final isIcon = size == BtnSize.icon;
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: Container(
            width: fullWidth ? double.infinity : (isIcon ? 40 : null),
            height: isIcon ? 40 : 40,
            padding: isIcon
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: border,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: fg,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 18),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Row of [icon, label] used inside buttons (mirrors `<Plus /> Add`).
class BtnContent extends StatelessWidget {
  final IconData? icon;
  final String label;
  const BtnContent(this.label, {super.key, this.icon});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 6)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

// ----------------------------- Input -----------------------------
class AppLabel extends StatelessWidget {
  final String text;
  const AppLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      );
}

class AppInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final bool readOnly;
  final VoidCallback? onTap;
  const AppInput({
    super.key,
    this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.onChanged,
    this.initialValue,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      obscureText: obscure,
      keyboardType: keyboardType,
      onChanged: onChanged,
      readOnly: readOnly,
      onTap: onTap,
      style: TextStyle(color: p.foreground, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.mutedForeground),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        filled: true,
        fillColor: p.background,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.ring),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.border),
        ),
      ),
    );
  }
}

// ----------------------------- Select -----------------------------
class SelectOption<T> {
  final T value;
  final String label;
  const SelectOption(this.value, this.label);
}

class AppSelect<T> extends StatelessWidget {
  final T value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  const AppSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          dropdownColor: p.card,
          style: TextStyle(color: p.foreground, fontSize: 14),
          icon: Icon(Icons.expand_more, color: p.mutedForeground, size: 18),
          items: options
              .map((o) => DropdownMenuItem<T>(
                    value: o.value,
                    child: Text(o.label, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

// ----------------------------- Badge -----------------------------
enum BadgeVariant { success, danger, warning }

class AppBadge extends StatelessWidget {
  final String text;
  final BadgeVariant variant;
  const AppBadge(this.text, {super.key, required this.variant});
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = switch (variant) {
      BadgeVariant.success => p.success,
      BadgeVariant.danger => p.danger,
      BadgeVariant.warning => p.warning,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ----------------------------- Progress -----------------------------
class AppProgress extends StatelessWidget {
  final num percent; // 0..100
  final Color? indicatorColor;
  const AppProgress({super.key, required this.percent, this.indicatorColor});
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final v = (percent.clamp(0, 100)) / 100.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: v.toDouble(),
        minHeight: 8,
        backgroundColor: p.muted,
        valueColor:
            AlwaysStoppedAnimation(indicatorColor ?? p.primary),
      ),
    );
  }
}

// ----------------------------- Skeleton -----------------------------
class Skeleton extends StatelessWidget {
  final double? width;
  final double height;
  const Skeleton({super.key, this.width, this.height = 16});
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: p.muted,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

// ----------------------------- Toast -----------------------------
void toast(BuildContext context, String message, {bool error = false}) {
  final p = Theme.of(context).extension<AppPalette>()!;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: error ? p.danger : p.success,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ));
}
