import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

abstract class GetItHook<T extends GetxController> extends StatefulWidget {
  const GetItHook({super.key, T? controller}) : _controller = controller;

  @override
  State<GetItHook> createState() => _GetItHookState<T>();

  void _onInit() => onInit();

  void onInit();

  bool get canDisposeController;

  Widget build(BuildContext context);

  T get controller {
    final localController = _controller;
    if (localController != null) return localController;
    if (Get.isRegistered<T>()) {
      return Get.find<T>();
    }
    if (getIt.isRegistered<T>()) {
      return getIt<T>();
    }
    try {
      return Get.find<T>();
    } catch (_) {
      return getIt<T>();
    }
  }

  final T? _controller;

  void onDispose();

  void _unRegister() {
    if (canDisposeController && getIt.isRegistered<T>()) {
      getIt.resetLazySingleton<T>();
    }
  }
}

class _GetItHookState<T extends GetxController> extends State<GetItHook> {
  @override
  Widget build(BuildContext context) => widget.build(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget._onInit();
      }
    });
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
    widget._unRegister();
  }
}
