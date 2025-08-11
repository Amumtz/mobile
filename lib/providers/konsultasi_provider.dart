// lib/providers/konsultasi_provider.dart
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/konsultasi.dart';

class KonsultasiProvider with ChangeNotifier {
  final ApiService _konsultasiService;
  List<Konsultasi> _konsultasiList = [];
  bool _isLoading = false;

  KonsultasiProvider(this._konsultasiService);

  List<Konsultasi> get konsultasiList => _konsultasiList;
  bool get isLoading => _isLoading;


  Future<void> loadKonsultasi() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _konsultasiList = await _konsultasiService.getAllKonsultasi();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createKonsultasi({
    required int idPsikolog,
    required DateTime tglKonsul,
    required String jamKonsul,
    required String token,
  }) async {
    try {
      final result = await _konsultasiService.createKonsultasi(
        idPsikolog: idPsikolog,
        tglKonsul: tglKonsul.toIso8601String(),
        jamKonsul: jamKonsul,
      );
      if (result is Konsultasi) {
        _konsultasiList.add(result as Konsultasi);
        notifyListeners();
        return result;
      } else {
        throw Exception('Failed to create konsultasi: ${result.toString()}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteKonsultasi(int id) async {
    try {
      await _konsultasiService.deleteKonsultasi(id);
      _konsultasiList.removeWhere((k) => k.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}