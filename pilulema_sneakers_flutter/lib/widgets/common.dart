import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Imagem dos assets com placeholder se o arquivo não existir.
class AppImage extends StatelessWidget {
  const AppImage(
    this.path, {
    super.key,
    this.radius = 0,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallback,
  });

  final String path;
  final double radius;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) =>
            fallback ??
            Container(
              width: width,
              height: height,
              color: AppColors.imagePlaceholder,
            ),
      ),
    );
  }
}

/// Efeito de "apertar" (escala) ao tocar.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.97});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        child: widget.child,
      ),
    );
  }
}

/// Caixa padrão: superfície escura com borda.
class SurfaceBox extends StatelessWidget {
  const SurfaceBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.md),
    this.radius = AppRadius.lg,
    this.color = AppColors.surface,
    this.borderColor = AppColors.border,
    this.width,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final Color borderColor;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

/// Botão roxo principal ("ENTRAR NA LOJA", "FINALIZAR PEDIDO"…).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.leadingIcon,
    this.height = 53.2,
    this.radius = AppRadius.md,
    this.fontSize = 15.3,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? leadingIcon;
  final double height;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Pressable(
      onTap: onPressed,
      scale: 0.98,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 150),
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 18.4, color: AppColors.onPrimary),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(size: fontSize, weight: FontWeight.w800, color: AppColors.onPrimary),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 18.4, color: AppColors.onPrimary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip arredondado (filtros, marcas).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
    this.large = false,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: large
            ? const EdgeInsets.symmetric(horizontal: 20.5, vertical: 10.2)
            : const EdgeInsets.symmetric(horizontal: 14.3, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: AppText.body(
            size: large ? 14.3 : 12.3,
            weight: FontWeight.w600,
            color: active ? AppColors.onPrimary : AppColors.text,
          ),
        ),
      ),
    );
  }
}

/// Botão de ícone com fundo (sino, voltar, coração, filtros).
class IconSurfaceButton extends StatelessWidget {
  const IconSurfaceButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 45,
    this.iconSize = 20.5,
    this.round = false,
    this.bordered = false,
    this.iconColor = AppColors.text,
    this.radius = AppRadius.md,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final bool round;
  final bool bordered;
  final Color iconColor;
  final double radius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      onTap: onTap,
      scale: 0.92,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: round ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: round ? null : BorderRadius.circular(radius),
          border: bordered ? Border.all(color: AppColors.border) : null,
        ),
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
    return tooltip == null ? button : Semantics(label: tooltip, button: true, child: button);
  }
}

/// Mensagem rápida no rodapé.
void showToast(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, textAlign: actionLabel == null ? TextAlign.center : TextAlign.start),
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.fromLTRB(40, 0, 40, 16),
      action: actionLabel == null
          ? null
          : SnackBarAction(label: actionLabel, textColor: AppColors.primary, onPressed: onAction ?? () {}),
    ),
  );
}

/// Linha divisória.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) => Container(height: 1, color: AppColors.border);
}

/// Estado vazio (sacola vazia, sem favoritos…).
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: AppText.body(size: 14, color: AppColors.muted)),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}
