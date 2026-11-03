import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const green = Color(0xff2f6b4f);
const greenDark = Color(0xff1f4a36);
const greenSoft = Color(0xffe3efe7);
const cream = Color(0xfff6f3ec);
const accent = Color(0xffff8a3d);
const ink = Color(0xff1d2521);
const muted = Color(0xff6f7873);

Color tint(String category) => switch (category) {
  'Основное' => const Color(0xffffead8),
  'Гарнир' => const Color(0xffe2f1dc),
  'Десерт' => const Color(0xfffde3ec),
  'Напитки' => const Color(0xffdfedfb),
  _ => const Color(0xffeeeeee),
};
