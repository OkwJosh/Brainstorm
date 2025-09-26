import 'package:brainstorm/mindmap_painter.dart';
import 'package:brainstorm/node.dart';
import 'package:flutter/material.dart';

class MindmapWidget extends StatefulWidget {
  const MindmapWidget({super.key, this.onChange, this.initialTree});

  /// Callback to notify parent about any tree changes
  final VoidCallback? onChange;
  
  /// Initial tree data to load
  final Node? initialTree;

  @override
  State<MindmapWidget> createState() => MindmapWidgetState();
}

class MindmapWidgetState extends State<MindmapWidget> {
  late FocusNode _node;
  bool _focused = false;
  final _controller = TextEditingController();

  late Node tree;
  Node? _selectedNode;

  @override
  void initState() {
    super.initState();
    _node = FocusNode();
    _node.addListener(_handleFocusChange);

    // Use the provided tree or create a default one
    if (widget.initialTree != null) {
      tree = widget.initialTree!;
    } else {
      tree = Node(value: 'Begin Here');
      // Sample tree for testing (only if no initial tree provided)
      tree.children.addAll([
        Node(value: 'Child 1'),
        Node(value: 'Child 2'),
      ]);
      tree.children[0].children.add(Node(value: 'Grandchild 1'));
    }
  }

  void _handleFocusChange() {
    setState(() {
      _focused = _node.hasFocus;
    });
  }

  @override
  void dispose() {
    _node.dispose();
    _controller.dispose();
    super.dispose();
  }

  final _textStyle = TextStyle(fontSize: 20.0, color: Colors.black);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: handleOnTapUp,
          onTap: handleOnTap,
          onDoubleTapDown: handleOnDoubleTapDown,
          onDoubleTap: handleDoubleTap,
          onLongPressEnd: handleLongPressEnd,
          child: SizedBox.expand(
            child: CustomPaint(
              painter: MindMapPainter(tree),
            ),
          ),
        ),
        // Floating text editor
        Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: _focused ? _buildEditor() : SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  /// Floating editor with TextField + OK button
  Widget _buildEditor() {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: handleTextFieldInput,
              focusNode: _node,
              style: _textStyle,
              decoration: InputDecoration(
                hintText: "Edit node text...",
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            onPressed: () => handleTextFieldInput(_controller.text),
            child: Text("OK", style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void toggleEditMode(String s) {
    if (_focused) {
      _node.unfocus();
    } else {
      _controller.text = s;
      _node.requestFocus();
    }
    setState(() {
      _focused = !_focused;
    });
  }

  void handleLongPressEnd(LongPressEndDetails details) {
    deleteNode(tree, details.localPosition);
    widget.onChange?.call(); // Notify parent about change
    setState(() {});
  }

  void handleOnDoubleTapDown(TapDownDetails details) {
    _selectedNode = depthFirstSearch(tree, (Node n) {
      final inside = n.rect?.contains(details.localPosition) ?? false;
      return inside;
    });
    if (_selectedNode != null) {
      toggleEditMode(_selectedNode!.value);
    }
  }

  void handleDoubleTap() {}

  void handleOnTapUp(TapUpDetails details) {
    final n = depthFirstSearch(tree, (Node n) {
      final inside = n.rect?.contains(details.localPosition) ?? false;
      return inside;
    });

    if (n != null) {
      setState(() {
        n.children.add(Node(value: "New Node"));
      });
      widget.onChange?.call(); // Notify parent about change
    }
  }

  void handleOnTap() {}

  void handleTextFieldInput(String value) {
    if (_selectedNode != null) {
      setState(() {
        _selectedNode!.value = value.trim().isEmpty ? "Untitled" : value.trim();
        _selectedNode = null;
      });
      widget.onChange?.call(); // Notify parent about change
    }
    toggleEditMode("");
  }

  Node? depthFirstSearch(Node root, bool Function(Node) predicate) {
    if (predicate(root)) return root;

    for (Node child in root.children) {
      Node? result = depthFirstSearch(child, predicate);
      if (result != null) return result;
    }
    return null;
  }

  void deleteNode(Node node, Offset pos) {
    node.children.removeWhere((child) {
      if (child.rect?.contains(pos) ?? false) {
        return true;
      } else {
        deleteNode(child, pos);
        return false;
      }
    });
  }
}