import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/api_service.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/album/album_bloc.dart';
import 'ui/login_page.dart';
import 'ui/dashboard_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  final apiService = ApiService();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(apiService)..add(AppStarted()),
        ),
        BlocProvider<AlbumBloc>(
          create: (context) => AlbumBloc(apiService),
        ),
      ],
      child: MyApp(apiService: apiService),
    ),
  );
}

class MyApp extends StatelessWidget {
  final ApiService apiService;

  const MyApp({Key? key, required this.apiService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Physical Album Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF11111E),
        colorScheme: const ColorScheme.dark().copyWith(
          primary: Colors.amberAccent,
          secondary: Colors.amberAccent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E2F),
          elevation: 0,
        ),
      ),
      home: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            return DashboardPage(apiService: apiService);
          }
          if (state is Unauthenticated) {
            return LoginPage(apiService: apiService);
          }
          if (state is AuthError) {
            // Can show login with error details
            return LoginPage(apiService: apiService);
          }
          
          // Initial or loading state
          return const Scaffold(
            backgroundColor: Color(0xFF11111E),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.album_outlined, size: 80, color: Colors.amberAccent),
                  SizedBox(height: 16),
                  CircularProgressIndicator(color: Colors.amberAccent),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
