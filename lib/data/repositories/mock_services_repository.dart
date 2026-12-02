import 'dart:async';
import '../models/laundry_service.dart';
import '../repositories/services_repository.dart';
import '../services/seed_data.dart';
import '../../core/config.dart';

/// In-memory mock implementation of [ServicesRepository] with Stream support.
class MockServicesRepository implements ServicesRepository {
  final List<LaundryService> _services = [];
  final _controller = StreamController<List<LaundryService>>.broadcast();

  MockServicesRepository() {
    _services.addAll(SeedData.services());
    _emit();
  }

  void _emit() {
    _controller.add(List.unmodifiable(_services));
  }

  @override
  Stream<List<LaundryService>> watchServices() async* {
    yield List.unmodifiable(_services);
    yield* _controller.stream;
  }

  @override
  Stream<List<LaundryService>> watchActiveServices() async* {
    yield List.unmodifiable(_services.where((s) => s.isActive));
    yield* _controller.stream
        .map((list) => list.where((s) => s.isActive).toList());
  }

  @override
  Future<LaundryService?> getService(String id) async {
    return _services.where((s) => s.id == id).firstOrNull;
  }

  @override
  Future<void> addService(LaundryService service) async {
    _services.add(service);
    _emit();
  }

  @override
  Future<void> updateService(LaundryService service) async {
    final idx = _services.indexWhere((s) => s.id == service.id);
    if (idx >= 0) {
      _services[idx] = service;
      _emit();
    }
  }

  @override
  Future<void> archiveService(String id) async {
    final idx = _services.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      _services[idx] = _services[idx].copyWith(isActive: false);
      _emit();
    }
  }

  @override
  Future<double> getDeliveryFee() async => AppConfig.defaultDeliveryFee;

  @override
  Future<void> updateDeliveryFee(double fee) async {
    AppConfig.defaultDeliveryFee = fee;
  }

  void dispose() => _controller.close();
}
