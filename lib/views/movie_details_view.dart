import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../controllers/movie_controller.dart';
import '../models/movie.dart';
import 'universal_player_view.dart';
import 'category_list_view.dart';

class MovieDetailsView extends StatefulWidget {
  final Movie movie;
  const MovieDetailsView({super.key, required this.movie});

  @override
  State<MovieDetailsView> createState() => _MovieDetailsViewState();
}

class _MovieDetailsViewState extends State<MovieDetailsView> {
  final controller = Get.find<MovieController>();
  bool _isDescriptionExpanded = false;

  @override
  void initState() {
    super.initState();
    if (widget.movie.isTv) {
      controller.fetchTVDetails(widget.movie.id);
    } else {
      controller.fetchMovieDetails(widget.movie.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildInfo(),
            if (widget.movie.isTv) _buildTVSelector(),
            _buildCast(),
            _buildPlayButton(),
            _buildDescription(),
            _buildActions(),
            _buildRelated(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: widget.movie.fullBackdropPath,
          width: double.infinity,
          height: 350,
          fit: BoxFit.cover,
        ),
        Positioned(
          top: 40,
          left: 20,
          child: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.movie.title,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text("4k Ultra", style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(widget.movie.releaseDate.split('-')[0], style: TextStyle(color: Colors.grey[400])),
              const SizedBox(width: 15),
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 5),
              Text("${widget.movie.voteAverage} Ratings", style: TextStyle(color: Colors.grey[400])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCast() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text("Cast", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 100,
          child: Obx(() {
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: controller.castList.length,
              itemBuilder: (context, index) {
                final actor = controller.castList[index];
                return Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 15),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFF1A191F),
                        backgroundImage: actor.profilePath.isNotEmpty
                            ? CachedNetworkImageProvider(actor.fullProfilePath)
                            : null,
                        child: actor.profilePath.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        actor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10, color: Colors.white70),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildTVSelector() {
    return Obx(() {
      if (controller.isTVDetailsLoading.value) {
        return const Center(child: CircularProgressIndicator(color: Colors.redAccent));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Season Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text("Season: ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: controller.selectedSeasonNumber.value,
                  dropdownColor: const Color(0xFF1A191F),
                  items: controller.seasons.map((s) {
                    return DropdownMenuItem(
                      value: s.seasonNumber,
                      child: Text("Season ${s.seasonNumber}", style: const TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      controller.fetchSeasonEpisodes(widget.movie.id, val);
                    }
                  },
                ),
              ],
            ),
          ),
          // Episode List
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: controller.episodes.length,
              itemBuilder: (context, index) {
                final ep = controller.episodes[index];
                return GestureDetector(
                  onTap: () => _playEpisode(ep.episodeNumber),
                  child: Container(
                    width: 150,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A191F),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Episode ${ep.episodeNumber}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(ep.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      );
    });
  }

  void _playEpisode(int episodeNumber) async {
    Get.dialog(const Center(child: CircularProgressIndicator(color: Colors.redAccent)), barrierDismissible: false);
    final streamInfo = await controller.getBestStream(
      widget.movie,
      season: controller.selectedSeasonNumber.value,
      episode: episodeNumber,
    );
    Get.back();
    if (streamInfo != null) {
      Get.to(() => UniversalPlayerView(stream: streamInfo, title: "${widget.movie.title} S${controller.selectedSeasonNumber.value}E$episodeNumber"));
    }
  }

  Widget _buildPlayButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ElevatedButton(
        onPressed: () async {
          if (widget.movie.isTv) {
            _playEpisode(1); // Play first episode of selected season by default
          } else {
            Get.dialog(const Center(child: CircularProgressIndicator(color: Colors.redAccent)), barrierDismissible: false);
            final streamInfo = await controller.getBestStream(widget.movie);
            Get.back();
            if (streamInfo != null) {
              Get.to(() => UniversalPlayerView(stream: streamInfo, title: widget.movie.title));
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(widget.movie.isTv ? "Watch Season ${controller.selectedSeasonNumber}" : "Play Free Now", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.movie.overview,
            maxLines: _isDescriptionExpanded ? null : 4,
            overflow: _isDescriptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[400], height: 1.5),
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () => setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
            child: Text(
              _isDescriptionExpanded ? "Read Less" : "Read More",
              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _actionItem(Icons.thumb_up_outlined, "Like", () {
            Get.snackbar("Liked", "Thank you for the feedback!");
          }),
          _actionItem(Icons.chat_bubble_outline, "Review", () {
             Get.snackbar("Coming Soon", "Reviews feature is on the roadmap!");
          }),
          Obx(() {
            bool isSaved = controller.isFavorite(widget.movie.id);
            return _actionItem(
              isSaved ? Icons.bookmark : Icons.bookmark_border,
              isSaved ? "Saved" : "Save",
              () => controller.toggleWatchlist(widget.movie),
              color: isSaved ? Colors.redAccent : Colors.grey,
            );
          }),
        ],
      ),
    );
  }

  Widget _actionItem(IconData icon, String label, VoidCallback onTap, {Color color = Colors.grey}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 5),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRelated() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Related", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Get.to(() => CategoryListView(title: "Related Content", movies: controller.popularMovies)),
                child: const Text("View All", style: TextStyle(color: Colors.grey, fontSize: 14)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.popularMovies.length,
            itemBuilder: (context, index) {
              final m = controller.popularMovies[index];
              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 15),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: m.fullPosterPath,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}
