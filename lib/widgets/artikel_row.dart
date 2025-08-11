import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ArticleRow extends StatelessWidget {
  final String leftImage;
  final String leftTitle;
  final String leftDesc;
  final String rightImage;
  final String rightTitle;
  final String rightDesc;
  final VoidCallback? leftOnTap;
  final VoidCallback? rightOnTap;

  const ArticleRow({
    super.key,
    required this.leftImage,
    required this.leftTitle,
    required this.leftDesc,
    required this.rightImage,
    required this.rightTitle,
    required this.rightDesc,
    this.leftOnTap,
    this.rightOnTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildArticleItem(leftImage, leftTitle, leftDesc, leftOnTap),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildArticleItem(rightImage, rightTitle, rightDesc, rightOnTap),
        ),
      ],
    );
  }

  Widget _buildArticleItem(String imagePath, String title, String description, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              imagePath,
              width: double.infinity,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.kanit(
              fontSize: 12,
              color: Colors.black.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: GoogleFonts.kanit(
              fontSize: 14,
              height: 1.3,
              color: Colors.black,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}