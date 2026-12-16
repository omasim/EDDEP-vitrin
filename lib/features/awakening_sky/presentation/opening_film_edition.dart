import 'dart:ui';

import '../../story_world/presentation/painting/map_art.dart';
import '../domain/opening_film_moments.dart';

/// One delivered opening film with everything the app must know about it: the
/// moment it rests at the invitation, where the flower is on that frame, and
/// the map picture it ends on.
class OpeningFilmEdition {
  const OpeningFilmEdition({
    required this.inviteAt,
    required this.flowerCentre,
    required this.flowerTapArea,
    required this.mapArt,
    this.introducesMap = false,
  });

  /// The film rests here, after "Çiçeğe dokunur musun?", until the child
  /// touches the flower.
  final Duration inviteAt;

  /// Where the flower is on the resting frame (fractions of the frame).
  final Offset flowerCentre;
  final Rect flowerTapArea;

  /// The picture the film ends on; the map page is exactly this picture.
  final MapArt mapArt;

  /// Whether the film itself ends with Lila introducing the worlds, so the map
  /// page must not speak the introduction again.
  final bool introducesMap;

  /// The earlier film (`assets/videos/opening/opening_film.mp4`).
  static const OpeningFilmEdition classic = OpeningFilmEdition(
    inviteAt: OpeningFilmMoments.inviteAt,
    flowerCentre: OpeningFilmMoments.flowerCentre,
    flowerTapArea: OpeningFilmMoments.flowerTapArea,
    mapArt: MapArt.classic,
  );

  /// "Lilanın Renkli Dünyası", ending with Lila's balloon trip past all the
  /// worlds and her map introduction ("Bak, her biri ayrı bir dünya..."; 91.8 s)
  /// (`assets/videos/opening_v2/opening_film_v2.mp4`).
  ///
  /// The question "Çiçeğe dokunur musun?" ends at 17.97 s and the child's
  /// hand enters the picture on frame 432 (18.0 s): the film rests on frame
  /// 431. The flower the hand reaches for is the one at the left edge.
  static const OpeningFilmEdition lilaWorld = OpeningFilmEdition(
    inviteAt: Duration(milliseconds: 17958),
    flowerCentre: Offset(0.15, 0.67),
    flowerTapArea: Rect.fromLTRB(0.0, 0.5, 0.42, 0.85),
    mapArt: MapArt.lilaWorld,
    introducesMap: true,
  );
}
