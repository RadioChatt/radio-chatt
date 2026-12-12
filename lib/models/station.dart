/// A radio station. [streamUrl] is the audio stream (used by the audio-only
/// page); [videoStreamUrl] is an optional live video stream (used by the video
/// page – when it is missing or fails, a live-studio visualizer is shown).
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.streamUrl,
    this.videoStreamUrl,
    this.logoUrl = '',
    this.genre = '',
    this.isActive = true,
  });

  final String id;
  final String name;
  final String streamUrl;
  final String? videoStreamUrl;
  final String logoUrl;
  final String genre;
  final bool isActive;

  bool get hasVideo =>
      videoStreamUrl != null && videoStreamUrl!.trim().isNotEmpty;

  Station copyWith({
    String? name,
    String? streamUrl,
    String? videoStreamUrl,
    bool clearVideoStreamUrl = false,
    String? logoUrl,
    String? genre,
    bool? isActive,
  }) {
    return Station(
      id: id,
      name: name ?? this.name,
      streamUrl: streamUrl ?? this.streamUrl,
      videoStreamUrl:
          clearVideoStreamUrl ? null : (videoStreamUrl ?? this.videoStreamUrl),
      logoUrl: logoUrl ?? this.logoUrl,
      genre: genre ?? this.genre,
      isActive: isActive ?? this.isActive,
    );
  }
}
