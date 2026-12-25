import 'package:flutter_test/flutter_test.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_business_model.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/auth_model.dart';
import 'package:sabhaya_parivar/app/data/models/businessModel/business_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/all_business_get_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/category_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/sub_catrgory_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/member_details_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/profile_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/update_profile_model.dart'
    as update_profile;
import 'package:sabhaya_parivar/app/data/models/profile/user_profile_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/extensions/extensions.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const oid1 = '6b2d4c77f248072714936b87';
  const oid2 = '6b2d5365cb22ac661905331b';

  group('MongoDB ObjectId string ID parsing across models', () {
    test('AuthModel parses string ObjectId and numeric int user_id', () {
      final mongo = AuthModel.fromJson({
        'status': true,
        'message': 'ok',
        'token': 'jwt',
        'is_admin': false,
        'user_id': oid1,
      });
      final legacy = AuthModel.fromJson({
        'status': true,
        'message': 'ok',
        'token': 'jwt',
        'is_admin': true,
        'user_id': 42,
      });

      expect(mongo.userId, oid1);
      expect(legacy.userId, '42');
    });

    test('Profile, UpdateProfile, UserProfile and MemberDetails parse _id/id', () {
      final profileUser = UserData.fromJson({'_id': oid1, 'name': 'Test'});
      final updatedUser = update_profile.UserData.fromJson({'id': oid2});
      final memberData = MemberData.fromJson({'_id': oid1, 'name': 'Member'});
      final businessDetail = BusinessDetails.fromJson({'_id': oid2, 'name': 'Shop'});
      final detailsData = MemberDetailsData.fromJson({'id': oid1, 'name': 'D'});
      final detailsBiz = MemberBusinessDetail.fromJson({'business_id': oid2});

      expect(profileUser.id, oid1);
      expect(updatedUser.id, oid2);
      expect(memberData.id, oid1);
      expect(businessDetail.businessId, oid2);
      expect(detailsData.id, oid1);
      expect(detailsBiz.businessId, oid2);
    });

    test('Business, Advertisement, Category, SubCategory, Announcement, PendingBusiness', () {
      final cat = MainCategory.fromJson({'_id': oid1, 'name': 'IT'});
      final sub = SubCategory.fromJson({'id': oid2, 'name': 'Apps'});
      final ad = Advertisement.fromJson({
        '_id': oid1,
        'user_id': {'_id': oid2},
        'business_name': 'Tech',
      });
      final homeAd = Advertisements.fromJson({'_id': oid1, 'name': 'HomeTech'});
      final ann = Announcement.fromJson({'_id': oid1, 'title': 'Notice'});
      final pendingBiz = PendingBusinessModel.fromJson({
        '_id': oid2,
        'business_name': 'Pending',
      });

      expect(cat.id, oid1);
      expect(sub.id, oid2);
      expect(ad.id, oid1);
      expect(ad.userId, oid2);
      expect(homeAd.id, oid1);
      expect(ann.id, oid1);
      expect(pendingBiz.businessId, oid2);
      expect(pendingBiz.toAdvertisement().id, oid2);
    });

    test('SharedPreferencesX.userId reads String and migrates legacy int', () async {
      SharedPreferences.setMockInitialValues({'userId': 99});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.userId, '99');

      prefs.userId = oid1;
      expect(prefs.userId, oid1);
    });
  });
}
