import '../models/models.dart';
import '../utils/formatters.dart';

abstract final class ReportService {
  static String formatInspectionReport(InspectionRecord record) {
    final buffer = StringBuffer()
      ..writeln('PLAYGROUNDLENS SAFETY INSPECTION REPORT')
      ..writeln('=======================================')
      ..writeln('Playground: ${record.playgroundName}')
      ..writeln('Date: ${SafetyFormatters.shortDateTime(record.timestamp)}')
      ..writeln('Inspector: ${record.inspectorName}')
      ..writeln('Safety Score: ${record.scorePercent}% (${record.verdict.label})')
      ..writeln(
        'Summary: ${record.passCount} Pass · ${record.issueCount} Issue · ${record.naCount} N/A',
      )
      ..writeln();

    final issues = record.results
        .where((r) => r.status == CheckStatus.issue)
        .toList();
    if (issues.isNotEmpty) {
      buffer.writeln('ISSUES FLAGGED:');
      for (final issue in issues) {
        buffer.writeln(
          '- [${issue.severity.label.toUpperCase()}] ${issue.category.label}: ${issue.title}',
        );
        if (issue.note.trim().isNotEmpty) {
          buffer.writeln('  Note: ${issue.note.trim()}');
        }
      }
      buffer.writeln();
    }

    if (record.overallNotes.trim().isNotEmpty) {
      buffer
        ..writeln('INSPECTOR NOTES:')
        ..writeln(record.overallNotes.trim())
        ..writeln();
    }

    buffer.writeln('Generated offline by PlaygroundLens.');
    return buffer.toString();
  }

  static String formatOpenHazardsReport(List<HazardReport> openHazards) {
    final buffer = StringBuffer()
      ..writeln('PLAYGROUNDLENS OPEN HAZARDS REPORT')
      ..writeln('==================================')
      ..writeln('Generated: ${SafetyFormatters.shortDateTime(DateTime.now())}')
      ..writeln('Total Open Hazards: ${openHazards.length}')
      ..writeln();

    if (openHazards.isEmpty) {
      buffer.writeln('No open hazards reported. All tracked items are resolved.');
      return buffer.toString();
    }

    for (final h in openHazards) {
      buffer
        ..writeln(
          '- [${h.severity.label.toUpperCase()}] ${h.title} (${h.playgroundName})',
        )
        ..writeln(
          '  Category: ${h.category.label} | Reported: ${SafetyFormatters.shortDate(h.reportedAt)}',
        );
      if (h.description.isNotEmpty) {
        buffer.writeln('  Details: ${h.description}');
      }
      buffer.writeln();
    }
    buffer.writeln('Generated offline by PlaygroundLens.');
    return buffer.toString();
  }
}
