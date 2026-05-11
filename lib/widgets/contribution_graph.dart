import 'package:flutter/material.dart';

class ContributionGraph extends StatelessWidget {
  final List<int> contributions; // Mock data: list of counts for each day

  const ContributionGraph({super.key, required this.contributions});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contributions',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: CustomPaint(
            size: Size(contributions.length / 7 * 14, 7 * 14),
            painter: ContributionPainter(contributions),
          ),
        ),
      ],
    );
  }
}

class ContributionPainter extends CustomPainter {
  final List<int> contributions;

  ContributionPainter(this.contributions);

  @override
  void paint(Canvas canvas, Size size) {
    final double cellSize = 10.0;
    final double spacing = 2.0;
    final Paint paint = Paint();

    for (int i = 0; i < contributions.length; i++) {
      int x = i ~/ 7;
      int y = i % 7;

      paint.color = _getColor(contributions[i]);
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x * (cellSize + spacing),
            y * (cellSize + spacing),
            cellSize,
            cellSize,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  Color _getColor(int count) {
    if (count == 0) return const Color(0xFF161B22);
    if (count < 3) return const Color(0xFF0E4429);
    if (count < 6) return const Color(0xFF006D32);
    if (count < 9) return const Color(0xFF26A641);
    return const Color(0xFF39D353);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
