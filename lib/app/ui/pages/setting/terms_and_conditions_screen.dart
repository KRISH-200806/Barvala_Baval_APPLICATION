import 'package:baravala_baval/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:baravala_baval/app/ui/widgets/app_web_view_page.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppWebViewPage(
      title: AppStrings.T.lbl_terms_and_conditions,
      subtitle: 'Rules & guidelines · નિયમો અને શરતો',
      url: ApiEndPoint.termsAndConditionsUrl,
    );
  }
}
