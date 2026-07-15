import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/movie_controller.dart';

class UniversalPlayerView extends StatefulWidget {
  final StreamInfo stream;
  final String title;

  const UniversalPlayerView({
    super.key,
    required this.stream,
    required this.title,
  });

  @override
  State<UniversalPlayerView> createState() => _UniversalPlayerViewState();
}

class _UniversalPlayerViewState extends State<UniversalPlayerView> {
  // YouTube specific
  late YoutubePlayerController? _youtubeController;

  // Direct video player specific
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  // WebView specific
  WebViewController? _webViewController;
  bool _isWebViewLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.stream.type == StreamType.youtube) {
      _initYoutube();
    } else if (widget.stream.type == StreamType.archive) {
      _initDirectStream();
    } else if (widget.stream.type == StreamType.embed) {
      _initWebView();
    }
  }

  void _initYoutube() {
    _youtubeController = YoutubePlayerController.fromVideoId(
      videoId: widget.stream.url,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  Future<void> _initDirectStream() async {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.stream.url));
    await _videoPlayerController!.initialize();
    
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoPlayerController!.value.aspectRatio,
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.redAccent,
        handleColor: Colors.redAccent,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.white,
      ),
      placeholder: Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
      ),
    );
    setState(() {});
  }

  void _initWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setUserAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (progress > 80 && _isWebViewLoading) {
              setState(() => _isWebViewLoading = false);
            }
          },
          onPageStarted: (String url) => setState(() => _isWebViewLoading = true),
          onPageFinished: (String url) => setState(() => _isWebViewLoading = false),
          onWebResourceError: (WebResourceError error) {
             debugPrint("WebView Error: ${error.description}");
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.contains('vidsrc') || 
                request.url.contains('vidcloud') || 
                request.url.contains('rabbitstream') ||
                request.url.contains('api') ||
                request.isMainFrame) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.stream.url));
  }

  @override
  void dispose() {
    _youtubeController?.close();
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      body: Center(
        child: _buildPlayer(),
      ),
    );
  }

  String _getAppBarTitle() {
    switch (widget.stream.type) {
      case StreamType.youtube:
        return "Trailer: ${widget.title}";
      case StreamType.archive:
        return "Classic: ${widget.title}";
      case StreamType.embed:
        return "Streaming: ${widget.title}";
    }
  }

  Widget _buildPlayer() {
    switch (widget.stream.type) {
      case StreamType.youtube:
        return _buildYoutubePlayer();
      case StreamType.archive:
        return _buildDirectPlayer();
      case StreamType.embed:
        return _buildWebViewPlayer();
    }
  }

  Widget _buildYoutubePlayer() {
    // New non-deprecated way
    return YoutubePlayer(
      controller: _youtubeController!,
      aspectRatio: 16 / 9,
    );
  }

  Widget _buildDirectPlayer() {
    if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized) {
      return Chewie(controller: _chewieController!);
    } else {
      return const CircularProgressIndicator(color: Colors.redAccent);
    }
  }

  Widget _buildWebViewPlayer() {
    return Stack(
      children: [
        WebViewWidget(controller: _webViewController!),
        if (_isWebViewLoading)
          Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            ),
          ),
      ],
    );
  }
}
