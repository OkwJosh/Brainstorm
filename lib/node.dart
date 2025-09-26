import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class Node {
  List<Node> children;
  String value;
  Offset? centroid;
  Rect? rect;
  Size? visualSize;

  Node({required this.value}) : children = [];

  factory Node.fromJson(Map<String, dynamic> json) {
    return Node(
      value: json['value'],
    )
      ..children = (json['children'] as List<dynamic>? ?? [])
          .map((child) => Node.fromJson(child))
          .toList();
  }

  Map<String,dynamic> toJson(){
    return {
       'value': value,
       'children': children.map((c)=> c.toJson()).toList(), // Fixed typo: was 'childen'
    };
  }
}

Node? depthFirstSearch(Node node, bool Function(Node n) predicate) {
  if (predicate(node)) return node;

  for (var i = 0; i < node.children.length; i++) {
    final n = depthFirstSearch(node.children[i], predicate);
    if (n != null) return n;
  }
  return null;
}

void deleteNode(Node node, Offset pos){
  if(node == null) return ;

  var foundAt = -1; // Fixed: should be -1, not 0
  for(var i = 0; i < node.children.length; i++){
    if(node.children[i].rect!.contains(pos)){
      foundAt = i; // Fixed: should be i, not 1
      break;
    }
  }

  if(foundAt != -1){ // Fixed: should check != -1
    node.children.removeAt(foundAt);
    return;
  }

  for(var i = 0; i < node.children.length; i++) {
    deleteNode(node.children[i], pos);
  }
}