abstract class AlbumEvent {}

class FetchAlbums extends AlbumEvent {}

class AddAlbum extends AlbumEvent {
  final int formatId;
  final String title;
  final String artist;
  final int releaseYear;

  AddAlbum({
    required this.formatId,
    required this.title,
    required this.artist,
    required this.releaseYear,
  });
}

class UpdateAlbum extends AlbumEvent {
  final int id;
  final int formatId;
  final String title;
  final String artist;
  final int releaseYear;

  UpdateAlbum({
    required this.id,
    required this.formatId,
    required this.title,
    required this.artist,
    required this.releaseYear,
  });
}

class DeleteAlbum extends AlbumEvent {
  final int id;
  DeleteAlbum(this.id);
}
