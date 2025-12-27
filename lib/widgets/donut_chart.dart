import 'dart:math';
import 'package:flutter/material.dart';
import '../models/models.dart';

class DonutChartWidget extends StatelessWidget {
  final Map<String, double> data;
  final List<Category> categories;
  final double total;
  final String? selectedCategoryId;
  final Function(String?) onCategorySelected;

  const DonutChartWidget({
    super.key,
    required this.data,
    required this.categories,
    required this.total,
    this.selectedCategoryId,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    // ANIMASI UTAMA: Chart tumbuh dari 0 ke 100%
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutQuart, // Gerakan lambat di akhir (elegan)
      builder: (context, value, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final center = Offset(size.width / 2, size.height / 2);

            return GestureDetector(
              onTapUp: (details) {
                _handleTap(details, center, size.width / 2);
              },
              child: CustomPaint(
                size: size,
                painter: _DonutChartPainter(
                  data: data,
                  categories: categories,
                  total: total,
                  selectedCategoryId: selectedCategoryId,
                  animationValue: value, // Pass nilai animasi
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _handleTap(TapUpDetails details, Offset center, double radius) {
    final touchPosition = details.localPosition;
    final dx = touchPosition.dx - center.dx;
    final dy = touchPosition.dy - center.dy;

    final distance = sqrt(dx * dx + dy * dy);
    if (distance < radius * 0.45 || distance > radius) {
      onCategorySelected(null);
      return;
    }

    double touchAngle = atan2(dy, dx);
    touchAngle -= (-pi / 2); 
    if (touchAngle < 0) {
      touchAngle += 2 * pi;
    }

    double currentStartAngle = 0.0;
    String? foundCategoryId;

    // MUST sort by value descending to match painter drawing order!
    final sortedEntries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedEntries) {
      final amount = entry.value;
      final sweepAngle = (amount / total) * 2 * pi;
      
      if (touchAngle >= currentStartAngle && touchAngle < (currentStartAngle + sweepAngle)) {
        foundCategoryId = entry.key;
        break;
      }
      currentStartAngle += sweepAngle;
    }

    if (foundCategoryId != null) {
      if (selectedCategoryId == foundCategoryId) {
        onCategorySelected(null);
      } else {
        onCategorySelected(foundCategoryId);
      }
    }
  }
}

class _DonutChartPainter extends CustomPainter {
  final Map<String, double> data;
  final List<Category> categories;
  final double total;
  final String? selectedCategoryId;
  final double animationValue;

  _DonutChartPainter({
    required this.data, 
    required this.categories, 
    required this.total,
    this.selectedCategoryId,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    
    // Style yang lebih modern: Stroke lebih tebal, ujung rounded
    final strokeWidth = 18.0;
    final selectedStrokeWidth = 32.0; 

    // Background track (sangat tipis dan subtle)
    final bgPaint = Paint()
      ..color = Colors.grey.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    if (total == 0) return;

    double startAngle = -pi / 2;
    
    // Urutkan data agar animasi terlihat rapi berurutan
    final sortedEntries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedEntries) {
      final catId = entry.key;
      final amount = entry.value;
      
      final category = categories.firstWhere((c) => c.id == catId);
      // Terapkan animasi pada panjang arc
      final sweepAngle = ((amount / total) * 2 * pi) * animationValue;
      
      final isSelected = catId == selectedCategoryId;
      
      final sectionPaint = Paint()
        ..color = category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? selectedStrokeWidth : strokeWidth
        ..strokeCap = StrokeCap.round; // Ujung bulat agar terlihat organik

      // Shadow glow effect untuk item terpilih
      if (isSelected) {
        final shadowPaint = Paint()
          ..color = category.color.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = selectedStrokeWidth + 10
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        
         canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          sweepAngle,
          false,
          shadowPaint,
        );
      }

      // Beri sedikit jarak antar segmen agar tidak menempel kaku
      final gap = 0.05; // radian gap
      
      if (sweepAngle > gap) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle + (gap/2), 
          sweepAngle - gap,
          false,
          sectionPaint,
        );
      }

      startAngle += sweepAngle; // Gunakan sweepAngle asli untuk posisi start berikutnya? 
      // Tidak, harus konsisten. 
      // Logic animasi: Posisi start tetap, panjangnya yang tumbuh.
      // Logic rotasi: Semua berputar.
      // Di sini kita pakai logic: startAngle juga bergerak based on previous items full sweep
       startAngle += (gap - sweepAngle + ((amount / total) * 2 * pi)); // Koreksi posisi
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => true;
}