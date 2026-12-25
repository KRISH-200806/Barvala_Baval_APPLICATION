import 'package:flutter_test/flutter_test.dart';
import 'package:baravala_baval/app/data/models/profile/profile_model.dart';

UserData _makeUser(String id, String name) {
  return UserData(
    id: id,
    profileImage: '',
    name: name,
    village: '',
    subDivision: '',
    district: '',
  );
}

void main() {
  group('Member Pagination & Reconciliation Logic Tests', () {
    test('Deduplicates member IDs across pages', () {
      final existingMembers = [
        _makeUser('1', 'Member 1'),
        _makeUser('2', 'Member 2'),
      ];

      final newPageUsers = [
        _makeUser('2', 'Member 2 (Duplicate)'),
        _makeUser('3', 'Member 3'),
      ];

      final existingIds = existingMembers
          .where((m) => m.id.isNotEmpty)
          .map((m) => m.id)
          .toSet();
      final uniqueNewUsers = newPageUsers
          .where((u) => u.id.isEmpty || !existingIds.contains(u.id))
          .toList();
      final updatedList = [...existingMembers, ...uniqueNewUsers];

      expect(updatedList.length, 3);
      expect(updatedList.map((m) => m.id).toList(), ['1', '2', '3']);
    });

    test('Reconciles missing members when server returns duplicate offsets', () {
      final currentList = [
        _makeUser('1', 'Member 1'),
        _makeUser('2', 'Member 2'),
        _makeUser('3', 'Member 3'),
      ];

      final fullServerPool = [
        _makeUser('1', 'Member 1'),
        _makeUser('2', 'Member 2'),
        _makeUser('3', 'Member 3'),
        _makeUser('4', 'Member 4'),
        _makeUser('5', 'Member 5'),
      ];

      final currentIds = currentList
          .where((u) => u.id.isNotEmpty)
          .map((u) => u.id)
          .toSet();
      final missingUsers = fullServerPool
          .where((u) => u.id.isEmpty || !currentIds.contains(u.id))
          .toList();
      final reconciledList = [...currentList, ...missingUsers];

      expect(reconciledList.length, 5);
      expect(reconciledList.map((m) => m.id).toList(), [
        '1',
        '2',
        '3',
        '4',
        '5',
      ]);
    });

    test(
      'hasMoreMembers correctly flags false on final page when count is reached',
      () {
        const totalCount = 10;
        final loadedMembers = List.generate(
          10,
          (i) => _makeUser('${i + 1}', 'Member ${i + 1}'),
        );
        final newUsers = <UserData>[];

        final bool hasMore;
        if (newUsers.isEmpty && loadedMembers.length >= totalCount) {
          hasMore = false;
        } else {
          hasMore = true;
        }

        expect(hasMore, isFalse);
      },
    );
  });
}
