import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/theme.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/time/ist.dart';
import 'asset_thumbnail.dart';

/// "10:14" in IST, or null without a date.
String? photoClock(MediaItem m) => m.takenAt == null
    ? null
    : formatMinutes(minutesOfDay(tz.TZDateTime.from(m.takenAt!, ist)));

/// Where a photo came from, in plain words.
String photoSourceLabel(MediaSource s) => switch (s) {
  MediaSource.camera || MediaSource.inApp => 'Photo',
  MediaSource.screenshot => 'Screenshot',
  MediaSource.whatsapp => 'From WhatsApp',
  MediaSource.otherChat => 'From a chat',
  MediaSource.download => 'Downloaded',
  MediaSource.shared => 'Shared',
  MediaSource.other => 'Image',
};

/// Grid of [PhotoTile]s: two columns on a phone, more on wide screens.
SliverGridDelegate photoGrid(BuildContext context) =>
    SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      mainAxisExtent: 136 + 5 + MediaQuery.textScalerOf(context).scale(16),
    );

/// A rounded photo with a caption below. [badges] are laid over the photo.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.assetId,
    required this.caption,
    required this.onTap,
    this.onLongPress,
    this.badges = const [],
  });
  final String assetId;
  final String caption;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final List<Widget> badges;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    onLongPress: onLongPress,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AssetThumbnail(assetId, size: 512),
              ),
              ...badges,
            ],
          ),
        ),
        const SizedBox(height: 5),
        Text(
          caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall!.copyWith(
            fontWeight: FontWeight.w400,
            color: AppColors.of(context).mute,
          ),
        ),
      ],
    ),
  );
}

/// Dark pill on a photo: "+2", "blurry", "3".
class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xB3000000),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      maxLines: 1,
      style: Theme.of(context).textTheme.labelSmall!
          .copyWith(fontSize: 11, color: Colors.white),
    ),
  );
}

/// Tick circle in the corner of a photo while selecting; the chosen photo
/// also gets a yellow edge.
class SelectMark extends StatelessWidget {
  const SelectMark({super.key, required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Container(
      alignment: Alignment.topRight,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: selected ? Border.all(color: Accents.yellow, width: 4) : null,
      ),
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Accents.yellow : const Color(0x66000000),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: selected
            ? const AppIcon(AppIcons.check, size: 14, color: Accents.ink)
            : null,
      ),
    ),
  );
}
