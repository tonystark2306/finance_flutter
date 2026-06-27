// shadcn/ui-style primitives ported to Flutter widgets.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../format.dart';

// ----------------------------- Card -----------------------------
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? foreground;
  final Gradient? gradient;
  final List<BoxShadow>? shadow;
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.foreground,
    this.gradient,
    this.shadow,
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
        color: gradient == null ? (color ?? p.card) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(12),
        border: gradient == null ? Border.all(color: p.border) : null,
        boxShadow: shadow,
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
  final bool haptic;
  const AppButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = BtnVariant.primary,
    this.size = BtnSize.normal,
    this.fullWidth = false,
    this.haptic = true,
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
          onTap: onPressed == null
              ? null
              : () {
                  if (haptic) HapticFeedback.selectionClick();
                  onPressed!();
                },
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
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v.toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 8,
          backgroundColor: p.muted,
          valueColor: AlwaysStoppedAnimation(indicatorColor ?? p.primary),
        ),
      ),
    );
  }
}

// ----------------------------- Skeleton (shimmer) -----------------------------
class Skeleton extends StatefulWidget {
  final double? width;
  final double height;
  const Skeleton({super.key, this.width, this.height = 16});
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final base = p.muted;
    final highlight = Color.alphaBlend(
        p.mutedForeground.withValues(alpha: 0.18), p.muted);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final dx = (_c.value * 2) - 1; // -1 → 1
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(dx - 0.6, 0),
                end: Alignment(dx + 0.6, 0),
                colors: [base, highlight, base],
                stops: const [0.35, 0.5, 0.65],
              ),
            ),
          );
        },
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

// ----------------------------- Animated money -----------------------------
/// Counts up from 0 to [amount] and formats with [formatMoney]. Re-animates
/// whenever [amount] changes.
class AnimatedMoney extends StatelessWidget {
  final int amount;
  final String currency;
  final TextStyle? style;
  const AnimatedMoney(this.amount,
      {super.key, required this.currency, this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(amount),
      tween: Tween(begin: 0, end: amount.toDouble()),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) =>
          Text(formatMoney(value.round(), currency), style: style),
    );
  }
}

// ----------------------------- Appear animation -----------------------------
/// Fades + slides a list item in, staggered by [index]. Subtle and short so it
/// stays pleasant even when lists re-render after a refresh.
class AppearAnim extends StatefulWidget {
  final int index;
  final Widget child;
  const AppearAnim({super.key, required this.index, required this.child});
  @override
  State<AppearAnim> createState() => _AppearAnimState();
}

class _AppearAnimState extends State<AppearAnim>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    // Cap the stagger so long lists don't crawl in.
    final delayMs = (widget.index.clamp(0, 6)) * 35;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (context, child) => Opacity(
        opacity: _a.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _a.value) * 10),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

// ----------------------------- Confirm dialog -----------------------------
/// Reusable confirmation prompt for destructive actions. Returns true if the
/// user confirmed. Mirrors the AlertDialog used for account deletion.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  bool destructive = true,
}) async {
  final p = context.palette;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: p.card,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Cancel', style: TextStyle(color: p.mutedForeground)),
        ),
        TextButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            Navigator.pop(ctx, true);
          },
          child: Text(confirmLabel,
              style: TextStyle(
                  color: destructive ? p.danger : p.primary,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
  return ok ?? false;
}

// ----------------------------- Empty state -----------------------------
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: p.muted, shape: BoxShape.circle),
            child: Icon(icon, size: 34, color: p.mutedForeground),
          ),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: p.mutedForeground)),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
