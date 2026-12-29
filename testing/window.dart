import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const narrowWindow = Size(390, 844);
const desktopWindow = Size(1280, 800);

void setWindowSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
