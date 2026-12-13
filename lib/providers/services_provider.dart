// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/config.dart';
import '../data/models/laundry_service.dart';
import '../data/repositories/services_repository.dart';

class ServicesProvider extends ChangeNotifier {
  final ServicesRepository _servicesRepository;
  StreamSubscription? _sub;
  List<LaundryService> _services = [];
  double _deliveryFee = 30.0;
  bool _isLoading = true;

  ServicesProvider({required ServicesRepository servicesRepository})
      : _servicesRepository = servicesRepository {
    _init();
  }

  List<LaundryService> get services => _services;
  List<LaundryService> get activeServices =>
      _services.where((s) => s.isActive).toList();
  double get deliveryFee => _deliveryFee;
  bool get isLoading => _isLoading;

  Stream<List<LaundryService>> get servicesStream =>
      _servicesRepository.watchServices();
  Stream<List<LaundryService>> get activeServicesStream =>
      _servicesRepository.watchActiveServices();

  void _init() async {
    _deliveryFee = await _servicesRepository.getDeliveryFee();
    AppConfig.defaultDeliveryFee = _deliveryFee;
    _sub = _servicesRepository.watchServices().listen((list) {
      _services = list;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addService(LaundryService service) async {
    await _servicesRepository.addService(service);
  }

  Future<void> updateService(LaundryService service) async {
    await _servicesRepository.updateService(service);
  }

  Future<void> archiveService(String id) async {
    await _servicesRepository.archiveService(id);
  }

  Future<void> updateDeliveryFee(double fee) async {
    _deliveryFee = fee;
    AppConfig.defaultDeliveryFee = fee;
    await _servicesRepository.updateDeliveryFee(fee);
    notifyListeners();
  }

  /// Re-fetches delivery fee and latest services from the repository.
  Future<void> refresh() async {
    _deliveryFee = await _servicesRepository.getDeliveryFee();
    AppConfig.defaultDeliveryFee = _deliveryFee;
    _services = await _servicesRepository.watchServices().first;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
