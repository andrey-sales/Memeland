import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/gif.dart';
import '../state/gif_feed.dart';
import '../theme.dart';

class GifTile extends StatefulWidget {
  const GifTile({super.key, required this.gif});

  final Gif gif;

  @override
  State<GifTile> createState() => _GifTileState();
}

class _GifTileState extends State<GifTile> {
  @override
  void initState() {
    super.initState();
    context.read<GifFeed>().markSeen(widget.gif);
  }

  void _open() {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: InkWell(
          onTap: () => Navigator.pop(context),
          child: AspectRatio(
            aspectRatio: widget.gif.aspectRatio,
            child: _GifImage(
              url: widget.gif.fullUrl,
              title: widget.gif.title,
              placeholder: Image.network(
                widget.gif.previewUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Material(
        color: surface,
        child: InkWell(
          onTap: _open,
          child: AspectRatio(
            aspectRatio: widget.gif.aspectRatio,
            child: _GifImage(
              url: widget.gif.previewUrl,
              title: widget.gif.title,
            ),
          ),
        ),
      ),
    );
  }
}

class _GifImage extends StatelessWidget {
  const _GifImage({
    required this.url,
    required this.title,
    this.placeholder = const SizedBox.shrink(),
  });

  final String url;
  final String title;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: title,
      gaplessPlayback: true,
      frameBuilder: (_, child, frame, _) => frame == null ? placeholder : child,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.broken_image_outlined, color: Colors.white38),
      ),
    );
  }
}
