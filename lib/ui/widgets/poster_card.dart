import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PosterCard extends StatelessWidget {
  final int id;
  final String title;
  final String? posterPath;
  final VoidCallback? onTap;
  const PosterCard({super.key, required this.id, required this.title, this.posterPath, this.onTap});

  @override
  Widget build(BuildContext context) {
    final base = dotenv.env['TMDB_IMG_BASE'] ?? 'https://image.tmdb.org/t/p';
    final posterUrl = posterPath != null ? '$base/w342$posterPath' : null;

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2/3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: posterUrl == null
                  ? Container(color: Colors.grey.shade300, child: const Icon(Icons.movie))
                  : CachedNetworkImage(imageUrl: posterUrl, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
