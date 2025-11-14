import 'package:cinematicticket/Movie/CinemasShowtimes.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cinematicticket/apis/movies_api.dart';
import 'package:cinematicticket/entities/movies.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:flutter/services.dart'; // Thêm để sử dụng SystemChrome

class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  final int userId;
  final String token;

  const MovieDetailScreen({
    Key? key,
    required this.movieId,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  _MovieDetailScreenState createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late Future<Movies?> _futureMovie;
  final MoviesApi _moviesApi = MoviesApi();

  @override
  void initState() {
    super.initState();
    _futureMovie = _moviesApi.findById(widget.movieId);
  }

  // Hàm chuyển đổi phút thành giờ và phút
  String formatDuration(int? minutes) {
    if (minutes == null || minutes <= 0) return 'No duration';
    int hours = minutes ~/ 60; // Chia lấy nguyên để lấy số giờ
    int remainingMinutes = minutes % 60; // Lấy phần dư để tính số phút còn lại
    if (hours > 0 && remainingMinutes > 0) {
      return '$hours hr $remainingMinutes min';
    } else if (hours > 0) {
      return '$hours hr';
    } else {
      return '$remainingMinutes min';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Movie Information',
          style: TextStyle(
            fontFamily: 'OpenSans',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Movies?>(
        future: _futureMovie,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('No data available', style: TextStyle(fontSize: 16)));
          } else {
            final movie = snapshot.data!;
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMovieHeader(movie),
                  _buildMovieDetails(movie),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildMovieHeader(Movies movie) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
          child: Image.network(
            movie.photoUrl ?? '',
            width: double.infinity,
            height: 300,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 300,
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image, size: 100, color: Colors.grey),
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              movie.title ?? 'No title',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMovieDetails(Movies movie) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              Text(
                '${movie.rating ?? 0}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Release Date: ${movie.releaseDate != null ? DateFormat('dd/MM/yyyy').format(movie.releaseDate!) : 'No date'}',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Duration: ${formatDuration(movie.duration)}',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Genre: ${movie.genres?.map((g) => g.name ?? 'N/A').join(", ") ?? 'No information'}',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          Text(
            movie.description ?? 'No description',
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Directors',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple),
          ),
          const SizedBox(height: 8),
          movie.directors != null && movie.directors!.isNotEmpty
              ? SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: movie.directors!.length,
              itemBuilder: (context, index) {
                final director = movie.directors![index];
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: director.imageUrl != null
                            ? NetworkImage(director.imageUrl!)
                            : null,
                        child: director.imageUrl == null
                            ? const Icon(Icons.person, size: 40, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        director.name ?? 'N/A',
                        style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
              : const Text('No information', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 16),
          const Text(
            'Actors',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple),
          ),
          const SizedBox(height: 8),
          movie.actors != null && movie.actors!.isNotEmpty
              ? SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: movie.actors!.length,
              itemBuilder: (context, index) {
                final actor = movie.actors![index];
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: actor.imageUrl != null
                            ? NetworkImage(actor.imageUrl!)
                            : null,
                        child: actor.imageUrl == null
                            ? const Icon(Icons.person, size: 40, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        actor.name ?? 'N/A',
                        style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
              : const Text('No information', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton.icon(
                onPressed: () => showTrailerDialog(context, movie.trailer ?? '', movie.title ?? 'Trailer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                icon: const Icon(Icons.play_arrow, color: Colors.white),
                label: const Text('Watch Trailer', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
              if (movie.status == true)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CinemasShowtimes(
                          movieId: movie.movieId!,
                          showDate: DateTime.now(),
                          userId: widget.userId,
                          token: widget.token,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 5,
                  ),
                  icon: const Icon(Icons.local_movies, color: Colors.white),
                  label: const Text('Buy Tickets', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void showTrailerDialog(BuildContext context, String trailerUrl, String movieTitle) {
    final videoId = YoutubePlayer.convertUrlToId(trailerUrl);
    if (videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load trailer')),
      );
      return;
    }

    // Khóa màn hình ở chế độ dọc trước khi hiển thị dialog
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: YoutubePlayer(
                  controller: YoutubePlayerController(
                    initialVideoId: videoId,
                    flags: const YoutubePlayerFlags(
                      autoPlay: true,
                      mute: false,
                      disableDragSeek: false,
                      loop: false,
                      isLive: false,
                      forceHD: false,
                      enableCaption: true,
                    ),
                  ),
                  showVideoProgressIndicator: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Khôi phục lại cài đặt xoay mặc định sau khi đóng dialog
                    SystemChrome.setPreferredOrientations([
                      DeviceOrientation.portraitUp,
                      DeviceOrientation.portraitDown,
                      DeviceOrientation.landscapeLeft,
                      DeviceOrientation.landscapeRight,
                    ]);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Close', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      // Đảm bảo khôi phục cài đặt xoay khi dialog bị đóng bằng cách khác (như nút back)
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    });
  }
}