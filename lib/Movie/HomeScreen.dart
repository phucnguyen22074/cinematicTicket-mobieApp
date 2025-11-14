import 'package:cinematicticket/Movie/MovieDetailScreen.dart';
import 'package:cinematicticket/Movie/SearchResultsScreen.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cinematicticket/apis/movies_api.dart';
import 'package:cinematicticket/entities/genres.dart';
import 'package:cinematicticket/entities/movies.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final String token;

  const HomeScreen({
    Key? key,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MoviesApi _moviesApi = MoviesApi();
  List<Movies>? _nowShowingMovies;
  List<Movies>? _upcomingMovies;
  List<Genres>? _genres;
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = '';
  String _selectedGenre = 'All';

  @override
  void initState() {
    super.initState();
    _fetchMovies();
    _fetchGenres();
  }

  Future<void> _fetchGenres() async {
    try {
      final genres = await _moviesApi.findAllGenres();
      setState(() {
        _genres = genres;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading genres: $e")),
      );
    }
  }

  Future<void> _fetchMovies() async {
    try {
      final nowShowingMovies = await _moviesApi.findMovieStatusTrue();
      final upcomingMovies = await _moviesApi.findMovieStatusFalse();
      setState(() {
        _nowShowingMovies = nowShowingMovies;
        _upcomingMovies = upcomingMovies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading movies: $e")),
      );
    }
  }

  void _onSearchOrFilter() {
    if (_searchKeyword.trim().isNotEmpty || _selectedGenre != 'All') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchResultsScreen(
            keyword: _searchKeyword.trim(),
            genre: _selectedGenre == 'All' ? null : _selectedGenre,
            userId: widget.userId,
            token: widget.token,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "🎬 Book Movie Tickets",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onPressed: _genres == null || _genres!.isEmpty
                ? null
                : () => _showFilterDialog(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
          : RefreshIndicator(
        onRefresh: _fetchMovies,
        color: Colors.deepPurple,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search movies...",
                    prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchKeyword = '';
                        });
                      },
                    ),
                  ),
                  onSubmitted: (value) {
                    setState(() {
                      _searchKeyword = value.trim();
                      _onSearchOrFilter();
                    });
                  },
                ),
              ),
              if (_nowShowingMovies != null && _nowShowingMovies!.isNotEmpty)
                _buildSection("Now Showing", _nowShowingMovies!),
              if (_upcomingMovies != null && _upcomingMovies!.isNotEmpty)
                _buildSection("Upcoming", _upcomingMovies!),
              if ((_nowShowingMovies?.isEmpty ?? true) && (_upcomingMovies?.isEmpty ?? true))
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      "No movies available",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Movies> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
        ),
        CarouselSlider.builder(
          itemCount: movies.length,
          options: CarouselOptions(
            autoPlay: true,
            enlargeCenterPage: true,
            viewportFraction: 0.75,
            height: 360,
            initialPage: 0,
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
          ),
          itemBuilder: (context, index, realIndex) {
            return MovieCard(movie: movies[index], userId: widget.userId, token: widget.token);
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  void _showFilterDialog(BuildContext context) {
    final dynamicGenres = ['All', ...(_genres?.map((g) => g.name ?? '') ?? [])];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter by Genre'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: dynamicGenres.map((genre) {
                return RadioListTile<String>(
                  title: Text(genre),
                  value: genre,
                  groupValue: _selectedGenre,
                  onChanged: (value) {
                    setState(() {
                      _selectedGenre = value ?? 'All';
                      _onSearchOrFilter();
                      Navigator.pop(context);
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedGenre = 'All';
                  _onSearchOrFilter();
                  Navigator.pop(context);
                });
              },
              child: const Text('Clear Filter'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

class MovieCard extends StatelessWidget {
  final Movies movie;
  final int userId;
  final String token;

  const MovieCard({
    Key? key,
    required this.movie,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MovieDetailScreen(
            movieId: movie.movieId!,
            userId: userId,
            token: token,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    Image.network(
                      movie.photoUrl ?? '',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${movie.rating ?? 0}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        movie.title ?? "No title",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      if (movie.releaseDate != null)
                        Text(
                          "📅 ${DateFormat("dd/MM/yyyy").format(movie.releaseDate!)}",
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        "Genre: ${movie.genres?.map((g) => g.name ?? 'N/A').join(', ') ?? 'N/A'}",
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}