import 'package:flutter_test/flutter_test.dart';
import 'package:baravala_baval/app/data/models/business_model/all_business_get_model.dart';

Advertisement _makeAd(String id, String name) {
  return Advertisement(
    id: id,
    name: name,
    village: '',
    userMobile: '',
    profile: '',
    businessName: name,
    address: '',
    category: '',
    subCategory: '',
    phone: '',
    whatsapp: '',
    banner: '',
  );
}

void main() {
  group('Business Pagination & Reconciliation Logic Tests', () {
    test('Deduplicates advertisement IDs across pages', () {
      final existingAds = [_makeAd('1', 'Biz 1'), _makeAd('2', 'Biz 2')];

      final newPageAds = [
        _makeAd('2', 'Biz 2 (Duplicate)'),
        _makeAd('3', 'Biz 3'),
      ];

      final existingIds = existingAds
          .where((a) => a.id.isNotEmpty)
          .map((a) => a.id)
          .toSet();
      final uniqueNewAds = newPageAds
          .where((a) => a.id.isEmpty || !existingIds.contains(a.id))
          .toList();
      final updatedList = [...existingAds, ...uniqueNewAds];

      expect(updatedList.length, 3);
      expect(updatedList.map((a) => a.id).toList(), ['1', '2', '3']);
    });

    test(
      'Reconciles missing businesses when server non-deterministic order skips records',
      () {
        final currentList = [_makeAd('1', 'Biz 1'), _makeAd('2', 'Biz 2')];

        final fullServerPool = [
          _makeAd('1', 'Biz 1'),
          _makeAd('2', 'Biz 2'),
          _makeAd('3', 'Biz 3'),
          _makeAd('4', 'Biz 4'),
        ];

        final currentIds = currentList
            .where((a) => a.id.isNotEmpty)
            .map((a) => a.id)
            .toSet();
        final missingAds = fullServerPool
            .where((a) => a.id.isEmpty || !currentIds.contains(a.id))
            .toList();
        final reconciledList = [...currentList, ...missingAds];

        expect(reconciledList.length, 4);
        expect(reconciledList.map((a) => a.id).toList(), ['1', '2', '3', '4']);
      },
    );
  });
}
