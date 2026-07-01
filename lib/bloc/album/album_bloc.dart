import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/api_service.dart';
import 'album_event.dart';
import 'album_state.dart';

class AlbumBloc extends Bloc<AlbumEvent, AlbumState> {
  final ApiService apiService;

  AlbumBloc(this.apiService) : super(AlbumInitial()) {
    on<FetchAlbums>(_onFetchAlbums);
    on<AddAlbum>(_onAddAlbum);
    on<UpdateAlbum>(_onUpdateAlbum);
    on<DeleteAlbum>(_onDeleteAlbum);
  }

  Future<void> _onFetchAlbums(FetchAlbums event, Emitter<AlbumState> emit) async {
    emit(AlbumLoading());
    try {
      final response = await apiService.getAlbums();
      emit(AlbumLoaded(response.data));
    } catch (e) {
      emit(AlbumError('Failed to load albums: ${e.toString()}'));
    }
  }

  Future<void> _onAddAlbum(AddAlbum event, Emitter<AlbumState> emit) async {
    emit(AlbumLoading());
    try {
      await apiService.createAlbum(
        formatId: event.formatId,
        title: event.title,
        artist: event.artist,
        releaseYear: event.releaseYear,
      );
      emit(AlbumActionSuccess('Album successfully added!'));
      
      // Automatically refresh albums
      final response = await apiService.getAlbums();
      emit(AlbumLoaded(response.data));
    } catch (e) {
      emit(AlbumError('Failed to add album: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateAlbum(UpdateAlbum event, Emitter<AlbumState> emit) async {
    emit(AlbumLoading());
    try {
      await apiService.updateAlbum(
        id: event.id,
        formatId: event.formatId,
        title: event.title,
        artist: event.artist,
        releaseYear: event.releaseYear,
      );
      emit(AlbumActionSuccess('Album successfully updated!'));
      
      // Automatically refresh albums
      final response = await apiService.getAlbums();
      emit(AlbumLoaded(response.data));
    } catch (e) {
      emit(AlbumError('Failed to update album: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteAlbum(DeleteAlbum event, Emitter<AlbumState> emit) async {
    emit(AlbumLoading());
    try {
      await apiService.deleteAlbum(event.id);
      emit(AlbumActionSuccess('Album successfully deleted!'));
      
      // Automatically refresh albums
      final response = await apiService.getAlbums();
      emit(AlbumLoaded(response.data));
    } catch (e) {
      emit(AlbumError('Failed to delete album: ${e.toString()}'));
    }
  }
}
