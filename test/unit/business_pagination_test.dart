import 'package:flutter_test/flutter_test.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/all_business_get_model.dart';

void main() {
  group('Business Pagination & Reconciliation Logic Tests', () {
    test('Deduplicates advertisement IDs across pages', () {
      final existingAds = [
        Advertisement(id: 1, name: 'Biz 1'),
        Advertisement(id: 2, name: 'Biz 2'),
      ];

      final newPageAds = [
        Advertisement(id: 2, name: 'Biz 2 (Duplicate)'),
        Advertisement(id: 3, name: 'Biz 3'),
      ];

      final existingIds = existingAds.where((a) => a.id > 0).map((a) => a.id).toSet();
      final uniqueNewAds = newPageAds.where((a) => a.id <= 0 || !existingIds.contains(a.id)).toList();
      final updatedList = [...existingAds, ...uniqueNewAds];

      expect(updatedList.length, 3);
      expect(updatedList.map((a) => a.id).toList(), [1, 2, 3]);
    });

    test('Reconciles missing businesses when server non-deterministic order skips records', () {
      final currentList = [
        Advertisement(id: 1, name: 'Biz 1'),
        Advertisement(id: 2, name: 'Biz 2'),
      ];

      final fullServerPool = [
        Advertisement(id: 1, name: 'Biz 1'),
        Advertisement(id: 2, name: 'Biz 2'),
        Advertisement(id: 3, name: 'Biz 3'),
        Advertisement(id: 4, name: 'Biz 4'),
      ];

      final currentIds = currentList.where((a) => a.id > 0).map((a) => a.id).toSet();
      final missingAds = fullServerPool.where((a) => a.id <= 0 || !currentIds.contains(a.id)).toList();
      final reconciledList = [...currentList, ...missingAds];

      expect(reconciledList.length, 4);
      expect(reconciledList.map((a) => a.id).toList(), [1, 2, 3, 4]);
    });
  });
}

