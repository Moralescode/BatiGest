import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;

class DocumentsScreen extends StatefulWidget {
  final Property property;

  const DocumentsScreen({super.key, required this.property});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  List<Map<String, dynamic>> _documents = [];
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Dans une vraie application, ces documents viendraient de la base de données
      // Pour l'instant, nous allons créer des documents fictifs
      await Future.delayed(const Duration(seconds: 1)); // Simuler le chargement
      
      final fakeDocuments = [
        {
          'id': '1',
          'name': 'Contrat de bail.pdf',
          'type': 'pdf',
          'size': '2.4 MB',
          'uploaded_at': DateTime.now().subtract(const Duration(days: 10)),
          'url': 'https://example.com/document1.pdf',
        },
        {
          'id': '2',
          'name': 'Plan de la propriété.jpg',
          'type': 'image',
          'size': '1.1 MB',
          'uploaded_at': DateTime.now().subtract(const Duration(days: 5)),
          'url': 'https://example.com/document2.jpg',
        },
        {
          'id': '3',
          'name': 'Certificat de conformité.pdf',
          'type': 'pdf',
          'size': '3.7 MB',
          'uploaded_at': DateTime.now().subtract(const Duration(days: 2)),
          'url': 'https://example.com/document3.pdf',
        },
      ];

      setState(() {
        _documents = fakeDocuments;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des documents: $e')),
        );
      }
    }
  }

  Future<void> _pickAndUploadDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _isUploading = true;
        });

        // Simuler l'upload
        await Future.delayed(const Duration(seconds: 2));

        // Créer un document fictif
        final newDocument = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': result.files.single.name,
          'type': result.files.single.extension ?? 'file',
          'size': '${(result.files.single.size / 1024 / 1024).toStringAsFixed(1)} MB',
          'uploaded_at': DateTime.now(),
          'url': 'https://example.com/${result.files.single.name}',
        };

        setState(() {
          _documents.add(newDocument);
          _isUploading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document téléchargé avec succès')),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du téléchargement: $e')),
        );
      }
    }
  }

  Future<void> _downloadDocument(Map<String, dynamic> document) async {
    final url = Uri.parse(document['url']);
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le document')),
        );
      }
    }
  }

  Future<void> _deleteDocument(Map<String, dynamic> document) async {
    try {
      // Simuler la suppression
      await Future.delayed(const Duration(milliseconds: 500));
      
      setState(() {
        _documents.removeWhere((doc) => doc['id'] == document['id']);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document supprimé avec succès')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Documents - ${widget.property.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDocuments,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_documents.length} document${_documents.length != 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _pickAndUploadDocument,
                  icon: _isUploading 
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_file),
                  label: const Text('Ajouter'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _documents.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.description,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Aucun document',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Appuyez sur "Ajouter" pour télécharger un document',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadDocuments,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _documents.length,
                          itemBuilder: (context, index) {
                            final document = _documents[index];
                            return _buildDocumentItem(document);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(Map<String, dynamic> document) {
    IconData icon;
    Color iconColor;
    
    switch (document['type']) {
      case 'pdf':
        icon = Icons.picture_as_pdf;
        iconColor = Colors.red;
        break;
      case 'image':
      case 'jpg':
      case 'jpeg':
      case 'png':
        icon = Icons.image;
        iconColor = Colors.blue;
        break;
      case 'doc':
      case 'docx':
        icon = Icons.description;
        iconColor = Colors.blue;
        break;
      default:
        icon = Icons.insert_drive_file;
        iconColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 30),
        title: Text(document['name']),
        subtitle: Text('${document['size']} • ${_formatDate(document['uploaded_at'])}'),
        trailing: PopupMenuButton<String>(
          onSelected: (String action) {
            switch (action) {
              case 'download':
                _downloadDocument(document);
                break;
              case 'delete':
                _confirmDeleteDocument(document);
                break;
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'download',
              child: Text('Télécharger'),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Text('Supprimer'),
            ),
          ],
        ),
        onTap: () => _downloadDocument(document),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return timeago.format(date, locale: 'fr');
  }

  Future<void> _confirmDeleteDocument(Map<String, dynamic> document) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le document'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${document['name']}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      _deleteDocument(document);
    }
  }
}