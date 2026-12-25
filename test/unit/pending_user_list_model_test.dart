import 'package:flutter_test/flutter_test.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_user_list_model.dart';

void main() {
  group('UsersResponseModel.fromJson', () {
    test('parses paginated response wrapped in results', () {
      final json = {
        'count': 1,
        'next': null,
        'previous': null,
        'results': {
          'status': true,
          'message': 'Users fetched successfully',
          'pending_count': 1,
          'users': [
            {
              'id': 67,
              'name': 'Hardik',
              'father_name': 'P',
              'email': 'hpsabhaya@gmail.com',
              'mobile_number': '9876543214',
              'village': 'Gundala',
              'is_approved': false,
            },
          ],
        },
      };

      final parsed = UsersResponseModel.fromJson(json);

      expect(parsed.status, isTrue);
      expect(parsed.message, 'Users fetched successfully');
      expect(parsed.pendingCount, 1);
      expect(parsed.users.length, 1);
      expect(parsed.users.first.id, '67');
      expect(parsed.users.first.name, 'Hardik');
      expect(parsed.users.first.isApproved, isFalse);
    });

    test('parses MongoDB ObjectId string id', () {
      final json = {
        'status': true,
        'message': 'ok',
        'pending_count': 1,
        'users': [
          {
            '_id': '6b2d5365cb22ac661905331b',
            'name': 'Hardik',
          },
        ],
      };

      final parsed = UsersResponseModel.fromJson(json);

      expect(parsed.users.first.id, '6b2d5365cb22ac661905331b');
    });

    test('parses flat response and handles nulls safely', () {
      final json = <String, dynamic>{
        'status': null,
        'message': null,
        'pending_count': null,
        'users': null,
      };

      final parsed = UsersResponseModel.fromJson(json);

      expect(parsed.status, isFalse);
      expect(parsed.message, '');
      expect(parsed.pendingCount, 0);
      expect(parsed.users, isEmpty);
    });
  });
}
