import 'package:flutter/material.dart';

class TabProvider extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void setIndex(int i) {
    if (i == _index) return;
    _index = i;
    notifyListeners();
    // debug
    // ignore: avoid_print
    print('[TabProvider] index=$_index');
  }
}
