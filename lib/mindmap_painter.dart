import 'package:brainstorm/node.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class MindMapPainter extends CustomPainter {
  MindMapPainter(this.tree);

  final Node tree;

  final rectPaint = Paint()..style = PaintingStyle.fill;
  
  final double CellW = 140.0;
  final double CellH = 50.0;

  /// Node fill with gradient
  final Paint cellPaintFill = Paint()..style = PaintingStyle.fill;

  /// Node border
  final Paint cellPaintBorder = Paint()
    ..color = Colors.blueGrey.shade600
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  /// Text style
  final textStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: Colors.blueGrey,
    shadows: [
      Shadow(offset: Offset(1, 1), blurRadius: 2, color: Colors.black26),
    ],
  );

  final double padding = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    drawBackground(canvas, size);
    drawCells(canvas, size);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;

  void drawCells(Canvas canvas, Size size) {
    final center = Offset(padding + CellW / 2.0, size.height / 2.0);
    measureCell(tree);
    drawCell(canvas, center, tree);
  }

  void drawCell(Canvas canvas, Offset center, Node? node) {
    if (node == null) return;

    final rect = Rect.fromCenter(center: center, width: CellW, height: CellH);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(12));

    // Node shadow
    canvas.drawRRect(
      rrect.shift(const Offset(4, 4)),
      Paint()
        ..color = Colors.black.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Gradient fill
    cellPaintFill.shader = LinearGradient(
      colors: [Colors.white, Colors.blue.shade50],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(rect);

    // Node fill & border
    canvas.drawRRect(rrect, cellPaintFill);
    canvas.drawRRect(rrect, cellPaintBorder);

    node.centroid = center;
    node.rect = rect;

    drawTextCentered(canvas, center, node.value, textStyle, rect.width);

    // Draw children
    final totalHeight = node.visualSize?.height ?? 0;
    final distance = CellW + 60.0; // spacing
    var currentY = center.dy - totalHeight / 2.0;
    
    for (var n in node.children) {
      final sz = n.visualSize;
      if (sz != null) {
        final childCenter = Offset(center.dx + distance, currentY + sz.height / 2.0);
        
        // Draw curved connection
        drawConnection(canvas, Offset(center.dx + CellW / 2.0, center.dy), 
                               Offset(childCenter.dx - CellW / 2.0, childCenter.dy));

        drawCell(canvas, childCenter, n);
        currentY += sz.height + padding;
      }
    }
  }

  void drawConnection(Canvas canvas, Offset parent, Offset child) {
    final path = Path();
    final midX = (parent.dx + child.dx) / 2;

    path.moveTo(parent.dx, parent.dy);
    path.cubicTo(
      midX, parent.dy,
      midX, child.dy,
      child.dx, child.dy,
    );

    final paint = Paint()
      ..color = Colors.blueGrey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(path, paint);
  }

  Size measureCell(Node? node) {
    if (node == null) return const Size(0, 0);

    var maxChildWidth = 0.0;
    var totalHeight = 0.0;

    for (var n in node.children) {
      final sz = measureCell(n);
      maxChildWidth = math.max(maxChildWidth, sz.width);
      totalHeight += sz.height;
    }
    
    if (node.children.isNotEmpty) {
      totalHeight += (node.children.length - 1) * padding;
    }
    
    final height = math.max(totalHeight, CellH);
    final width = node.children.isEmpty ? CellW : CellW + 60.0 + maxChildWidth;
    
    node.visualSize = Size(width, height);
    return node.visualSize!;
  }

  TextPainter measureText(String s, TextStyle style, double maxWidth) {
    final span = TextSpan(text: s, style: style);
    final tp = TextPainter(
      text: span,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    tp.layout(minWidth: 0, maxWidth: maxWidth);
    return tp;
  }

  void paintText(Canvas canvas, TextPainter tp, Offset position) {
    final centeredPosition = Offset(
      position.dx - tp.width / 2,
      position.dy - tp.height / 2,
    );
    tp.paint(canvas, centeredPosition);
  }

  void drawTextCentered(Canvas canvas, Offset position, String text, TextStyle style, double maxWidth) {
    final tp = measureText(text, style, maxWidth);
    paintText(canvas, tp, position);
  }

  void drawBackground(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(0, 0, size.width, size.height);

    rectPaint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Colors.white,Colors.white],
    ).createShader(rect);

    canvas.drawRect(rect, rectPaint);

    // Radial glow in the background
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withOpacity(0.08), Colors.transparent],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: size.width / 1.2,
        ),
      );

    canvas.drawRect(rect, glowPaint);
  }
}
