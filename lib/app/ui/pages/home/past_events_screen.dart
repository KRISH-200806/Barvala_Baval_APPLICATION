import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/ui/widgets/event_card.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class PastEventsScreen extends GetItHook<HomeController> {
  const PastEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return CustomAppbar(
      titleText: AppStrings.T.lbl_past_events,
      onLeadingTap: Get.back,
    );
  }

  Widget _buildBody() {
    final List<dynamic> events = []; // Events list from controller/API
    if (events.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 40.h),
          CustomEmptyState(
            imagePath: AssetConstants.emptyHome,
            title: AppStrings.T.lbl_no_data_found,
            subtitle: AppStrings.T.lbl_no_data_available,
          ),
        ],
      );
    }
    return ListView.builder(
      itemCount: events.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 10.h),
          child: EventCard(
            title: 'Title ${index + 1}',
            subtitle: 'Something short and simple here',
            imagePath: AssetConstants.pngBusinessBg,
          ),
        );
      },
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {}
}
