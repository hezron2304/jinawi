import 'package:flutter/material.dart';
import '../theme/jinawi_theme.dart';
import 'image_mappers.dart';

class JinawiBrandMark extends StatelessWidget {
  final double size;
  const JinawiBrandMark({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        JinawiAssets.logo,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

class JinawiTopBar extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onNotificationClick;

  const JinawiTopBar({
    super.key,
    required this.unreadCount,
    required this.onNotificationClick,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const JinawiBrandMark(),
              const SizedBox(width: 10),
              Text(
                'Jinawi',
                style: tt.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 23,
                  letterSpacing: -0.5,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: cs.surface.withValues(alpha: 0.88),
                shape: CircleBorder(
                  side: BorderSide(color: cs.outline.withValues(alpha: 0.7)),
                ),
                child: IconButton(
                  key: const Key('notifications_button'),
                  onPressed: onNotificationClick,
                  icon: Icon(
                    Icons.notifications_rounded,
                    color: cs.primary,
                    size: 23,
                  ),
                  tooltip: 'Notifikasi',
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 7,
                  top: 7,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: JinawiColors.coralError,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SubScreenTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  const SubScreenTopBar({
    super.key,
    required this.title,
    this.subtitle,
    required this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Material(
            color: cs.surface.withValues(alpha: 0.9),
            shape: CircleBorder(
              side: BorderSide(color: cs.outline.withValues(alpha: 0.6)),
            ),
            child: IconButton(
              key: const Key('back_button'),
              onPressed: onBack,
              icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
              tooltip: 'Kembali',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tt.titleLarge?.copyWith(color: cs.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
