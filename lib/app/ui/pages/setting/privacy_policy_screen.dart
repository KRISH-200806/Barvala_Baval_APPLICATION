import 'package:baravala_baval/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:baravala_baval/app/ui/widgets/app_web_view_page.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppWebViewPage(
      title: AppStrings.T.lbl_privacy_policy,
      subtitle: 'Terms & conditions · ગોપનીયતા નીતિ',
      url: ApiEndPoint.privacyPolicyUrl,
    );
  }
}
