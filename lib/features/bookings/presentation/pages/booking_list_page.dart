import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';
import 'widgets/booking_card.dart';

class BookingListPage extends StatefulWidget {
  const BookingListPage({super.key});

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(const BookingsFetchRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          if (state is BookingLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is BookingError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context
                        .read<BookingBloc>()
                        .add(const BookingsFetchRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is BookingsLoaded) {
            if (state.bookings.isEmpty) {
              return const Center(child: Text('No bookings yet.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.bookings.length,
              itemBuilder: (context, index) {
                return BookingCard(booking: state.bookings[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
