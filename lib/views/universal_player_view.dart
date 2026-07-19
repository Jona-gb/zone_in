import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import '../controllers/movie_controller.dart';
import '../widgets/player_gestures.dart';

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
  String _loadingStatus = "Connecting to fastest server...";
  late String _currentUrl;
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.stream.url;
    _initializePlayer();
  }

  void _initializePlayer() {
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
      videoId: _currentUrl,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false, // Unmuted by default
      ),
    );
  }

  Future<void> _initDirectStream() async {
    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(_currentUrl),
      videoPlayerOptions: VideoPlayerOptions(allowBackgroundPlayback: false),
    );
    
    await _videoPlayerController!.initialize();
    _videoPlayerController!.setVolume(1.0); // Ensure volume is up
    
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
    // Platform-specific configuration to allow unmuted autoplay
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _webViewController = WebViewController.fromPlatformCreationParams(params);

    if (_webViewController!.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (_webViewController!.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _webViewController!
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setUserAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (progress < 40) {
              setState(() => _loadingStatus = "Optimizing quality...");
            } else if (progress < 80) {
              setState(() => _loadingStatus = "Blocking redirects...");
            } else {
              setState(() => _loadingStatus = "Starting playback...");
            }
            if (progress > 90 && _isWebViewLoading) {
              setState(() => _isWebViewLoading = false);
            }
          },
          onPageStarted: (String url) {
            setState(() {
              _isWebViewLoading = true;
              _loadingStatus = "Securely loading player...";
            });
            _injectAntiRedirectAndUnmuteJS();
          },
          onPageFinished: (String url) {
            setState(() => _isWebViewLoading = false);
            _injectAntiRedirectAndUnmuteJS();
          },
          onWebResourceError: (WebResourceError error) {
             debugPrint("WebView Error: ${error.description}");
          },
          onNavigationRequest: (NavigationRequest request) {
            final allowedDomains = ['vidsrc', 'vidcloud', 'rabbitstream', '2embed', 'api', 'manifest', 'm3u8', 'google', 'gstatic'];
            bool isAllowed = allowedDomains.any((domain) => request.url.contains(domain));
            final adKeywords = ['pop', 'ads', 'click', 'track', 'analytic', 'doubleclick', 'banner', 'redirect'];
            bool isAd = adKeywords.any((keyword) => request.url.toLowerCase().contains(keyword));

            if (request.isMainFrame && isAllowed && !isAd) {
              return NavigationDecision.navigate;
            }
            if (!request.isMainFrame && isAllowed) {
              return NavigationDecision.navigate;
            }
            debugPrint("🛑 Blocked Redirection/Ad: ${request.url}");
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(_currentUrl));
  }

  void _injectAntiRedirectAndUnmuteJS() {
    const script = """
      (function() {
        // Anti-redirect logic
        window.open = function() { console.log('Blocked window.open'); return null; };
        window.onbeforeunload = null;
        
        // Unmute and Volume Control Logic
        function unmuteAndMaxVolume() {
          const videos = document.querySelectorAll("video");
          videos.forEach(v => {
            v.muted = false;
            v.volume = 1.0;
            if (v.paused) v.play().catch(e => console.log('Autoplay blocked:', e));
          });
          console.log('Unmuted ' + videos.length + ' videos');
        }

        // Run immediately and also on first interaction
        unmuteAndMaxVolume();
        window.addEventListener("click", unmuteAndMaxVolume, {once: true});
        window.addEventListener("touchstart", unmuteAndMaxVolume, {once: true});
        
        console.log('Anti-redirect & Unmute script injected');
      })();
    """;
    _webViewController?.runJavaScript(script);
  }

  void _switchServer(String newUrl) {
    setState(() {
      _currentUrl = newUrl;
      _isWebViewLoading = true;
      _loadingStatus = "Switching to server...";
    });
    
    if (widget.stream.type == StreamType.embed) {
      _webViewController?.loadRequest(Uri.parse(newUrl));
    } else {
      _disposeCurrentPlayer();
      _initializePlayer();
    }
  }

  void _disposeCurrentPlayer() {
    _youtubeController?.close();
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _youtubeController = null;
    _videoPlayerController = null;
    _chewieController = null;
  }

  @override
  void dispose() {
    _disposeCurrentPlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: false,
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(color: Colors.white, fontSize: 12),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(_isLocked ? Icons.lock : Icons.lock_open, color: _isLocked ? Colors.redAccent : Colors.white70),
            onPressed: () => setState(() => _isLocked = !_isLocked),
          ),
          IconButton(
            icon: const Icon(Icons.screen_rotation, color: Colors.white70),
            onPressed: _toggleOrientation,
          ),
          if (widget.stream.alternativeServers != null && widget.stream.alternativeServers!.length > 1)
            _buildServerSwitcher(),
        ],
      ),
      body: Center(
        child: _buildPlayer(),
      ),
    );
  }

  void _toggleOrientation() {
    // Force orientation change
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    if (isLandscape) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    }
  }

  Widget _buildServerSwitcher() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.dns_outlined, color: Colors.redAccent),
      tooltip: "Switch Server",
      color: const Color(0xFF1A191F),
      onSelected: _switchServer,
      itemBuilder: (context) {
        return List.generate(widget.stream.alternativeServers!.length, (index) {
          final url = widget.stream.alternativeServers![index];
          final isSelected = url == _currentUrl;
          return PopupMenuItem(
            value: url,
            child: Text(
              "Server ${index + 1} ${isSelected ? '(Current)' : ''}",
              style: TextStyle(
                color: isSelected ? Colors.redAccent : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        });
      },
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
    Widget player;
    switch (widget.stream.type) {
      case StreamType.youtube:
        player = _buildYoutubePlayer();
        break;
      case StreamType.archive:
        player = _buildDirectPlayer();
        break;
      case StreamType.embed:
        player = _buildWebViewPlayer();
        break;
      default:
        player = const SizedBox();
    }

    if (widget.stream.type != StreamType.embed) {
      if (widget.stream.type == StreamType.youtube) {
        return StreamBuilder<YoutubeVideoState>(
          stream: _youtubeController!.videoStateStream,
          initialData: const YoutubeVideoState(),
          builder: (context, snapshot) {
            final position = snapshot.data?.position ?? Duration.zero;
            final duration = _youtubeController!.value.metaData.duration;
            return PlayerGestures(
              isLocked: _isLocked,
              currentPosition: position,
              totalDuration: duration,
              onSeek: (pos) {
                _youtubeController?.seekTo(seconds: pos.inSeconds.toDouble());
              },
              child: player,
            );
          },
        );
      } else {
        return PlayerGestures(
          isLocked: _isLocked,
          currentPosition: _videoPlayerController?.value.position ?? Duration.zero,
          totalDuration: _videoPlayerController?.value.duration ?? Duration.zero,
          onSeek: (pos) {
            _videoPlayerController?.seekTo(pos);
          },
          child: player,
        );
      }
    } else {
      return PlayerGestures(
        isLocked: _isLocked,
        currentPosition: Duration.zero,
        totalDuration: Duration.zero,
        onSeek: (_) {},
        child: player,
      );
    }
  }

  Widget _buildYoutubePlayer() {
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
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.redAccent),
                  const SizedBox(height: 20),
                  Text(
                    _loadingStatus,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
