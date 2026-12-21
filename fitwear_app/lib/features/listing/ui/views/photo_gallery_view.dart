import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:material_ui/material_ui.dart';

/// S23: full-screen photos with pinch to zoom.
class PhotoGalleryView extends StatefulWidget {
  const PhotoGalleryView({required this.photos, super.key, this.initialIndex = 0});

  final List<ItemPhoto> photos;
  final int initialIndex;

  @override
  State<PhotoGalleryView> createState() => _PhotoGalleryViewState();
}

class _PhotoGalleryViewState extends State<PhotoGalleryView> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(context.l10n.photoPosition(_index + 1, widget.photos.length)),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.photos.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) => InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: NetworkPhoto(url: widget.photos[index].largeUrl, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
