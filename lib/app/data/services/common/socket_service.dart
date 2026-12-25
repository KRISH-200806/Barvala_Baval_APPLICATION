import 'package:injectable/injectable.dart';
import 'package:baravala_baval/app/utils/helpers/injectable/injectable.dart';

@lazySingleton
@injectable
class SocketService {
  void init() {
    //
    getIt.resetLazySingleton<SocketService>();
  }
}
