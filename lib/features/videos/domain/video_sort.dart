enum VideoSortField { date, name, size, duration }

class VideoSortOption {
  const VideoSortOption({
    this.field = VideoSortField.date,
    this.ascending = false,
  });

  final VideoSortField field;
  final bool ascending;

  VideoSortOption copyWith({VideoSortField? field, bool? ascending}) =>
      VideoSortOption(field: field ?? this.field, ascending: ascending ?? this.ascending);
}
