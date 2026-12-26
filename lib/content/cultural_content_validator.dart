import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/utilities/regions.dart';

/// Publication status of a repository entity.
enum ContentStatus {
  /// All required fields present and backed by verifiable sources.
  verified,

  /// Missing/invalid information — must not be presented as final content.
  incomplete,
}

/// One validation problem found in an entry.
/// [code] is a stable machine key (e.g. 'duplicateName') that the UI maps to
/// a localized message; [message] is the English default for logs/tests.
class ContentIssue {
  const ContentIssue(this.field, this.message, {this.code, this.param})
    : assert(code != null || message != '');

  /// Creates an issue identified by a localization [code] (+ optional param).
  const ContentIssue.code(this.field, this.code, {this.param}) : message = '';

  final String field;

  /// English message (empty for coded issues — resolve via l10n mapping).
  final String message;

  /// Stable i18n key, or null for free-form English messages.
  final String? code;

  /// Placeholder value for the localized template (field name, URL, list).
  final String? param;

  /// Human-readable English text (for logs and tests).
  String get displayMessage {
    if (message.isNotEmpty) return message;
    return switch (code) {
      'empty' => '$param must not be empty',
      'slug' => 'ID must be a lowercase slug (a-z, 0-9, -)',
      'category' => 'Category must be one of $param',
      'regionCategory' => 'Region category must be a known region',
      'monthRange' => 'Month must be between 1 and 12',
      'dayRange' => 'Day must be between 1 and 31',
      'dayWithoutMonth' => 'A day needs a usual month; leave the day empty for year-round practices',
      'sourceRequired' => 'At least one source reference is required',
      'sourceUrl' => 'Source URL must be a valid https URL: $param',
      'historicalSource' =>
        'Historical information requires a source reference',
      'duplicateId' => 'Duplicate ID in catalog',
      'duplicateName' => 'Duplicate name in catalog',
      'notFound' => 'Entry not found in catalog',
      'jsonInvalid' => 'Not valid JSON',
      'jsonObject' => 'Expected an object with entries',
      'entriesList' => 'Entries must be a list',
      'entryObject' => 'Each entry must be an object',
      'malformedEntry' => 'Malformed entry object',
      _ => code ?? '',
    };
  }

  @override
  String toString() => '$field: $displayMessage';

  @override
  bool operator ==(Object other) =>
      other is ContentIssue &&
      other.field == field &&
      other.message == message &&
      other.code == code &&
      other.param == param;

  @override
  int get hashCode => Object.hash(field, message, code, param);
}

/// Publishing rules for cultural repository entities.
///
/// An entry is [ContentStatus.verified] only when every check passes:
/// required text fields are present, the category/region are from the
/// controlled taxonomies, the month/day are valid, and at least one source
/// reference with a well-formed https URL backs the facts. Historical
/// background may only be published when sources exist.
abstract final class CulturalContentValidator {
  static ContentStatus statusOf(CulturalEntry entry) =>
      validateEntry(entry).isEmpty
      ? ContentStatus.verified
      : ContentStatus.incomplete;

  static bool isVerified(CulturalEntry entry) =>
      statusOf(entry) == ContentStatus.verified;

  static List<ContentIssue> validateEntry(CulturalEntry entry) {
    final issues = <ContentIssue>[];

    void requireText(String value, String field) {
      if (value.trim().isEmpty) {
        issues.add(ContentIssue.code(field, 'empty', param: field));
      }
    }

    if (entry.id.trim().isEmpty) {
      issues.add(const ContentIssue.code('id', 'empty', param: 'id'));
    } else if (!RegExp(r'^[a-z0-9][a-z0-9-]*$').hasMatch(entry.id)) {
      issues.add(const ContentIssue.code('id', 'slug'));
    }
    requireText(entry.name, 'name');
    requireText(entry.region, 'region');
    requireText(entry.description, 'description');
    requireText(entry.significance, 'significance');
    requireText(entry.observedBy, 'observedBy');

    if (!CulturalCategory.all.contains(entry.category)) {
      issues.add(
        ContentIssue.code(
          'category',
          'category',
          param: CulturalCategory.all.join(', '),
        ),
      );
    }
    final regionCategory = entry.regionCategory;
    if (regionCategory == null ||
        !Regions.culturalRegions.contains(regionCategory)) {
      issues.add(const ContentIssue.code('regionCategory', 'regionCategory'));
    }

    final month = entry.typicalMonth;
    final monthValid = month != null && month >= 1 && month <= 12;
    if (month != null && !monthValid) {
      issues.add(const ContentIssue.code('typicalMonth', 'monthRange'));
    }
    final day = entry.typicalDay;
    if (day != null) {
      if (day < 1) {
        issues.add(const ContentIssue.code('typicalDay', 'dayRange'));
      } else if (month == null) {
        // A day without a month can never be placed on the calendar.
        issues.add(const ContentIssue.code('typicalDay', 'dayWithoutMonth'));
      } else if (monthValid) {
        // Real month length (leap year so 29 February is accepted).
        final lastDay = DateTime(2024, month + 1, 0).day;
        if (day > lastDay) {
          issues.add(const ContentIssue.code('typicalDay', 'dayRange'));
        }
      } else if (day > 31) {
        issues.add(const ContentIssue.code('typicalDay', 'dayRange'));
      }
    }

    if (entry.sources.isEmpty) {
      issues.add(const ContentIssue.code('sources', 'sourceRequired'));
    }
    for (final source in entry.sources) {
      if (source.title.trim().isEmpty) {
        issues.add(
          const ContentIssue.code(
            'source.title',
            'empty',
            param: 'source.title',
          ),
        );
      }
      if (source.publisher.trim().isEmpty) {
        issues.add(
          const ContentIssue.code(
            'source.publisher',
            'empty',
            param: 'source.publisher',
          ),
        );
      }
      final uri = Uri.tryParse(source.url);
      if (uri == null ||
          uri.scheme != 'https' ||
          !uri.hasAuthority ||
          uri.host.isEmpty) {
        issues.add(
          ContentIssue.code('source.url', 'sourceUrl', param: source.url),
        );
      }
    }

    if (entry.hasHistoricalBackground && entry.sources.isEmpty) {
      issues.add(
        const ContentIssue.code('historicalBackground', 'historicalSource'),
      );
    }

    return issues;
  }

  /// Validates a whole catalog: per-entry issues plus duplicate ids/names.
  static List<ContentIssue> validateCatalog(List<CulturalEntry> entries) {
    final issues = <ContentIssue>[];
    final seenIds = <String>{};
    final seenNames = <String>{};
    for (final entry in entries) {
      for (final issue in validateEntry(entry)) {
        issues.add(
          ContentIssue.code(
            '${entry.id}.${issue.field}',
            issue.code ?? '',
            param: issue.param,
          ),
        );
      }
      if (!seenIds.add(entry.id)) {
        issues.add(ContentIssue.code(entry.id, 'duplicateId'));
      }
      if (!seenNames.add(entry.name.trim().toLowerCase())) {
        issues.add(ContentIssue.code(entry.id, 'duplicateName'));
      }
    }
    return issues;
  }
}
