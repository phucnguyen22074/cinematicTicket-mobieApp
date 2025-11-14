import 'package:cinematicticket/Movie/SeatSelectionScreen.dart';
import 'package:cinematicticket/apis/movies_api.dart';
import 'package:cinematicticket/entities/bookings.dart';
import 'package:cinematicticket/entities/movies.dart';
import 'package:cinematicticket/entities/showtime.dart';
import 'package:cinematicticket/entities/theater.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CinemasShowtimes extends StatefulWidget {
  final int movieId;
  final DateTime showDate;
  final int userId;
  final String token;

  const CinemasShowtimes({
    Key? key,
    required this.movieId,
    required this.showDate,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  _CinemasShowtimesState createState() => _CinemasShowtimesState();
}

class _CinemasShowtimesState extends State<CinemasShowtimes> {
  late Future<List<Theater>> _futureTheaters;
  late Future<Movies?> _futureMovie;
  final MoviesApi _moviesApi = MoviesApi();
  int? selectedShowtimeId;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.showDate;
    _futureTheaters = _moviesApi.getShowtimesByMovieAndDate(widget.movieId, _selectedDate!);
    _futureMovie = _moviesApi.findById(widget.movieId);
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
      _futureTheaters = _moviesApi.getShowtimesByMovieAndDate(widget.movieId, _selectedDate!);
      selectedShowtimeId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Movies?>(
      future: _futureMovie,
      builder: (context, movieSnapshot) {
        String movieTitle = "Movie Details";
        if (movieSnapshot.connectionState == ConnectionState.done && movieSnapshot.hasData) {
          movieTitle = movieSnapshot.data?.title ?? "Movie Details";
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              movieTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.deepPurple,
            elevation: 0,
            centerTitle: true,
          ),
          backgroundColor: Colors.grey[100],
          body: Column(
            children: [
              _buildDateSelector(),
              Expanded(
                child: FutureBuilder<List<Theater>>(
                  future: _futureTheaters,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No showtimes available.', style: TextStyle(fontSize: 16)));
                    } else {
                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: snapshot.data!.map((theater) => _buildTheaterCard(theater)).toList(),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(6, (index) {
          DateTime date = widget.showDate.add(Duration(days: index));
          bool isSelected = _selectedDate == date;

          return GestureDetector(
            onTap: () => _selectDate(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.deepPurple : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.deepPurple : Colors.deepPurple.withOpacity(0.3),
                  width: isSelected ? 2.0 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.2),
                    blurRadius: 5,
                    spreadRadius: 1,
                  ),
                ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('E').format(date).toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isSelected ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('dd').format(date),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isSelected ? Colors.white : Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTheaterCard(Theater theater) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (theater.brandImage != null && theater.brandImage!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    theater.brandImage!,
                    height: 60,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              theater.name ?? 'No theater name',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 6),
            Text(
              theater.address ?? 'No address',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: theater.screens?.expand((screen) => screen.showtimes ?? []).map(
                    (showtime) => _buildShowtimeChip(showtime),
              ).toList() ??
                  [],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowtimeChip(Showtime showtime) {
    final isSelected = selectedShowtimeId == showtime.showtimeId;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedShowtimeId = showtime.showtimeId;
        });
        _navigateToSeatSelection(showtime);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple : Colors.deepPurple.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.deepPurple.withOpacity(0.5)),
        ),
        child: Text(
          DateFormat('HH:mm').format(showtime.startTime!),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.deepPurple,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _navigateToSeatSelection(Showtime showtime) async {
    if (showtime.showtimeId == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SeatSelectionScreen(
          showtimeId: showtime.showtimeId!,
          movieId: widget.movieId,
          userId: widget.userId,
          token: widget.token,
        ),
      ),
    );

    if (result != null && result is Bookings) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking successful! Booking code: ${result.barcode}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}