import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pawhelp/features/saved/saved_cases.dart';

void main() {
  test(
    'Recupera favoritos y borradores por cuenta después de reabrir',
    () async {
      final temp = await Directory.systemTemp.createTemp('pawhelp-sqlite-');
      addTearDown(() => temp.delete(recursive: true));
      final file = File('${temp.path}/pawhelp.sqlite');
      final first = SavedCases(NativeDatabase(file));
      await first.setFavorite('ana', 'caso-1', true);
      await first.setFavorite('ana', 'caso-1', true);
      await first.saveDraft('ana', {'title': 'Un borrador'});
      await first.close();

      final reopened = SavedCases(NativeDatabase(file));
      addTearDown(reopened.close);
      expect(await reopened.favorites('ana'), {'caso-1'});
      expect(await reopened.favorites('bea'), isEmpty);
      expect(await reopened.loadDraft('ana'), {'title': 'Un borrador'});
      expect(await reopened.loadDraft('bea'), isNull);
      await reopened.setFavorite('ana', 'caso-1', false);
      await reopened.clearDraft('ana');
      expect(await reopened.favorites('ana'), isEmpty);
      expect(await reopened.loadDraft('ana'), isNull);
    },
  );
}
