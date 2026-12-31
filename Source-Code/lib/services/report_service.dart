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
        'Summary: ${record.safeCount} Safe · ${record.needsRepairCount} Needs Repair · ${record.damagedCount} Damaged · ${record.naCount} N/A',
      )
      ..writeln();

    final issues = record.results.where((r) => r.status.isFlagged).toList();
    if (issues.isNotEmpty) {
      buffer.writeln('EQUIPMENT CONDITIONS FLAGGED:');
      for (final issue in issues) {
        buffer.writeln(
          '- [${issue.status.label.toUpperCase()} / ${issue.severity.label.toUpperCase()}] ${issue.category.label}: ${issue.title}',
        );
        if (issue.note.trim().isNotEmpty) {
          buffer.writeln('  Note: ${issue.note.trim()}');
        }
        if (issue.photoPath != null && issue.photoPath!.isNotEmpty) {
          buffer.writeln('  Photo attached: 1');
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
      final tag = h.isRepairRequest
          ? '${h.repairPriority.label.toUpperCase()} PRIORITY'
          : h.severity.label.toUpperCase();
      buffer
        ..writeln('- [$tag] ${h.title} (${h.playgroundName})')
        ..writeln(
          '  Status: ${h.status.label} | Category: ${h.category.label}${h.equipmentName.isNotEmpty ? ' | Equipment: ${h.equipmentName}' : ''} | Reported: ${SafetyFormatters.shortDate(h.reportedAt)}',
        );
      if (h.description.isNotEmpty) {
        buffer.writeln('  Damage Details: ${h.description}');
      }
      if (h.safetyObservations.isNotEmpty) {
        buffer.writeln('  Safety Observations: ${h.safetyObservations}');
      }
      if (h.allPhotoPaths.isNotEmpty) {
        buffer.writeln('  Photos attached: ${h.allPhotoPaths.length}');
      }
      buffer.writeln();
    }
    buffer.writeln('Generated offline by PlaygroundLens.');
    return buffer.toString();
  }
}
