enum AudioSortField { date, title, duration, size }

class AudioSortOption {
  const AudioSortOption({
    this.field = AudioSortField.date,
    this.ascending = false,
  });

  final AudioSortField field;
  final bool ascending;

  AudioSortOption copyWith({AudioSortField? field, bool? ascending}) =>
      AudioSortOption(field: field ?? this.field, ascending: ascending ?? this.ascending);
}
