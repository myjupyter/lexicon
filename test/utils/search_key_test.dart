import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/utils/search_key.dart';

void main() {
  test('ignores case and accents', () {
    expect(foldForSearch('École'), 'ecole');
    expect(foldForSearch('GARÇON'), 'garcon');
    expect(foldForSearch('e\u0301cole'), 'ecole');
  });

  test('treats ё as е', () {
    expect(foldForSearch('Ёж'), 'еж');
    expect(foldForSearch('е\u0308ж'), 'еж');
  });

  test('keeps й distinct from и', () {
    expect(foldForSearch('Йод'), 'йод');
    expect(foldForSearch('и\u0306од'), 'йод');
  });

  test('splits ligatures into two letters', () {
    expect(foldForSearch('Œuvre'), 'oeuvre');
    expect(foldForSearch('æther'), 'aether');
  });

  test('treats both apostrophes alike', () {
    expect(foldForSearch('l’été'), "l'ete");
    expect(foldForSearch("l'été"), "l'ete");
  });

  test('separates values so a match cannot span two of them', () {
    final key = searchKey(['Run', null, 'бежать']);

    expect(key, 'run\nбежать');
    expect(key, isNot(contains('runбежать')));
  });
}
