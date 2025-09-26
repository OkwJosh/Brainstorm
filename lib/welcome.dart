import 'dart:convert';
import 'dart:io';

import 'package:brainstorm/mindmap_file.dart';
import 'package:brainstorm/mindmap_page.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

// Global text styles
final tsh1 = TextStyle(
  fontSize: 40,
  fontWeight: FontWeight.bold,
  letterSpacing: 1.5,
  color: Colors.white,
);

final tsh2 = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w500,
  color: Colors.white70,
);

final tsListTile = TextStyle(
  fontSize: 20.0,
  fontWeight: FontWeight.w500,
  color: Colors.black87,
);

class _WelcomePageState extends State<WelcomePage> {
  var mindmapFiles = <MindMapFile>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMindMapFiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade700, Colors.blue.shade400],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SizedBox(
            width: 420,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 80),
                Text("BrainStorm", style: tsh1, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text("Open or Create", style: tsh2),
                const SizedBox(height: 40),
                _buildButton(context),
                const SizedBox(height: 30),
                Expanded(
                  child: _isLoading 
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : _buildListView(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Button for creating new mindmap
  Widget _buildButton(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MindmapPage()),
          );
          
          // Refresh the list if changes were made
          if (result == true) {
            _loadMindMapFiles();
          }
        },
        leading: Icon(Icons.account_tree_outlined, size: 40, color: Colors.blue),
        title: Text("Create a New Mindmap", style: tsListTile),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
      ),
    );
  }

  /// List of existing mindmaps
  Widget _buildListView(BuildContext context) {
    if (mindmapFiles.isEmpty) {
      return Center(
        child: Text(
          "No mindmaps found.\nCreate one to get started!",
          style: TextStyle(color: Colors.white70, fontSize: 18),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(8.0),
      children: _buildListTiles(context),
    );
  }

  List<Widget> _buildListTiles(BuildContext context) {
    return mindmapFiles.map((item) => _buildListTile(item)).toList();
  }

  Widget _buildListTile(MindMapFile item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        title: Text(item.title ?? "Untitled Mindmap", style: tsListTile),
        leading: Icon(Icons.notes, color: Colors.indigo.shade400, size: 35),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MindmapPage(mindMapFile: item),
            ),
          );
          
          // Refresh the list if changes were made
          if (result == true) {
            _loadMindMapFiles();
          }
        },
      ),
    );
  }

  /// File handling
  Future<MindMapFile?> loadMindMapFile(String fPath) async {
    final file = File(fPath);
    try {
      String contents = await file.readAsString();
      final fJson = json.decode(contents);
      return MindMapFile.fromJson(fJson);
    } catch (e) {
      print('Error loading mindmap file: $e');
      return null;
    }
  }

  void _loadMindMapFiles() async {
    setState(() {
      _isLoading = true;
      mindmapFiles.clear();
    });
    
    try {
      final d = await getApplicationDocumentsDirectory();
      final List<FileSystemEntity> entities = await d.list(recursive: false, followLinks: false).toList();
      
      for (final entity in entities) {
        if (entity.path.endsWith(".json")) {
          final mindMapFile = await loadMindMapFile(entity.path);
          if (mindMapFile != null) {
            setState(() {
              mindmapFiles.add(mindMapFile);
            });
          }
        }
      }
    } catch (e) {
      print('Error loading mindmap files: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}