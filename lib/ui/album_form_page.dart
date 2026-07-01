import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_service.dart';
import '../bloc/album/album_bloc.dart';
import '../bloc/album/album_event.dart';

class AlbumFormPage extends StatefulWidget {
  final ApiService apiService;
  final Map<dynamic, dynamic>? album; // Null for Add, non-null for Edit

  const AlbumFormPage({Key? key, required this.apiService, this.album}) : super(key: key);

  @override
  _AlbumFormPageState createState() => _AlbumFormPageState();
}

class _AlbumFormPageState extends State<AlbumFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _yearController = TextEditingController();
  
  List<dynamic> _formats = [];
  int? _selectedFormatId;
  bool _isLoadingFormats = true;

  bool get _isEditMode => widget.album != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _titleController.text = widget.album!['title'] ?? '';
      _artistController.text = widget.album!['artist'] ?? '';
      _yearController.text = widget.album!['release_year']?.toString() ?? '';
      _selectedFormatId = widget.album!['format_id'];
    }
    _loadFormats();
  }

  Future<void> _loadFormats() async {
    try {
      final response = await widget.apiService.getFormats();
      setState(() {
        _formats = response.data;
        _isLoadingFormats = false;
        
        // Ensure selected format ID is in the loaded list
        if (_selectedFormatId != null && !_formats.any((f) => f['id'] == _selectedFormatId)) {
          _selectedFormatId = null;
        }
      });
    } catch (e) {
      // Fallback formats if API is not fully configured yet
      setState(() {
        _formats = [
          {'id': 1, 'name': 'CD'},
          {'id': 2, 'name': 'Kaset'}
        ];
        _isLoadingFormats = false;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFormatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a format (CD or Kaset)')),
      );
      return;
    }

    final title = _titleController.text.trim();
    final artist = _artistController.text.trim();
    final releaseYear = int.parse(_yearController.text.trim());

    if (_isEditMode) {
      context.read<AlbumBloc>().add(
        UpdateAlbum(
          id: widget.album!['id'],
          formatId: _selectedFormatId!,
          title: title,
          artist: artist,
          releaseYear: releaseYear,
        ),
      );
    } else {
      context.read<AlbumBloc>().add(
        AddAlbum(
          formatId: _selectedFormatId!,
          title: title,
          artist: artist,
          releaseYear: releaseYear,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2F),
        title: Text(_isEditMode ? 'Edit Album' : 'Add Album to Catalog'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoadingFormats
          ? const Center(child: CircularProgressIndicator(color: Colors.amberAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditMode ? 'Modify album details' : 'Log a new physical format album',
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                    ),
                    const SizedBox(height: 24),
                    // Title Field
                    TextFormField(
                      controller: _titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Album Title',
                        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.amberAccent),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter the album title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Artist Field
                    TextFormField(
                      controller: _artistController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Artist / Band',
                        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.amberAccent),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter the artist name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Release Year Field
                    TextFormField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Release Year',
                        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.amberAccent),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter the release year';
                        }
                        final year = int.tryParse(value.trim());
                        if (year == null || year < 1900 || year > DateTime.now().year + 5) {
                          return 'Please enter a valid year';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Format Dropdown
                    DropdownButtonFormField<int>(
                      value: _selectedFormatId,
                      dropdownColor: const Color(0xFF1E1E2F),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Format Type',
                        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.amberAccent),
                        ),
                      ),
                      items: _formats.map((format) {
                        return DropdownMenuItem<int>(
                          value: format['id'],
                          child: Text(format['name'].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedFormatId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    // Action button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amberAccent,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _isEditMode ? 'Update Album' : 'Add Album',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _yearController.dispose();
    super.dispose();
  }
}
