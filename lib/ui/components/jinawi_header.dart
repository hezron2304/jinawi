import 'package:flutter/material.dart' hide Text;
import '../theme/jinawi_theme.dart';
import 'image_mappers.dart';
import '../components/localized_text.dart';
import '../localization.dart';

class JinawiBrandMark extends StatelessWidget {
  final double size;
  const JinawiBrandMark({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      JinawiAssets.logo,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class JinawiTopBar extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onNotificationClick;
  final String? title;
  final String? subtitle;
  final bool showProfile;
  final String? profileName;
  final String? profileSubtitle;

  const JinawiTopBar({
    super.key,
    required this.unreadCount,
    required this.onNotificationClick,
    this.title,
    this.subtitle,
    this.showProfile = false,
    this.profileName,
    this.profileSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    Widget leftContent;
    if (showProfile) {
      final name = (profileName ?? '').trim().isNotEmpty
          ? profileName!.trim()
          : 'Pengguna';
      leftContent = Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE5F4EA),
              shape: BoxShape.circle,
              border: Border.all(
                color: JinawiColors.emeraldPrimary.withValues(alpha: 0.28),
                width: 1.4,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: JinawiColors.emeraldPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 17.5,
                    color: cs.onSurface,
                    letterSpacing: -0.2,
                  ),
                ),
                if (profileSubtitle != null && profileSubtitle!.isNotEmpty)
                  Text(
                    profileSubtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.labelSmall?.copyWith(
                      fontSize: 11.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    } else if (title != null && title!.isNotEmpty) {
      leftContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 23,
              letterSpacing: -0.4,
              color: JinawiColors.emeraldDark,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontSize: 12.5,
              ),
            ),
          ],
        ],
      );
    } else {
      leftContent = const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: leftContent),
          const SizedBox(width: 10),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: cs.surface,
                shape: CircleBorder(
                  side: BorderSide(color: cs.outline.withValues(alpha: 0.35)),
                ),
                child: IconButton(
                  key: const Key('notifications_button'),
                  onPressed: onNotificationClick,
                  icon: const Icon(
                    Icons.notifications_rounded,
                    color: JinawiColors.emeraldPrimary,
                    size: 22,
                  ),
                  tooltip: tr('Notifikasi'),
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
              tooltip: tr('Kembali'),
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
