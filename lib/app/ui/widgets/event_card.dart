import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class EventCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;

  const EventCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Get.theme.customColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 0.h,
              mainAxisSpacing: 0.h,
              childAspectRatio: 1.5,
            ),
            itemCount: 6,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                    ),
                  ),
                  child: CustomImageView(
                    radius: const BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                    ),
                    imagePath: imagePath,
                  ),
                );
              } else if (index == 2) {
                return Container(
                  decoration: BoxDecoration(
                    color: Get.theme.customColors.darkGrey!.withValues(
                      alpha: 0.1 + index * 0.15,
                    ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(10.0),
                    ),
                  ),
                );
              } else {
                return Container(
                  color: Get.theme.customColors.darkGrey!.withValues(
                    alpha: 0.1 + index * 0.15,
                  ),
                );
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Get.theme.textTheme.titleMedium!.copyWith(
                    color: Get.theme.customColors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 15.sp,
                  ),
                ),
                Text(
                  subtitle,
                  style: Get.theme.textTheme.bodySmall!.copyWith(
                    color: Get.theme.customColors.darkGrey,
                    fontWeight: FontWeight.w400,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
