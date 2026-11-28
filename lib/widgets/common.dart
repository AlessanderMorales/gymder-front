import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Botón principal lima con texto navy (nunca texto blanco sobre lima).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed, this.loading = false, this.icon, this.dark = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final bg = dark ? AppColors.navy : AppColors.lima;
    final fg = dark ? AppColors.blanco : AppColors.navy;
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.45),
          disabledForegroundColor: fg.withValues(alpha: 0.7),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
        ),
        child: loading
            ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ]),
      ),
    );
  }
}

/// Botón secundario: fondo blanco, borde gris, texto navy.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, this.onPressed, this.icon, this.expand = true, this.color});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final btn = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 52),
        foregroundColor: color ?? AppColors.navy,
        side: const BorderSide(color: AppColors.gris),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ]),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

/// Chip seleccionable (pill).
class SelectChip extends StatelessWidget {
  const SelectChip({super.key, required this.label, required this.selected, this.onTap, this.enabled = true});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Material(
          color: selected ? AppColors.navy : AppColors.blanco,
          shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.navy : AppColors.gris)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(label,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: selected ? AppColors.blanco : AppColors.navy)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequeña tipo pill.
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.color = AppColors.gris, this.textColor = AppColors.navy, this.icon});
  final String label;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: textColor), const SizedBox(width: 4)],
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
      ]),
    );
  }
}

/// Selector segmentado (Todas / Presencial / Online…).
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.value, required this.onChanged});
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.gris, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (final (v, l) in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(v),
                child: Semantics(
                  button: true,
                  selected: v == value,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == value ? AppColors.blanco : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: v == value ? const [BoxShadow(color: Color(0x1F0B1F3A), blurRadius: 3, offset: Offset(0, 1))] : null,
                    ),
                    child: Text(l,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: v == value ? AppColors.navy : AppColors.grisAzul)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Marcador de foto: fondo azul con rayas e iniciales (hasta conectar imágenes reales).
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key, this.initials = '', this.label, this.radius = 0, this.fontSize = 120, this.color = AppColors.foto});
  final String initials;
  final String? label;
  final double radius;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: _StripesPainter(color),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (initials.isNotEmpty)
              Text(initials, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.08))),
            if (label != null)
              Text(label!, style: TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.white.withValues(alpha: 0.7))),
          ]),
        ),
      ),
    );
  }
}

class _StripesPainter extends CustomPainter {
  _StripesPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 14;
    for (double x = -size.height; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) => old.color != color;
}

class Avatar extends StatelessWidget {
  const Avatar(this.initials, {super.key, this.size = 48, this.border});
  final String initials;
  final double size;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.foto,
        border: border != null ? Border.all(color: border!, width: 4) : null,
      ),
      alignment: Alignment.center,
      child: Text(initials, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w600, fontSize: size * 0.34)),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.borderColor});
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.blanco,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? AppColors.gris),
      ),
      child: child,
    );
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 19});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: size * 1.5,
        height: size * 1.5,
        decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(size * 0.42)),
        alignment: Alignment.center,
        child: Container(
          width: size * 0.65,
          height: size * 0.65,
          decoration: BoxDecoration(color: AppColors.lima, borderRadius: BorderRadius.circular(3)),
        ),
      ),
      const SizedBox(width: 8),
      Text('Its Gymtastic', style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
    ]);
  }
}

class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: step / total,
        minHeight: 4,
        backgroundColor: AppColors.gris,
        color: AppColors.lima,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.gris, shape: BoxShape.circle),
            child: Icon(icon, size: 28, color: AppColors.navy),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grisAzul, fontSize: 15)),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ]),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
      if (trailing != null) trailing!,
    ]);
  }
}

class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1800)));
}

String hora(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
