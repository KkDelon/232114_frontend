import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_service.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/album/album_bloc.dart';
import '../bloc/album/album_event.dart';
import '../bloc/album/album_state.dart';
import 'album_form_page.dart';

class DashboardPage extends StatefulWidget {
  final ApiService apiService;

  const DashboardPage({Key? key, required this.apiService}) : super(key: key);

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFormatFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        if (_tabController.index == 0) {
          _selectedFormatFilter = 'All';
        } else if (_tabController.index == 1) {
          _selectedFormatFilter = 'CD';
        } else {
          _selectedFormatFilter = 'Kaset';
        }
      });
    });
    // Fetch initial list of albums
    context.read<AlbumBloc>().add(FetchAlbums());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2F),
        title: const Text('Delete Album', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to delete this album from your collection?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Colors.amberAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AlbumBloc>().add(DeleteAlbum(id));
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2F),
        elevation: 4,
        title: const Text(
          'My Physical Albums',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.amberAccent),
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthBloc>().add(LoggedOut());
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amberAccent,
          labelColor: Colors.amberAccent,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'All Collection', icon: Icon(Icons.library_music_outlined)),
            Tab(text: 'CD Only', icon: Icon(Icons.album_outlined)),
            Tab(text: 'Kaset Only', icon: Icon(Icons.radio_outlined)),
          ],
        ),
      ),
      body: BlocListener<AlbumBloc, AlbumState>(
        listener: (context, state) {
          if (state is AlbumActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is AlbumError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        },
        child: BlocBuilder<AlbumBloc, AlbumState>(
          builder: (context, state) {
            if (state is AlbumLoading) {
              return const Center(child: CircularProgressIndicator(color: Colors.amberAccent));
            } else if (state is AlbumLoaded) {
              final allAlbums = state.albums;
              final filteredAlbums = allAlbums.where((album) {
                if (_selectedFormatFilter == 'All') return true;
                final formatName = album['format'] != null ? album['format']['name'] : '';
                return formatName.toString().toLowerCase() == _selectedFormatFilter.toLowerCase();
              }).toList();

              if (filteredAlbums.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.queue_music_outlined, size: 80, color: Colors.white.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text(
                        'No albums found in this format',
                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: filteredAlbums.length,
                itemBuilder: (context, index) {
                  final album = filteredAlbums[index];
                  final formatName = album['format'] != null ? album['format']['name'] : 'Unknown';
                  final isCd = formatName.toString().toUpperCase() == 'CD';

                  return Card(
                    color: const Color(0xFF1E1E2F),
                    margin: const EdgeInsets.only(bottom: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: isCd ? Colors.blueAccent.withOpacity(0.2) : Colors.orangeAccent.withOpacity(0.2),
                        child: Icon(
                          isCd ? Icons.album : Icons.radio,
                          color: isCd ? Colors.blueAccent : Colors.orangeAccent,
                        ),
                      ),
                      title: Text(
                        album['title'] ?? 'No Title',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            album['artist'] ?? 'Unknown Artist',
                            style: TextStyle(color: Colors.white.withOpacity(0.7)),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'Released: ${album['release_year']}',
                                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isCd ? Colors.blueAccent.withOpacity(0.3) : Colors.orangeAccent.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  formatName,
                                  style: TextStyle(
                                    color: isCd ? Colors.blueAccent : Colors.orangeAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Colors.amberAccent),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AlbumFormPage(
                                    apiService: widget.apiService,
                                    album: album,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () => _confirmDelete(context, album['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            return const Center(child: Text('Loading albums...', style: TextStyle(color: Colors.white)));
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amberAccent,
        foregroundColor: Colors.black,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AlbumFormPage(apiService: widget.apiService),
            ),
          );
        },
      ),
    );
  }
}
