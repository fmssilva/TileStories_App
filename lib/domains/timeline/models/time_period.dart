import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

// Plain Dart enum — NOT Freezed.
// Freezed is only justified for union types, JSON deserialization, or many-field copyWith.
// A 4-value epoch enum with getters needs none of that.
//
// accentColor is intentionally absent from this model — it belongs at the widget layer
// as a local switch, keeping the domain model free of UI/color concerns.
enum TimePeriod {
  pre1755,
  earthquake,
  pombalina,
  today;

  /// Representative year for each epoch.
  /// Used as a compact visual label in the timeline slider.
  /// Note: pombalina uses 1780 — rebuilding began 1755 and was largely complete by 1775;
  /// 1780 is a round year that avoids implying an exact completion date.
  int get year => switch (this) {
    TimePeriod.pre1755 => 1700,
    TimePeriod.earthquake => 1755,
    TimePeriod.pombalina => 1780,
    TimePeriod.today => 2025,
  };

  /// Primary epoch label — shown in the segmented button and epoch header.
  TranslatableString get label => switch (this) {
    TimePeriod.pre1755 => t(
      pt: 'Lisboa 1700',
      en: 'Lisbon 1700',
      es: 'Lisboa 1700',
    ),
    TimePeriod.earthquake => t(
      pt: 'Terramoto 1755',
      en: 'Earthquake 1755',
      es: 'Terremoto 1755',
    ),
    TimePeriod.pombalina => t(
      pt: 'Reconstrucao',
      en: 'Reconstruction',
      es: 'Reconstruccion',
    ),
    TimePeriod.today => t(
      pt: 'Lisboa Hoje',
      en: 'Lisbon Today',
      es: 'Lisboa Hoy',
    ),
  };

  /// Subtitle shown below the primary label in the epoch header widget.
  TranslatableString get subtitle => switch (this) {
    TimePeriod.pre1755 => t(
      pt: 'Antes do terramoto',
      en: 'Before the earthquake',
      es: 'Antes del terremoto',
    ),
    TimePeriod.earthquake => t(
      pt: '1 de novembro 1755',
      en: '1 November 1755',
      es: '1 noviembre 1755',
    ),
    TimePeriod.pombalina => t(
      pt: 'Reconstrucao Pombalina',
      en: 'Pombaline Rebuilding',
      es: 'Reconstruccion Pombalina',
    ),
    TimePeriod.today => t(
      pt: 'Lisboa actual',
      en: 'Present day Lisbon',
      es: 'Lisboa actual',
    ),
  };
}
