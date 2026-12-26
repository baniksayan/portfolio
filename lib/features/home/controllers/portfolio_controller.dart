import 'package:flutter/foundation.dart';

import '../../../data/repositories/portfolio_repository.dart';

/// Holds asynchronous portfolio data and cross-section interactive UI state.
class PortfolioController extends ChangeNotifier {
  PortfolioController({required this._repository});

  final PortfolioRepository _repository;

  PortfolioBundle? _bundle;
  PortfolioBundle? get bundle => _bundle;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Object? _error;
  Object? get error => _error;

  String _selectedProjectCategory = 'All';
  String get selectedProjectCategory => _selectedProjectCategory;

  String _selectedShowcaseCategory = 'All';
  String get selectedShowcaseCategory => _selectedShowcaseCategory;

  String? _selectedSkillHighlight;
  String? get selectedSkillHighlight => _selectedSkillHighlight;

  Future<void> load({bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bundle = await _repository.load(forceRefresh: forceRefresh);
    } catch (err) {
      _error = err;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setProjectCategory(String category) {
    if (_selectedProjectCategory == category) return;
    _selectedProjectCategory = category;
    notifyListeners();
  }

  void setShowcaseCategory(String category) {
    if (_selectedShowcaseCategory == category) return;
    _selectedShowcaseCategory = category;
    notifyListeners();
  }

  void toggleSkillHighlight(String skill) {
    _selectedSkillHighlight = _selectedSkillHighlight == skill ? null : skill;
    notifyListeners();
  }
}
