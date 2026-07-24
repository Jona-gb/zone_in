import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../controllers/movie_controller.dart';
import '../models/movie.dart';
import 'movie_details_view.dart';
import 'category_list_view.dart';

class HomeView extends GetView<MovieController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.hasError.value && controller.trendingMovies.isEmpty) {
          return _buildErrorState();
        }
        return RefreshIndicator(
          onRefresh: () => controller.fetchAllMovies(),
          color: Colors.redAccent,
          backgroundColor: const Color(0xFF1A191F),
          child: Skeletonizer(
            enabled: controller.isLoading.value,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildBanner(),
                    _buildCategories(),
                    _buildGenreFilters(),
                    if (controller.history.isNotEmpty)
                      _buildSection("Continue Watching", controller.history),
                    _buildSection(
                      "Trending TV Series",
                      controller.isLoading.value
                          ? List.generate(5, (index) => Movie.mock(isTv: true))
                          : (controller.selectedCategory.value == "Movies" ? [] : controller.trendingTVSeries),
                    ),
                    _buildSection(
                      "Top Trending",
                      controller.isLoading.value
                          ? List.generate(5, (index) => Movie.mock())
                          : controller.filteredTrendingMovies,
                    ),
                    _buildSection(
                      "Most Popular",
                      controller.isLoading.value
                          ? List.generate(5, (index) => Movie.mock())
                          : controller.filteredPopularMovies,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_outlined, size: 80, color: Colors.grey[800]),
          const SizedBox(height: 20),
          const Text("No connection found", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("Check your internet and try again.", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => controller.fetchAllMovies(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
            ),
            child: const Text("Retry", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildGenreFilters() {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 10),
      child: Obx(() {
        final genres = controller.currentDisplayGenres;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: genres.length,
          itemBuilder: (context, index) {
            final genre = genres[index];
            bool isSelected = controller.selectedGenreId.value == genre.id;
            return GestureDetector(
              onTap: () => controller.setGenre(genre.id),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.redAccent : const Color(0xFF1A191F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? Colors.redAccent : Colors.grey[800]!),
                ),
                child: Text(
                  genre.name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hello", style: TextStyle(color: Colors.grey[400], fontSize: 16)),
              Obx(() => Text(controller.userName.value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A191F),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    if (controller.trendingMovies.isEmpty && !controller.isLoading.value) return const SizedBox();
    
    final movie = controller.trendingMovies.isNotEmpty 
      ? controller.trendingMovies[0] 
      : Movie.mock();

    return GestureDetector(
      onTap: () => Get.to(() => MovieDetailsView(movie: movie)),
      child: Container(
        height: 200,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          image: DecorationImage(
            image: movie.posterPath.isNotEmpty 
              ? CachedNetworkImageProvider(movie.fullBackdropPath)
              : const AssetImage('assets/placeholder.png') as ImageProvider,
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
            ),
          ),
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.all(20),
          child: Text(
            movie.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final categories = ["All", "Movies", "Drama", "TV Show", "Webseries"];
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemBuilder: (context, index) {
          return Obx(() {
            bool isSelected = categories[index] == controller.selectedCategory.value;
            return GestureDetector(
              onTap: () => controller.setCategory(categories[index]),
              child: Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Column(
                  children: [
                    Text(
                      categories[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (isSelected)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        height: 2,
                        width: 20,
                        color: Colors.redAccent,
                      )
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Movie> movies) {
    if (movies.isEmpty && !controller.isLoading.value) return const SizedBox();
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Get.to(() => CategoryListView(title: title, movies: movies)),
                child: Text("View All", style: TextStyle(color: Colors.grey[400], fontSize: 14)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return GestureDetector(
                onTap: () => Get.to(() => MovieDetailsView(movie: movie)),
                child: Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: movie.posterPath.isNotEmpty 
                          ? CachedNetworkImage(
                              imageUrl: movie.fullPosterPath,
                              height: 160,
                              width: 140,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(color: Colors.grey[900]),
                            )
                          : Container(height: 160, width: 140, color: Colors.grey[900]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
