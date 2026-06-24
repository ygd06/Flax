import 'dart:io';
import 'package:flax/models/attachment_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/utils/cache_manager.dart';
import 'package:flax/utils/date_time_utils.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flax/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MediaGalleryScreen extends StatefulWidget {
  final List<String> mediaUrls;
  final int initialIndex;
  final String type;

  const MediaGalleryScreen({
    super.key,
    required this.mediaUrls,
    required this.type,
    required this.initialIndex,
  });

  @override
  State<MediaGalleryScreen> createState() => _MediaGalleryScreenState();
}

class _MediaGalleryScreenState extends State<MediaGalleryScreen> {
  late PageController _pageController;
  late int _currentIndex;
  bool _isImmersive = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  void _toggleImmersive() {
    setState(() {
      _isImmersive = !_isImmersive;
    });
    if (_isImmersive) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Pressable(
            onTap: _toggleImmersive,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.mediaUrls.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                return _MediaItemViewer(
                  mediaUrl: widget.mediaUrls[index],
                  type: widget.type,
                );
              },
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            top: _isImmersive ? -100 : 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 10, 16, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    "${_currentIndex + 1} / ${widget.mediaUrls.length}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaItemViewer extends StatelessWidget {
  final String mediaUrl;
  final String type;

  const _MediaItemViewer({required this.mediaUrl,required this.type});

  @override
  Widget build(BuildContext context) {

    if (type.contains('jpg') ||
        type.contains('jpeg') ||
        type.contains('png') ||
        type.contains('gif')) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: CachedNetworkImage(
          imageUrl: mediaUrl,
          fit: BoxFit.contain,
          placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator(color: Colors.white)),
          errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
        ),
      );
    } else if (type.contains('mp4') ||
        type.contains('mov') ||
        type.contains('video')) {
      return _VideoPlayerItem(url: mediaUrl);
    } else if (type.contains('pdf')) {
      return _PdfPlayerItem(url: mediaUrl);
    } else if (type.contains('mp3') || type.contains('audio')) {
      return _GenericFileItem(
          mediaUrl: mediaUrl,
          icon: Icons.audiotrack,
          color: Colors.blueAccent);
    } else {
      return _GenericFileItem(
          mediaUrl: mediaUrl,
          icon: Icons.insert_drive_file,
          color: Colors.orangeAccent);
    }
  }
}

class _VideoPlayerItem extends StatefulWidget {
  final String url;
  const _VideoPlayerItem({required this.url});

  @override
  State<_VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<_VideoPlayerItem> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    await _videoController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: false,
      looping: false,
      allowFullScreen: false,
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.white,
        handleColor: Colors.white,
        backgroundColor: Colors.grey.shade700,
        bufferedColor: Colors.grey.shade500,
      ),
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return Center(
      child: AspectRatio(
        aspectRatio: _videoController.value.aspectRatio,
        child: Chewie(controller: _chewieController!),
      ),
    );
  }
}

class VideoThumbnail extends StatefulWidget {
  final dynamic source;
  final BoxFit fit;

  const VideoThumbnail({
    super.key,
    required this.source,
    this.fit = BoxFit.contain,
  });

  @override
  State<VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<VideoThumbnail> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void didUpdateWidget(VideoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.source != oldWidget.source) {
      _disposeController();
      _initializePlayer();
    }
  }

  Future<void> _initializePlayer() async {
    try {
      if (widget.source is File) {
        _controller = VideoPlayerController.file(widget.source as File);
      } else {
        _controller = VideoPlayerController.networkUrl(Uri.parse(widget.source.toString()));
      }

      await _controller!.initialize();
      await _controller!.setVolume(0.0);
      await _controller!.seekTo(Duration.zero);

      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      debugPrint("Error loading thumbnail: $e");
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialized && _controller != null) {
      return SizedBox.expand(
        child: FittedBox(
          fit: widget.fit,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
      );
    }
    return const Center(
      child: CupertinoActivityIndicator(radius: 8, color: Colors.white),
    );
  }
}

class _GenericFileItem extends StatelessWidget {
  final String mediaUrl;
  final IconData icon;
  final Color color;

  const _GenericFileItem(
      {required this.mediaUrl, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 80, color: color),
          ),
          const SizedBox(height: 30),
          Text(
            "Preview not available",
            style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
          ),
          const SizedBox(height: 10),
          const Text(
            "Please download to view this file.",
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class SimpleVideoPlayer extends StatefulWidget {
  final String url;
  const SimpleVideoPlayer({super.key, required this.url});

  @override
  State<SimpleVideoPlayer> createState() => _SimpleVideoPlayerState();
}

class _SimpleVideoPlayerState extends State<SimpleVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    initializePlayer();
  }

  Future<void> initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: false,
        looping: false,
        aspectRatio: _videoPlayerController.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return const Center(
            child: Text("Error playing video", style: TextStyle(color: Colors.white)),
          );
        },
      );
      setState(() {});
    } catch (e) {
      setState(() => _isError = true);
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isError) {
      return const Center(child: Text("Could not load video.", style: TextStyle(color: Colors.white)));
    }
    return _chewieController != null && _videoPlayerController.value.isInitialized
        ? Chewie(controller: _chewieController!)
        : const Center(child: CircularProgressIndicator(color: Colors.white));
  }
}

class AttachmentGallerySheet extends StatefulWidget {
  final List<Attachment> attachments;
  final int initialIndex;

  const AttachmentGallerySheet({
    required this.attachments,
    required this.initialIndex,
  });

  @override
  State<AttachmentGallerySheet> createState() => _AttachmentGallerySheetState();
}

class _AttachmentGallerySheetState extends State<AttachmentGallerySheet> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Attachment file = widget.attachments[_currentIndex];

    final String url = file.url;
    final String ext = file.type.toLowerCase().replaceAll('.', '');

    final bool isImage = ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext);
    final bool isPdf = ext == 'pdf';
    final bool isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(ext);

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8)
                    ),
                    child: Icon(
                      isImage ? Icons.image : isPdf ? Icons.picture_as_pdf : isVideo ? Icons.play_circle : Icons.insert_drive_file,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            file.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis
                        ),
                        const SizedBox(height: 2),
                        Text(
                            "${(file.sizeBytes / 1024).toStringAsFixed(1)} KB • ${formatDate(file.uploadedAt)} • (${_currentIndex + 1}/${widget.attachments.length})",
                            style: const TextStyle(fontSize: 12, color: Colors.grey)
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.open_in_full_rounded),
                    onPressed: () {
                      if(isVideo) {
                        Navigator.pop(context);
                      }
                      Navigator.pushNamed(context, RoutePath.mediaGalleryScreen,arguments: {"attachments":widget.attachments,"initialIndex":_currentIndex});
                    },
                    tooltip: "Open In Full",
                  ),
                  IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context)
                  ),
                ],
              ),
            ),
            if (file.description.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  file.description,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
              ),
            const Divider(height: 1),
            Expanded(
              child: Container(
                color: Colors.black,
                width: double.infinity,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.attachments.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final currentItem = widget.attachments[index];
                    final currentExt = currentItem.type.toLowerCase().replaceAll('.', '');
                    final bool itemIsImage = ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(currentExt);
                    final bool itemIsPdf = currentExt == 'pdf';
                    final bool itemIsVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(currentExt);

                    if (itemIsImage) {
                      return InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 4.0,
                        child: CachedNetworkImage(
                            imageUrl: currentItem.url,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                            errorWidget: (context, url, error) => const Center(child: Text("Failed to load image", style: TextStyle(color: Colors.white))),
                            // cacheManager: CustomCacheManager.instance
                        ),
                      );
                    } else if (itemIsPdf) {
                      return PDFRemoteViewer(url: currentItem.url);
                    } else if (itemIsVideo) {
                      return SimpleVideoPlayer(url: currentItem.url);
                    } else {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.insert_drive_file, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text("Preview not available for this file type.", style: TextStyle(color: Colors.white70)),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => openWebPage(currentItem.url),
                              icon: const Icon(Icons.open_in_new),
                              label: const Text("Open Externally"),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                            )
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfPlayerItem extends StatefulWidget {
  final String url;
  const _PdfPlayerItem({required this.url});

  @override
  State<_PdfPlayerItem> createState() => _PdfPlayerItemState();
}

class _PdfPlayerItemState extends State<_PdfPlayerItem> {
  String? localPath;
  bool isLoading = true;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final response = await http.get(Uri.parse(widget.url));
      final bytes = response.bodyBytes;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.pdf');

      await file.writeAsBytes(bytes, flush: true);

      if (mounted) {
        setState(() {
          localPath = file.path;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isError = true;
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    if (isError || localPath == null) {
      return const Center(child: Icon(Icons.error_outline, color: Colors.red));
    }
    return PDFView(
      filePath: localPath,
      enableSwipe: true,
      swipeHorizontal: true,
      autoSpacing: false,
      pageFling: true,
      pageSnap: true,
      fitPolicy: FitPolicy.BOTH,
      preventLinkNavigation: false,
      backgroundColor: Colors.black,
    );
  }
}

void showAttachmentGallery(BuildContext context, List<Attachment> attachments, int initialIndex) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => AttachmentGallerySheet(
      attachments: attachments,
      initialIndex: initialIndex,
    ),
  );
}