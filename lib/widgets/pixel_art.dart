import 'package:flutter/material.dart';
import '../services/cozy_feedback_service.dart';

// ---------------------------------------------------------------------------
// Time-of-Day Cozy Mood Helper
// ---------------------------------------------------------------------------

enum StudyTimeMood { morning, afternoon, dusk, night }

StudyTimeMood currentStudyMood([DateTime? now]) {
  final int hour = (now ?? DateTime.now()).hour;
  if (hour >= 5 && hour < 12) return StudyTimeMood.morning;
  if (hour >= 12 && hour < 17) return StudyTimeMood.afternoon;
  if (hour >= 17 && hour < 21) return StudyTimeMood.dusk;
  return StudyTimeMood.night;
}

String studyMoodGreeting(String name, [DateTime? now]) {
  switch (currentStudyMood(now)) {
    case StudyTimeMood.morning:
      return "Quiet morning, $name";
    case StudyTimeMood.afternoon:
      return "Cozy afternoon, $name";
    case StudyTimeMood.dusk:
      return "Golden dusk, $name";
    case StudyTimeMood.night:
      return "Late-night study, $name";
  }
}

List<Color> _windowSkyColors(StudyTimeMood mood) {
  switch (mood) {
    case StudyTimeMood.morning:
      return const [
        Color(0xFF1F2A3E),
        Color(0xFF2D3F54),
        Color(0xFF474E5E),
      ];
    case StudyTimeMood.afternoon:
      return const [
        Color(0xFF1E293B),
        Color(0xFF2A3A4E),
        Color(0xFF394B5C),
      ];
    case StudyTimeMood.dusk:
      return const [
        Color(0xFF1E1A30),
        Color(0xFF33263B),
        Color(0xFF52353E),
      ];
    case StudyTimeMood.night:
      return const [
        Color(0xFF111626),
        Color(0xFF192038),
        Color(0xFF252642),
      ];
  }
}

const List<String> _pixelHeartRows = [
  '.kk.kk.',
  'kppkppk',
  'kpppppk',
  '.kpppk.',
  '..kpk..',
  '...k...',
];

const Map<String, Color> _pixelHeartPalette = {
  'k': Color(0xFF1A1412),
  'p': Color(0xFFE07D82),
};

// ---------------------------------------------------------------------------
// Core Pixel Grid Engine (crisp non-antialiased squares)
// ---------------------------------------------------------------------------

class PixelSprite extends StatelessWidget {
  final List<String> rows;
  final Map<String, Color> palette;
  final double size;

  const PixelSprite({
    super.key,
    required this.rows,
    required this.palette,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PixelGridPainter(rows: rows, palette: palette),
      ),
    );
  }
}

class _PixelGridPainter extends CustomPainter {
  final List<String> rows;
  final Map<String, Color> palette;

  const _PixelGridPainter({required this.rows, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    if (rows.isEmpty) return;
    final int rowCount = rows.length;
    final int colCount = rows[0].length;
    final double px = size.width / colCount;
    final double py = size.height / rowCount;
    final Paint paint = Paint()..isAntiAlias = false;

    for (int y = 0; y < rowCount; y++) {
      final String row = rows[y];
      for (int x = 0; x < row.length; x++) {
        final Color? color = palette[row[x]];
        if (color != null) {
          paint.color = color;
          canvas.drawRect(
            Rect.fromLTWH(x * px, y * py, px + 0.35, py + 0.35),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelGridPainter oldDelegate) =>
      oldDelegate.rows != rows || oldDelegate.palette != palette;
}

class _PixelCanvas {
  final Canvas canvas;
  final double p;
  final Paint _paint = Paint()..isAntiAlias = false;

  _PixelCanvas(this.canvas, this.p);

  void rect(num x, num y, num w, num h, Color color) {
    _paint.color = color;
    canvas.drawRect(
      Rect.fromLTWH(x * p, y * p, w * p + 0.35, h * p + 0.35),
      _paint,
    );
  }

  void px(num x, num y, Color color) => rect(x, y, 1, 1, color);

  void sprite(num ox, num oy, List<String> rows, Map<String, Color> palette) {
    for (int y = 0; y < rows.length; y++) {
      final String row = rows[y];
      for (int x = 0; x < row.length; x++) {
        final Color? color = palette[row[x]];
        if (color != null) {
          px(ox + x, oy + y, color);
        }
      }
    }
  }
}

// ---------------------------------------------------------------------------
// 1. Custom 12x12 Pixel Icons (Filters, Categories, Top Picks)
// ---------------------------------------------------------------------------

enum PixelIconType {
  wifi,
  outlets,
  quiet,
  cafe,
  library,
  cowork,
  rooftop,
  star,
}

class PixelIcon extends StatelessWidget {
  final PixelIconType type;
  final Color color;
  final double size;

  const PixelIcon({
    super.key,
    required this.type,
    required this.color,
    this.size = 24,
  });

  static const Map<PixelIconType, List<String>> _grids = {
    PixelIconType.wifi: [
      '............',
      '..cccccccc..',
      '.cc......cc.',
      'c..........c',
      '...cccccc...',
      '..cc....cc..',
      '............',
      '....cccc....',
      '............',
      '.....hh.....',
      '.....hh.....',
      '............',
    ],
    PixelIconType.outlets: [
      '............',
      '...hh..hh...',
      '...hh..hh...',
      '..cccccccc..',
      '..cchhhhcc..',
      '..cccccccc..',
      '...cccccc...',
      '....cccc....',
      '.....cc.....',
      '.....cc.....',
      '.....cc.....',
      '............',
    ],
    PixelIconType.quiet: [
      '............',
      '............',
      '....cc......',
      '...ccc..h.h.',
      '.ccccc...h..',
      '.ccccc..h.h.',
      '.ccccc......',
      '.ccccc......',
      '...ccc......',
      '....cc......',
      '............',
      '............',
    ],
    PixelIconType.cafe: [
      '...h...h....',
      '....h...h...',
      '...h...h....',
      '............',
      '.cccccccc...',
      '.cchhhhcc...',
      '.cccccccccc.',
      '.cccccccc.c.',
      '.cccccccccc.',
      '..cccccc....',
      '.hhhhhhhh...',
      '............',
    ],
    PixelIconType.library: [
      '............',
      '............',
      '.cccc..cccc.',
      '.chhcccchhc.',
      '.chhccbbhhc.',
      '.chhccbbhhc.',
      '.chhcccchhc.',
      '.chhcccchhc.',
      '.cccccccccc.',
      '..ccccbcccc.',
      '......b.....',
      '............',
    ],
    PixelIconType.cowork: [
      '............',
      '.cccccccccc.',
      '.c........c.',
      '.c.h..hh..c.',
      '.c..h.....c.',
      '.c.h......c.',
      '.c........c.',
      '.cccccccccc.',
      '....cccc....',
      '..hhhhhhhh..',
      '.hhhhhhhhhh.',
      '............',
    ],
    PixelIconType.rooftop: [
      '............',
      '....ccc...h.',
      '..cccc......',
      '.cccc.......',
      '.ccc.....h..',
      '.ccc....hhh.',
      '.ccc.....h..',
      '.cccc.......',
      '..cccc...c..',
      '....ccccc...',
      '............',
      '............',
    ],
    PixelIconType.star: [
      '............',
      '.....cc.....',
      '.....hc.....',
      '....chcc....',
      '.ccchhccccc.',
      '..cchhcccc..',
      '...chcccc...',
      '...cccccc...',
      '..ccc..ccc..',
      '..cc....cc..',
      '............',
      '............',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return PixelSprite(
      rows: _grids[type]!,
      size: size,
      palette: {
        'c': color,
        'h': const Color(0xFFFFF1C9),
        'b': const Color(0xFFD96B43),
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Animated Pixel Cat Mascot (Login Logo)
// ---------------------------------------------------------------------------

class PixelCatLogo extends StatefulWidget {
  final double size;

  const PixelCatLogo({super.key, this.size = 68});

  @override
  State<PixelCatLogo> createState() => _PixelCatLogoState();
}

class _PixelCatLogoState extends State<PixelCatLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  DateTime? _petTime;

  static const Map<String, Color> _palette = {
    'k': Color(0xFF1A1412), // Deep ink outline
    'o': Color(0xFFE59846), // Ginger fur
    'd': Color(0xFFB5692D), // Tabby stripes
    'y': Color(0xFFF7C96B), // Lamplight fur highlight
    'c': Color(0xFFF2E4C9), // Cream muzzle & paws
    'p': Color(0xFFE08B8B), // Inner ears, nose & blush
    'w': Color(0xFFFFF7E6), // Eye shine
    'g': Color(0xFF6B8F6B), // Sage collar
  };

  static const List<String> _frameOpen = [
    '................',
    '..kk........kk..',
    '.kopk......kpok.',
    '.koookkkkkkoook.',
    '.kooodooooodook.',
    '.koyoooooooooyk.',
    '.koowkoooowkook.',
    '.kookkoooookkok.',
    '.kopcccppcccpok.',
    '..kocckcckccok..',
    '...kgggyygggk...',
    '..kooccccccook..',
    '..kooccccccookk.',
    '..kcckcccckcckok',
    '...kkkkkkkkkkkk.',
    '................',
  ];

  static const List<String> _frameBlinkWag = [
    '................',
    '..kk........kk..',
    '.kopk......kpok.',
    '.koookkkkkkoook.',
    '.kooodooooodook.',
    '.koyoooooooooyk.',
    '.kooooooooooook.',
    '.kookkoooookkok.',
    '.kopcccppcccpok.',
    '..kocckcckccok..',
    '...kgggyygggk.k.',
    '..kooccccccookok',
    '..kooccccccookok',
    '..kcckcccckcckk.',
    '...kkkkkkkkkk...',
    '................',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPet() {
    CozyFeedbackService.instance.playCatChirp();
    setState(() => _petTime = DateTime.now());
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onPet,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final double petElapsed = _petTime == null
              ? 99.0
              : DateTime.now().difference(_petTime!).inMilliseconds / 900.0;
          final bool petActive = petElapsed >= 0 && petElapsed < 1.0;
          final bool blink = _controller.value > 0.78 || petActive;
          final double hopY =
              petActive ? -3.0 * (1.0 - (petElapsed * 2 - 1).abs()).clamp(0.0, 1.0) : 0.0;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, hopY),
                child: PixelSprite(
                  rows: blink ? _frameBlinkWag : _frameOpen,
                  palette: _palette,
                  size: widget.size,
                ),
              ),
              if (petActive)
                Positioned(
                  top: -12 - (petElapsed * 14),
                  child: Opacity(
                    opacity: (1.0 - petElapsed).clamp(0.0, 1.0),
                    child: const PixelSprite(
                      rows: _pixelHeartRows,
                      palette: _pixelHeartPalette,
                      size: 16,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Animated Login Scene (Starry Rainy Window + Fairy Lights)
// ---------------------------------------------------------------------------

class PixelLoginBackdrop extends StatefulWidget {
  const PixelLoginBackdrop({super.key});

  @override
  State<PixelLoginBackdrop> createState() => _PixelLoginBackdropState();
}

class _PixelLoginBackdropState extends State<PixelLoginBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final int tick = (_controller.value * 4).floor() % 4;
        return CustomPaint(
          painter: _LoginScenePainter(tick: tick),
          size: Size.infinite,
        );
      },
    );
  }
}

class _LoginScenePainter extends CustomPainter {
  final int tick;

  const _LoginScenePainter({required this.tick});

  @override
  void paint(Canvas canvas, Size size) {
    final double p = (size.width / 64).clamp(5.0, 9.0);
    final int cols = (size.width / p).ceil();
    final int rows = (size.height / p).ceil();
    final _PixelCanvas g = _PixelCanvas(canvas, p);

    // Warm dark wood wall with subtle vertical planks
    g.rect(0, 0, cols, rows, const Color(0xFF1A151C));
    for (int x = 0; x < cols; x += 7) {
      g.rect(x, 0, 1, rows, const Color(0xFF211A23));
    }

    // Centered rainy night window
    final int winW = (cols * 0.62).round().clamp(30, 56);
    final int winH = (rows * 0.44).round().clamp(26, 46);
    final int winX = (cols - winW) ~/ 2;
    final int winY = 9;

    // Stepped sky inside window synced to time of day
    final List<Color> sky = _windowSkyColors(currentStudyMood());
    g.rect(winX, winY, winW, winH, sky[0]);
    g.rect(winX, winY + (winH * 0.45).round(), winW, winH - (winH * 0.45).round(),
        sky[1]);
    g.rect(winX, winY + (winH * 0.72).round(), winW, winH - (winH * 0.72).round(),
        sky[2]);

    // Twinkling pixel stars
    final List<List<int>> stars = [
      [4, 3],
      [11, 6],
      [19, 3],
      [winW - 7, 5],
      [winW - 13, 9],
      [7, 11],
    ];
    for (int i = 0; i < stars.length; i++) {
      final bool bright = (i + tick) % 2 == 0;
      g.px(
        winX + stars[i][0],
        winY + stars[i][1],
        bright ? const Color(0xFFFFE5A0) : const Color(0xFF7B88A8),
      );
    }

    // Distant skyline silhouettes & warm apartment windows
    final List<int> heights = [10, 15, 8, 17, 12, 14, 9, 13];
    int bx = winX + 1;
    int bIdx = 0;
    while (bx < winX + winW - 2) {
      final int bw = 5 + (bIdx % 3);
      final int bh = heights[bIdx % heights.length];
      final int clampedW = (bx + bw > winX + winW - 1) ? (winX + winW - 1 - bx) : bw;
      final int by = winY + winH - bh;
      g.rect(bx, by, clampedW, bh, const Color(0xFF0E111D));

      for (int wy = by + 2; wy < winY + winH - 2; wy += 3) {
        for (int wx = bx + 1; wx < bx + clampedW - 1; wx += 2) {
          if ((wx * 7 + wy * 3 + bIdx) % 5 == 0) {
            g.px(wx, wy, const Color(0xFFE6A54B));
          }
        }
      }
      bx += clampedW + 1;
      bIdx++;
    }

    // Animated falling rain streaks
    for (int r = 0; r < 16; r++) {
      final int rx = winX + 2 + ((r * 7) % (winW - 4));
      final int ry = winY + 2 + ((r * 5 + tick * 4) % (winH - 5));
      g.rect(rx, ry, 1, 2, const Color(0x66A9C4E4));
    }

    // Mahogany window frame & panes
    const Color frameDark = Color(0xFF140E12);
    const Color frameWood = Color(0xFF3A2723);
    const Color frameLight = Color(0xFF573B33);
    g.rect(winX - 2, winY - 2, winW + 4, 2, frameWood);
    g.rect(winX - 2, winY + winH, winW + 4, 3, frameWood);
    g.rect(winX - 3, winY + winH, winW + 6, 1, frameLight);
    g.rect(winX - 2, winY, 2, winH, frameWood);
    g.rect(winX + winW, winY, 2, winH, frameWood);
    // Crossbars
    g.rect(winX + winW ~/ 2, winY, 2, winH, frameWood);
    g.rect(winX, winY + winH ~/ 2, winW, 2, frameWood);
    g.rect(winX - 2, winY - 2, winW + 4, 1, frameDark);

    // Draped fairy lights across the top
    for (int x = 0; x < cols; x++) {
      final double t = (x % 16) / 16.0;
      final int sag = (2.5 * (1 - (2 * t - 1) * (2 * t - 1))).round();
      final int cordY = 3 + sag;
      g.px(x, cordY, const Color(0xFF0E0B10));

      if (x % 8 == 4) {
        final bool pulse = ((x ~/ 8) + tick) % 3 == 0;
        final Color halo =
            pulse ? const Color(0x44F2B552) : const Color(0x28F2B552);
        g.rect(x - 1, cordY, 3, 3, halo);
        g.px(x, cordY + 1, pulse ? const Color(0xFFFFF1B8) : const Color(0xFFF2B552));
      }
    }

    // Warm fireplace hearth glow near bottom
    g.rect(0, rows - 10, cols, 10, const Color(0x18D96B43));
    g.rect(0, rows - 5, cols, 5, const Color(0x26F2B552));

    // Soft scrim for crisp login form readability
    g.rect(0, 0, cols, rows, const Color(0x8A1A151C));
  }

  @override
  bool shouldRepaint(covariant _LoginScenePainter oldDelegate) =>
      oldDelegate.tick != tick;
}

// ---------------------------------------------------------------------------
// 4. Animated Home Banner (Rainy Study Desk + Lamp + Mug + Pixel Cat)
// ---------------------------------------------------------------------------

class PixelStudyDeskBanner extends StatefulWidget {
  const PixelStudyDeskBanner({super.key});

  @override
  State<PixelStudyDeskBanner> createState() => _PixelStudyDeskBannerState();
}

class _PixelStudyDeskBannerState extends State<PixelStudyDeskBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  DateTime? _petTime;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _petDeskCat() {
    CozyFeedbackService.instance.playCatChirp();
    setState(() => _petTime = DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: (details) {
        final RenderBox? box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        // Right side of the banner hosts the sitting pixel cat.
        if (details.localPosition.dx >= box.size.width * 0.65) {
          _petDeskCat();
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final int tick = (_controller.value * 4).floor() % 4;
          final double petProgress = _petTime == null
              ? 1.0
              : DateTime.now().difference(_petTime!).inMilliseconds / 950.0;
          return CustomPaint(
            painter: _StudyDeskPainter(
              tick: tick,
              petProgress: petProgress.clamp(0.0, 1.0),
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _StudyDeskPainter extends CustomPainter {
  final int tick;
  final double petProgress;

  const _StudyDeskPainter({required this.tick, this.petProgress = 1.0});

  static const Map<String, Color> _catPalette = {
    'k': Color(0xFF1A1412),
    'o': Color(0xFFE59846),
    'c': Color(0xFFF2E4C9),
    'd': Color(0xFF2B1A16),
  };

  static const List<String> _deskCatOpen = [
    '.k...k...',
    '.kk.kk...',
    '.koook...',
    '.kdkdk...',
    '.koook...',
    '..koook.k',
    '.koocookk',
    '.koocook.',
    '.kkkkkk..',
  ];

  static const List<String> _deskCatBlink = [
    '.k...k...',
    '.kk.kk...',
    '.koook...',
    '.koook...',
    '.koook...',
    '..koook..',
    '.koocookk',
    '.koocookk',
    '.kkkkkk..',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const int rows = 34;
    final double p = size.height / rows;
    final int cols = (size.width / p).ceil();
    final _PixelCanvas g = _PixelCanvas(canvas, p);

    // Room wall
    g.rect(0, 0, cols, rows, const Color(0xFF22191E));

    // Wide rainy night window
    final int winX = 3;
    final int winW = (cols - 6).clamp(32, 200);
    const int winY = 2;
    const int winH = 19;

    final List<Color> sky = _windowSkyColors(currentStudyMood());
    g.rect(winX, winY, winW, winH, sky[0]);
    g.rect(winX, winY + 9, winW, 10, sky[1]);
    g.rect(winX, winY + 14, winW, 5, sky[2]);

    // Skyline in window
    int bx = winX + 1;
    int idx = 0;
    const List<int> bHeights = [7, 11, 6, 12, 8, 10, 7, 9];
    while (bx < winX + winW - 2) {
      final int bw = 5 + (idx % 3);
      final int bh = bHeights[idx % bHeights.length];
      final int w = (bx + bw > winX + winW - 1) ? (winX + winW - 1 - bx) : bw;
      final int by = winY + winH - bh;
      g.rect(bx, by, w, bh, const Color(0xFF0E1220));
      for (int wy = by + 2; wy < winY + winH - 1; wy += 3) {
        if ((bx + wy + idx) % 3 == 0) {
          g.px(bx + 1, wy, const Color(0xFFF2B552));
        }
        if (w > 3 && (bx + wy) % 4 == 0) {
          g.px(bx + 3, wy, const Color(0xFFD97B48));
        }
      }
      bx += w + 1;
      idx++;
    }

    // Animated raindrops + subtle windowsill splash ripples
    for (int i = 0; i < 18; i++) {
      final int rx = winX + 2 + ((i * 9) % (winW - 4));
      final int ry = winY + 1 + ((i * 5 + tick * 3) % (winH - 4));
      g.rect(rx, ry, 1, 2, const Color(0x77A9C4E4));
    }
    for (int s = 0; s < 3; s++) {
      final int sx = winX + 5 + ((s * 17 + tick * 5) % (winW - 10));
      g.px(sx, winY + winH - 1, const Color(0x99C7DCF2));
      if ((s + tick) % 2 == 0) {
        g.px(sx - 1, winY + winH - 2, const Color(0x55A9C4E4));
        g.px(sx + 1, winY + winH - 2, const Color(0x55A9C4E4));
      }
    }

    // Window frame & mullions
    g.rect(winX - 1, winY - 1, winW + 2, 1, const Color(0xFF3E2924));
    g.rect(winX - 1, winY + winH, winW + 2, 2, const Color(0xFF4F342C));
    g.rect(winX - 1, winY, 1, winH, const Color(0xFF3E2924));
    g.rect(winX + winW, winY, 1, winH, const Color(0xFF3E2924));
    g.rect(winX + winW ~/ 3, winY, 1, winH, const Color(0xFF3E2924));
    g.rect(winX + (winW * 2) ~/ 3, winY, 1, winH, const Color(0xFF3E2924));
    g.rect(winX, winY + 10, winW, 1, const Color(0xFF3E2924));

    // Study desk surface
    g.rect(0, 22, cols, 1, const Color(0xFF6B4533));
    g.rect(0, 23, cols, 9, const Color(0xFF422921));
    g.rect(0, 32, cols, 2, const Color(0xFF261714));

    // Left windowsill potted sage plant
    g.rect(5, 19, 4, 3, const Color(0xFFB55D3D));
    g.rect(4, 18, 6, 1, const Color(0xFFD97B48));
    g.rect(5, 15, 2, 3, const Color(0xFF567D56));
    g.rect(7, 14, 2, 4, const Color(0xFF729E6E));
    g.px(4, 16, const Color(0xFF6B8F6B));
    g.px(9, 16, const Color(0xFF567D56));

    // Center-right interactive focal cluster (leaves bottom-left crisp for text)
    final int anchorX = (cols - 33).clamp(24, 150);

    // Stepped warm lamp light cone onto desk + gently drifting dust motes
    g.rect(anchorX + 1, 15, 11, 3, const Color(0x28F2B552));
    g.rect(anchorX - 1, 18, 16, 4, const Color(0x2EF2B552));
    g.rect(anchorX - 3, 22, 22, 6, const Color(0x38F2B552));
    g.rect(anchorX - 1, 24, 17, 4, const Color(0x40FFDF8E));
    g.px(anchorX + 2 + (tick % 2), 18 + ((tick + 1) % 2), const Color(0x66FFF1C9));
    g.px(anchorX + 9 - (tick % 2), 20 - (tick % 2), const Color(0x55FFDF8E));
    g.px(anchorX + 5, 22 - (tick % 3), const Color(0x4DFFF1C9));

    // Desk lamp (base, angled arm, glowing shade)
    g.rect(anchorX, 24, 5, 2, const Color(0xFF8C4830));
    g.rect(anchorX + 1, 23, 3, 1, const Color(0xFFB8613E));
    g.rect(anchorX + 1, 17, 1, 6, const Color(0xFFD97B48));
    g.rect(anchorX + 2, 13, 1, 5, const Color(0xFFD97B48));
    g.rect(anchorX + 3, 12, 3, 1, const Color(0xFFD97B48));
    // Lampshade
    g.rect(anchorX + 4, 12, 4, 1, const Color(0xFFC45C35));
    g.rect(anchorX + 3, 13, 6, 2, const Color(0xFFE07D42));
    g.rect(anchorX + 4, 15, 4, 1, const Color(0xFFFFEA9E));
    g.px(anchorX + 5, 15, const Color(0xFFFFFFFF));

    // Open SpotNote notebook under the lamp
    final int bookX = anchorX + 6;
    g.rect(bookX, 25, 11, 5, const Color(0xFF2B1C19));
    g.rect(bookX + 1, 25, 4, 4, const Color(0xFFF2E4C9));
    g.rect(bookX + 6, 25, 4, 4, const Color(0xFFE8D5B3));
    g.rect(bookX + 5, 25, 1, 4, const Color(0xFF8C705C));
    // Ink lines on notebook pages
    g.rect(bookX + 2, 26, 2, 1, const Color(0xFF57423B));
    g.rect(bookX + 2, 28, 3, 1, const Color(0xFF57423B));
    g.rect(bookX + 7, 26, 2, 1, const Color(0xFF57423B));
    g.rect(bookX + 7, 28, 2, 1, const Color(0xFF57423B));

    // Steaming coffee mug
    final int mugX = anchorX + 18;
    g.rect(mugX, 22, 4, 4, const Color(0xFFF2E4C9));
    g.rect(mugX + 1, 22, 2, 1, const Color(0xFF4A2C22));
    g.rect(mugX + 4, 23, 1, 2, const Color(0xFFD9C3A3));
    // Rising 2-frame pixel steam
    final int sOff = tick % 2;
    g.px(mugX + 1, 20 - sOff, const Color(0x88F2E4C9));
    g.px(mugX + 2, 18 - sOff, const Color(0x66F2E4C9));
    g.px(mugX + 1, 16 - sOff, const Color(0x44F2E4C9));

    // Little cozy pixel cat sitting on the right side of the desk
    final int catX = anchorX + 23;
    final bool catHappy = petProgress < 1.0;
    g.sprite(
      catX,
      catHappy && petProgress < 0.35 ? 17 : 18,
      (tick == 3 || catHappy) ? _deskCatBlink : _deskCatOpen,
      _catPalette,
    );
    if (catHappy) {
      final int heartY = 12 - (petProgress * 6).round();
      g.sprite(catX + 1, heartY, _pixelHeartRows, _pixelHeartPalette);
    }

    // Subtle bottom-left scrim so greeting text stays sharp
    final Paint scrim = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xD919161D), Color(0x9919161D), Color(0x0019161D)],
        stops: [0.0, 0.45, 0.78],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), scrim);
  }

  @override
  bool shouldRepaint(covariant _StudyDeskPainter oldDelegate) =>
      oldDelegate.tick != tick || oldDelegate.petProgress != petProgress;
}

// ---------------------------------------------------------------------------
// 5. Animated Settings Header (Cozy Bookshelf + Sleeping Cat)
// ---------------------------------------------------------------------------

class PixelBookshelfCatHeader extends StatefulWidget {
  final double height;

  const PixelBookshelfCatHeader({super.key, this.height = 108});

  @override
  State<PixelBookshelfCatHeader> createState() =>
      _PixelBookshelfCatHeaderState();
}

class _PixelBookshelfCatHeaderState extends State<PixelBookshelfCatHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  DateTime? _petTime;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        CozyFeedbackService.instance.playCatChirp();
        setState(() => _petTime = DateTime.now());
      },
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final int tick = (_controller.value * 4).floor() % 4;
            final double petProgress = _petTime == null
                ? 1.0
                : DateTime.now().difference(_petTime!).inMilliseconds / 950.0;
            return CustomPaint(
              painter: _BookshelfCatPainter(
                tick: tick,
                petProgress: petProgress.clamp(0.0, 1.0),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BookshelfCatPainter extends CustomPainter {
  final int tick;
  final double petProgress;

  const _BookshelfCatPainter({required this.tick, this.petProgress = 1.0});

  static const Map<String, Color> _sleepCatPalette = {
    'k': Color(0xFF1A1412),
    'o': Color(0xFFE59846),
    'y': Color(0xFFF7C96B),
    'c': Color(0xFFF2E4C9),
    'd': Color(0xFFB5692D),
  };

  static const List<String> _sleepingCat = [
    '..k.k......',
    '.koookkkk..',
    '.kdkkooooyk',
    '.koocoooook',
    '..kccooook.',
    '...kkkkkk..',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const int rows = 20;
    final double p = size.height / rows;
    final int cols = (size.width / p).ceil();
    final _PixelCanvas g = _PixelCanvas(canvas, p);

    // Back wall of bookshelf
    g.rect(0, 0, cols, rows, const Color(0xFF1D161C));
    g.rect(0, 0, cols, 2, const Color(0xFF2E2020));

    // Wooden shelf plank
    g.rect(0, 14, cols, 1, const Color(0xFF6B4737));
    g.rect(0, 15, cols, 2, const Color(0xFF472D24));
    g.rect(0, 17, cols, 3, const Color(0xFF141016));

    final int cx = cols ~/ 2;
    const List<Color> spineColors = [
      Color(0xFFC85D3B),
      Color(0xFF5B805B),
      Color(0xFFD49A42),
      Color(0xFF4E657A),
      Color(0xFFE0CCA8),
      Color(0xFF824F68),
    ];

    // Left books
    int lx = 2;
    int bi = 0;
    while (lx < cx - 14) {
      final int bw = (bi % 2 == 0) ? 2 : 3;
      final int bh = 6 + (bi % 4);
      g.rect(lx, 14 - bh, bw, bh, spineColors[bi % spineColors.length]);
      g.rect(lx, 14 - bh + 2, bw, 1, const Color(0x331A1412));
      lx += bw + 1;
      bi++;
    }

    // Right books
    int rx = cx + 15;
    while (rx < cols - 3) {
      final int bw = (bi % 2 == 0) ? 3 : 2;
      final int bh = 6 + ((bi + 2) % 4);
      g.rect(rx, 14 - bh, bw, bh, spineColors[bi % spineColors.length]);
      g.rect(rx, 14 - bh + 2, bw, 1, const Color(0x331A1412));
      rx += bw + 1;
      bi++;
    }

    // Center mini desk lamp + warm lamplight pool
    final int lampX = cx - 11;
    g.rect(lampX - 2, 8, 18, 6, const Color(0x22F2B552));
    g.rect(lampX - 1, 10, 15, 4, const Color(0x2EFFDF8E));
    g.rect(lampX, 13, 3, 1, const Color(0xFF8C4830));
    g.rect(lampX + 1, 9, 1, 4, const Color(0xFFD97B48));
    g.rect(lampX, 6, 3, 3, const Color(0xFFF2B552));
    g.rect(lampX + 1, 7, 1, 2, const Color(0xFFFFF2B8));

    // Sleeping pixel cat right in the warm pool
    final int catX = cx - 4;
    g.sprite(catX, 8, _sleepingCat, _sleepCatPalette);

    // Floating animated pixel "Z" (or heart when tapped!)
    if (petProgress < 1.0) {
      final int heartY = 4 - (petProgress * 4).round();
      g.sprite(catX + 2, heartY, _pixelHeartRows, _pixelHeartPalette);
    } else {
      final int zY = 5 - (tick % 3);
      final int zX = catX + 1 + (tick % 2);
      const Color zCol = Color(0xCCEDE6DC);
      g.rect(zX, zY, 2, 1, zCol);
      g.px(zX, zY + 1, zCol);
      g.rect(zX, zY + 2, 2, 1, zCol);
      if (tick >= 2) {
        g.px(zX + 4, zY - 1, const Color(0x88DFA85A));
      }
    }

    // Small potted trailing plant on right of center gap
    final int potX = cx + 9;
    g.rect(potX, 11, 4, 3, const Color(0xFFB55D3D));
    g.rect(potX - 1, 10, 6, 1, const Color(0xFF5C855C));
    g.rect(potX, 9, 4, 1, const Color(0xFF74A170));
    g.px(potX + 4, 12, const Color(0xFF5C855C));
    g.px(potX + 4, 14, const Color(0xFF6B8F6B));
    g.px(potX + 3, 16, const Color(0xFF5C855C));
    g.px(potX + 4, 18, const Color(0xFF6B8F6B));
  }

  @override
  bool shouldRepaint(covariant _BookshelfCatPainter oldDelegate) =>
      oldDelegate.tick != tick || oldDelegate.petProgress != petProgress;
}