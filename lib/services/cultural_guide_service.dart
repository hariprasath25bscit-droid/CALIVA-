import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/repositories/cultural_repository.dart';

/// Compatibility facade over [CulturalRepository].
/// The catalog now lives in the repository (structured by category, region
/// and verified sources); screens should prefer the repository directly.
abstract final class CulturalGuideService {
  static final CulturalRepository _repository = CulturalRepository();

  static List<CulturalEntry> get entries => _repository.all;

  /// Case-insensitive search (delegates to CulturalRepository.query).
  static List<CulturalEntry> search(String query) =>
      _repository.searchEntries(query);
}
