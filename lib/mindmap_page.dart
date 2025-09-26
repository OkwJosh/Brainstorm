import 'dart:convert';
import 'dart:io';

import 'package:brainstorm/mindmap_file.dart';
import 'package:brainstorm/mindmap_widget.dart';
import 'package:brainstorm/node.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class MindmapPage extends StatefulWidget {
  const MindmapPage({super.key, this.mindMapFile});

  final MindMapFile? mindMapFile;

  @override
  State<MindmapPage> createState() => _MindmapPageState();
}

class _MindmapPageState extends State<MindmapPage> {
  final _titleController = TextEditingController();
  MindMapFile? _nmf;
  bool _hasUnsavedChanges = false; // Track edits
  late GlobalKey<MindmapWidgetState> _mindmapKey;

  @override
  void initState() {
    super.initState();
    _mindmapKey = GlobalKey<MindmapWidgetState>();
    
    _nmf = widget.mindMapFile ??
        MindMapFile(
          title: "",
          fileName: "mindmap_${DateTime.now().millisecondsSinceEpoch}.json",
          tree: Node(value: "Begin Here"),
        );
    
    // If this is a new mindmap (no existing file), mark as having changes
    if (widget.mindMapFile == null) {
      _hasUnsavedChanges = false; // New mindmap starts without changes
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Handle pop manually
      onPopInvoked: (didPop) async {
        if (!didPop) {
          if (await _onWillPop()) {
            if (mounted) {
              Navigator.of(context).pop(true); // Return true to indicate changes were made
            }
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.indigo,
          elevation: 4,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            tooltip: "Back",
            onPressed: () async {
              if (await _onWillPop()) {
                Navigator.of(context).pop(true); // Return true to indicate changes were made
              }
            },
          ),
          title: Text(
            _nmf?.title == "" ? "New Mindmap" : _nmf!.title!,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              letterSpacing: 1,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.save_alt, color: Colors.white, size: 26),
              tooltip: "Save Mindmap",
              onPressed: () {
                if (_nmf!.title!.trim().isEmpty) {
                  _displaySaveCancelDialog(context);
                } else {
                  _saveMap();
                  _showTemporaryMsg("Saved successfully!", context);
                }
              },
            ),
          ],
        ),
        body: MindmapWidget(
          key: _mindmapKey,
          initialTree: _nmf?.tree, // Pass the initial tree
          onChange: () {
            setState(() {
              _hasUnsavedChanges = true; // Mark changes
            });
          },
        ),
      ),
    );
  }

  /// Save map to local file
  void _saveMap() async {
    // Get the current tree state from the widget
    final currentTree = _mindmapKey.currentState?.tree ?? _nmf!.tree!;
    _nmf!.tree = currentTree;
    
    final s = json.encode(_nmf);
    await _writeFile(s);
    setState(() {
      _hasUnsavedChanges = false; // Reset change tracker
    });
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    final localFileName = '$path/${_nmf?.fileName}';
    return File(localFileName);
  }

  Future<File> _writeFile(String payload) async {
    final file = await _localFile;
    return file.writeAsString(payload);
  }

  /// Dialog for entering title before saving
  void _displaySaveCancelDialog(BuildContext context) {
    _titleController.text = _nmf?.title ?? "";

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            "Save Mindmap",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Please enter a title for your mindmap:"),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: "Enter title...",
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                autofocus: true,
              ),
            ],
          ),
          actionsPadding: EdgeInsets.only(right: 12, bottom: 8),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (_titleController.text.trim().isNotEmpty) {
                  setState(() {
                    _nmf!.title = _titleController.text.trim();
                  });
                  Navigator.of(context).pop();
                  _saveMap();
                  _showTemporaryMsg("Saved successfully!", context);
                }
              },
              child: Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// SnackBar for temporary feedback
  void _showTemporaryMsg(String message, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.indigo.shade600,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    );
  }

  /// Back button handler
  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true; // Exit if no unsaved changes

    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text("Unsaved Changes",
                style: TextStyle(fontWeight: FontWeight.bold)),
            content: Text("Do you want to save your changes before leaving?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false), // Cancel exit
                child: Text("Cancel", style: TextStyle(color: Colors.grey[700])),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true), // Exit without saving
                child: Text("Exit Without Saving", style: TextStyle(fontSize: 16,color: Colors.red,fontWeight: FontWeight.w500)),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop(false); // Close dialog first
                  if (_nmf!.title!.trim().isEmpty) {
                    _displaySaveCancelDialog(context); // Ask for title if empty
                  } else {
                    _saveMap();
                    _showTemporaryMsg("Saved successfully!", context);
                    // After saving, we can exit
                    await Future.delayed(Duration(milliseconds: 500));
                    if (mounted) {
                      Navigator.of(context).pop(true);
                    }
                  }
                },
                child: Text("Save & Exit", style: TextStyle(color: Colors.indigo)),
              ),
            ],
          ),
        ) ??
        false;
  }
}