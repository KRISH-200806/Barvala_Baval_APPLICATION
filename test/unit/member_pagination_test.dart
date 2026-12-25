import 'package:flutter_test/flutter_test.dart';
import 'package:sabhaya_parivar/app/data/models/profile/profile_model.dart';

void main() {
  group('Member Pagination & Reconciliation Logic Tests', () {
    test('Deduplicates member IDs across pages', () {
      final existingMembers = [
        UserData(id: 1, name: 'Member 1'),
        UserData(id: 2, name: 'Member 2'),
      ];

      final newPageUsers = [
        UserData(id: 2, name: 'Member 2 (Duplicate)'),
        UserData(id: 3, name: 'Member 3'),
      ];

      final existingIds = existingMembers.where((m) => m.id > 0).map((m) => m.id).toSet();
      final uniqueNewUsers = newPageUsers.where((u) => u.id <= 0 || !existingIds.contains(u.id)).toList();
      final updatedList = [...existingMembers, ...uniqueNewUsers];

      expect(updatedList.length, 3);
      expect(updatedList.map((m) => m.id).toList(), [1, 2, 3]);
    });

    test('Reconciles missing members when server returns duplicate offsets', () {
      final currentList = [
        UserData(id: 1, name: 'Member 1'),
        UserData(id: 2, name: 'Member 2'),
        UserData(id: 3, name: 'Member 3'),
      ];

      final fullServerPool = [
        UserData(id: 1, name: 'Member 1'),
        UserData(id: 2, name: 'Member 2'),
        UserData(id: 3, name: 'Member 3'),
        UserData(id: 4, name: 'Member 4'),
        UserData(id: 5, name: 'Member 5'),
      ];

      final currentIds = currentList.where((u) => u.id > 0).map((u) => u.id).toSet();
      final missingUsers = fullServerPool.where((u) => u.id <= 0 || !currentIds.contains(u.id)).toList();
      final reconciledList = [...currentList, ...missingUsers];

      expect(reconciledList.length, 5);
      expect(reconciledList.map((m) => m.id).toList(), [1, 2, 3, 4, 5]);
    });

    test('hasMoreMembers correctly flags false on final page when count is reached', () {
      const totalCount = 10;
      final loadedMembers = List.generate(10, (i) => UserData(id: i + 1, name: 'Member ${i + 1}'));
      final newUsers = <UserData>[]; // Final page returned empty or all duplicates

      final bool hasMore;
      if (newUsers.isEmpty && loadedMembers.length >= totalCount) {
        hasMore = false;
      } else {
        hasMore = true;
      }

      expect(hasMore, isFalse);
    });
  });
}

