import 'package:flutter/material.dart';

/// Schematic (non-geo) layout, traced directly from the hand-drawn
/// campus sketch. Canvas basis: 1400 x 868 — scaled to fit screen at runtime.
class LayoutBox {
  final double x, y, w, h;
  const LayoutBox(this.x, this.y, this.w, this.h);
  Offset get center => Offset(x + w / 2, y + h / 2);
}

const double kLayoutCanvasW = 1400;
const double kLayoutCanvasH = 868;

const Map<int, LayoutBox> campusLayout = {
  1:  LayoutBox(0,    5,   107, 140),
  2:  LayoutBox(0,    168, 107, 125),
  3:  LayoutBox(0,    325, 48,  85),
  4:  LayoutBox(0,    442, 50,  56),
  5:  LayoutBox(0,    515, 50,  57),
  6:  LayoutBox(0,    592, 58,  60),
  7:  LayoutBox(0,    665, 60,  195),
  8:  LayoutBox(100,  715, 280, 78),
  9:  LayoutBox(462,  708, 54,  95),
  10: LayoutBox(516,  708, 228, 72),
  11: LayoutBox(872,  750, 145, 83),
  12: LayoutBox(1128, 753, 126, 80),
  13: LayoutBox(852,  490, 372, 178),
  14: LayoutBox(665,  398, 283, 74),
  15: LayoutBox(178,  395, 455, 82),
  16: LayoutBox(192,  140, 66,  57),
  17: LayoutBox(183,  3,   107, 110),
  18: LayoutBox(295,  138, 237, 58),
  19: LayoutBox(617,  138, 114, 192),
  20: LayoutBox(733,  138, 90,  192),
  21: LayoutBox(912,  116, 85,  116),
  22: LayoutBox(1073, 32,  164, 318),
  23: LayoutBox(460,  838, 45,  22),
  24: LayoutBox(748,  838, 110, 22),
  25: LayoutBox(992,  0,   66,  15),
  26: LayoutBox(155,  378, 858, 312), // Ground — large open lawn (draw behind everything)
  27: LayoutBox(1305, 468, 83,  192),
  28: LayoutBox(390,  715, 40,  28),  // small landmark point, not a building
};