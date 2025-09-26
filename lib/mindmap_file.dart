import 'package:brainstorm/node.dart';

class MindMapFile{
  String? fileName;
  String? title;
  String? screenShot;
  Node? tree;

  
  MindMapFile({required this.fileName,this.title,this.screenShot,required this.tree});

 MindMapFile.fromJson(Map<String,dynamic> json){
      fileName = json['fileName'];
      title = json['title'];
      screenShot =  json['screenShot'];
     final t = json['tree'];
     if(t != null){
      tree = Node.fromJson(t);
     }
  }

  Map<String,dynamic> toJson(){
    return {
      'fileName': fileName,
      'title' : title,
      'screenshot' : screenShot,
      'tree' : tree?.toJson(),
    };
  }
}