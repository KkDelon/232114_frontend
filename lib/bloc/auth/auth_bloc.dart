import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/api_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;

  AuthBloc(this.apiService) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoggedIn>(_onLoggedIn);
    on<LoggedOut>(_onLoggedOut);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await apiService.getToken();
      if (token != null) {
        emit(Authenticated(token));
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(AuthError('Failed to initialize authentication: ${e.toString()}'));
    }
  }

  Future<void> _onLoggedIn(LoggedIn event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await apiService.saveToken(event.token);
      emit(Authenticated(event.token));
    } catch (e) {
      emit(AuthError('Failed to save session: ${e.toString()}'));
    }
  }

  Future<void> _onLoggedOut(LoggedOut event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      // Send logout request to backend API (fire and forget / ignore error if token invalid)
      await apiService.logout().catchError((_) => null);
    } catch (_) {}
    await apiService.clearToken();
    emit(Unauthenticated());
  }
}
