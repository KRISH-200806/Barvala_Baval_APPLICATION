import 'package:injectable/injectable.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';

@lazySingleton
@injectable
class SocketService {
  void init() {
    //
    getIt.resetLazySingleton<SocketService>();
  }
}
