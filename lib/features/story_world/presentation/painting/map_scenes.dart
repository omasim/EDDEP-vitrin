import 'dart:ui';

import 'living_scene.dart';

/// What moves inside each world. All numbers are pixels of the picture they
/// belong to.
abstract final class MapScenes {
  /// The film's last picture with its four worlds. Lila stands still.
  static const LivingScene lilaWorld = LivingScene(
    size: Size(720, 1280),
    still: <Rect>[Rect.fromLTRB(262, 905, 462, 1170)],
    motions: <Motion>[
      // The four islands float.
      Drift(Region(165, 278, 150, 228), Offset(0, 6), cycles: 2),
      Drift(Region(553, 375, 160, 162), Offset(0, 6), cycles: 2, phase: 0.5),
      Drift(Region(163, 742, 157, 245), Offset(0, 5), cycles: 2, phase: 0.25),
      Drift(Region(540, 740, 172, 200), Offset(0, 5), cycles: 2, phase: 0.75),
      // Picnic: the tree sways, the basket's fruit stirs.
      Rock(Region(140, 150, 85, 78), Offset(150, 262), 0.055, cycles: 4),
      // Playground: the ball rolls to and fro.
      Rock(Region(505, 292, 48, 48), Offset(505, 295), 0.45, cycles: 3),
      // Mosque: crescent, little tree, the water of the fountain.
      Rock(Region(103, 603, 55, 62), Offset(103, 603), 0.09, cycles: 2),
      Rock(Region(38, 740, 24, 30), Offset(38, 786), 0.12, cycles: 5),
      Ripple(Region(195, 797, 44, 20), height: 2.4, length: 20, cycles: 12),
      // Flower garden: each flower sways on its stem.
      Rock(
        Region(548, 622, 60, 58, stalk: Offset(552, 722)),
        Offset(552, 728),
        0.11,
        cycles: 4,
      ),
      Rock(
        Region(472, 668, 32, 32, stalk: Offset(484, 730)),
        Offset(484, 735),
        0.14,
        cycles: 5,
        phase: 0.3,
      ),
      Rock(
        Region(635, 660, 38, 36, stalk: Offset(622, 730)),
        Offset(622, 735),
        0.13,
        cycles: 5,
        phase: 0.6,
      ),
      // Butterflies beat their wings.
      Breathe(Region(120, 168, 22, 18), across: 0.3, cycles: 24),
      Breathe(Region(35, 212, 22, 18), across: 0.3, cycles: 22),
      Breathe(Region(62, 468, 22, 18), across: 0.3, cycles: 26),
      Breathe(Region(271, 62, 18, 16), across: 0.3, cycles: 24),
      Breathe(Region(331, 86, 24, 18), across: 0.3, cycles: 20),
      Breathe(Region(645, 557, 20, 22), across: 0.3, cycles: 24),
      Breathe(Region(684, 612, 22, 18), across: 0.3, cycles: 22),
      Breathe(Region(430, 642, 24, 24), across: 0.28, cycles: 18),
      Breathe(Region(468, 592, 24, 22), across: 0.28, cycles: 20),
      Breathe(Region(613, 580, 18, 22), across: 0.28, cycles: 24),
      Breathe(Region(672, 708, 18, 18), across: 0.3, cycles: 22),
      Breathe(Region(578, 712, 20, 18), across: 0.3, cycles: 18),
      // Lanterns swing on their strings.
      Rock(Region(41, 915, 18, 28), Offset(41, 865), 0.2, cycles: 4),
      Rock(
        Region(402, 862, 16, 24),
        Offset(402, 815),
        0.2,
        cycles: 4,
        phase: .2,
      ),
      Rock(
        Region(448, 892, 18, 26),
        Offset(448, 845),
        0.2,
        cycles: 4,
        phase: .4,
      ),
      Rock(
        Region(587, 950, 19, 30),
        Offset(587, 900),
        0.2,
        cycles: 4,
        phase: .6,
      ),
      Rock(
        Region(661, 892, 18, 28),
        Offset(661, 842),
        0.2,
        cycles: 4,
        phase: .8,
      ),
      // The clouds drift.
      Drift(Region(110, 1010, 90, 55), Offset(9, 0)),
      Drift(Region(610, 990, 85, 65), Offset(-9, 0)),
    ],
    effects: <Effect>[
      RunningLight(<Offset>[
        Offset(300, 706),
        Offset(287, 680),
        Offset(290, 655),
        Offset(345, 640),
        Offset(366, 620),
        Offset(356, 598),
        Offset(322, 575),
        Offset(292, 548),
        Offset(285, 520),
        Offset(314, 496),
        Offset(352, 481),
        Offset(383, 460),
        Offset(402, 434),
        Offset(398, 410),
        Offset(376, 388),
        Offset(340, 366),
        Offset(310, 353),
        Offset(262, 338),
      ]),
      Glow(Offset(105, 600), 95, color: Color(0xFFFFE9B8), cycles: 3),
      Glow(Offset(41, 920), 30, strength: 0.8, cycles: 7),
      Glow(Offset(402, 862), 26, strength: 0.8, cycles: 6),
      Glow(Offset(448, 892), 28, strength: 0.8, cycles: 8),
      Glow(Offset(587, 950), 32, strength: 0.8, cycles: 7),
      Glow(Offset(661, 892), 30, strength: 0.8, cycles: 5),
      Fountain(Offset(197, 750), spread: 26, height: 22),
      Twinkles(<Offset>[
        Offset(300, 272),
        Offset(60, 245),
        Offset(320, 105),
        Offset(699, 135),
        Offset(40, 560),
        Offset(380, 545),
        Offset(300, 618),
        Offset(690, 500),
        Offset(235, 40),
        Offset(565, 42),
        Offset(700, 300),
        Offset(18, 700),
        Offset(372, 255),
        Offset(703, 760),
        Offset(190, 520),
      ], radius: 11),
    ],
  );

  /// Stars: the telescope looks about the sky.
  static const LivingScene stars = LivingScene(
    size: Size(594, 825),
    motions: <Motion>[
      Rock(Region(255, 160, 232, 162), Offset(280, 285), 0.11, cycles: 2),
    ],
    effects: <Effect>[
      Glow(
        Offset(415, 62),
        55,
        color: Color(0xFFBFD4FF),
        strength: 0.6,
        cycles: 3,
      ),
      Twinkles(
        <Offset>[
          Offset(102, 493),
          Offset(262, 519),
          Offset(207, 565),
          Offset(417, 497),
          Offset(480, 469),
          Offset(365, 570),
          Offset(55, 85),
          Offset(520, 190),
          Offset(535, 340),
          Offset(70, 405),
          Offset(300, 590),
          Offset(150, 530),
        ],
        radius: 18,
        cycles: 6,
      ),
      ShootingStar(Offset(580, 150), Offset(390, 370), cycles: 3),
    ],
  );

  /// Sea: the lamp turns, the water ripples, the foam rolls.
  static const LivingScene sea = LivingScene(
    size: Size(968, 1105),
    // The tower and its rocks do not wobble with the water.
    still: <Rect>[Rect.fromLTRB(415, 20, 710, 612)],
    motions: <Motion>[
      Ripple(Region(555, 625, 420, 110), height: 2.6, length: 130, cycles: 8),
      Drift(Region(760, 718, 140, 34), Offset(22, 4), cycles: 3),
      Drift(Region(190, 570, 110, 40), Offset(16, 3), cycles: 3, phase: 0.5),
    ],
    effects: <Effect>[
      Lighthouse(Offset(580, 130), reach: 480),
      Twinkles(
        <Offset>[
          Offset(230, 590),
          Offset(860, 640),
          Offset(300, 700),
          Offset(700, 690),
          Offset(160, 640),
          Offset(420, 735),
        ],
        radius: 20,
        cycles: 8,
      ),
    ],
  );

  /// Snow: it snows, the little trees shake it off, the window glows.
  static const LivingScene snow = LivingScene(
    size: Size(774, 785),
    motions: <Motion>[
      Rock(Region(677, 262, 36, 48), Offset(676, 332), 0.12, cycles: 4),
      Rock(Region(150, 362, 32, 32), Offset(150, 396), 0.16, cycles: 5),
      Rock(
        Region(252, 398, 30, 28),
        Offset(252, 424),
        0.16,
        cycles: 5,
        phase: 0.4,
      ),
    ],
    effects: <Effect>[
      Glow(Offset(477, 345), 90, strength: 0.7, cycles: 5),
      Snowfall(Rect.fromLTRB(0, 0, 774, 520), count: 70, radius: 7),
    ],
  );

  /// Music: the drums beat, the cymbals ring, the notes rise.
  static const LivingScene music = LivingScene(
    size: Size(536, 841),
    motions: <Motion>[
      Drift(Region(236, 66, 66, 90), Offset(7, -14), cycles: 4),
      Drift(Region(431, 152, 66, 66), Offset(-6, -16), cycles: 4, phase: 0.33),
      Drift(Region(288, 252, 48, 68), Offset(8, -15), cycles: 4, phase: 0.66),
      Breathe(Region(155, 498, 86, 72), across: -0.035, down: 0.07, cycles: 18),
      Breathe(
        Region(362, 550, 88, 64),
        across: -0.035,
        down: 0.07,
        cycles: 18,
        phase: 0.5,
      ),
      Rock(Region(117, 374, 66, 26), Offset(117, 376), 0.17, cycles: 18),
      Rock(
        Region(438, 450, 66, 26),
        Offset(438, 452),
        0.17,
        cycles: 18,
        phase: 0.5,
      ),
    ],
    effects: <Effect>[
      Twinkles(
        <Offset>[
          Offset(62, 187),
          Offset(500, 285),
          Offset(338, 377),
          Offset(376, 316),
          Offset(145, 274),
          Offset(355, 40),
        ],
        radius: 24,
        cycles: 6,
      ),
    ],
  );

  /// Candy: every lollipop sways on its stick.
  static const LivingScene candy = LivingScene(
    size: Size(687, 834),
    motions: <Motion>[
      // One breeze moves all the heads together; the big swirls turn.
      Rock(Region(344, 185, 390, 195), Offset(345, 470), 0.045, cycles: 3),
      Rock(Region(183, 142, 80, 80), Offset(183, 142), 0.7, cycles: 3),
      Rock(
        Region(379, 114, 76, 76),
        Offset(379, 114),
        0.7,
        cycles: 3,
        phase: 0.5,
      ),
      Rock(Region(340, 318, 46, 46), Offset(340, 318), 0.8, cycles: 4),
    ],
    effects: <Effect>[
      Twinkles(
        <Offset>[
          Offset(150, 105),
          Offset(345, 80),
          Offset(480, 190),
          Offset(60, 250),
          Offset(590, 255),
          Offset(322, 298),
          Offset(280, 500),
          Offset(515, 475),
        ],
        radius: 22,
        cycles: 6,
      ),
    ],
  );

  /// Sky: the planets go round, the sun beams.
  static const LivingScene planets = LivingScene(
    size: Size(711, 603),
    motions: <Motion>[
      // Each planet lies wholly inside its region, so it stays round.
      Circle(Region(188, 108, 60, 60), 8, cycles: 3),
      Circle(Region(371, 65, 68, 68), 7, cycles: 2, phase: 0.2),
      Circle(Region(513, 111, 58, 58), 8, cycles: 3, phase: 0.4),
      Circle(Region(608, 224, 64, 64), 8, cycles: 2, phase: 0.6),
      Circle(Region(100, 204, 72, 52), 8, cycles: 3, phase: 0.7),
      Circle(Region(87, 326, 52, 52), 8, cycles: 2, phase: 0.9),
      Circle(Region(259, 66, 22, 22), 10, cycles: 6),
      Rock(Region(343, 345, 180, 172), Offset(343, 343), 0.12, cycles: 2),
      Breathe(
        Region(343, 345, 172, 166),
        across: 0.025,
        down: 0.025,
        cycles: 4,
      ),
    ],
    effects: <Effect>[
      Glow(Offset(343, 345), 230, strength: 0.28, cycles: 4),
      RingLights(Offset(355, 478), 300, 80, count: 14),
    ],
  );
}
