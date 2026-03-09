import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import 'widgets/rating_bar.dart';

/// Detail page for a single service provider.
class ProviderDetailPage extends StatelessWidget {
  final String providerId;

  const ProviderDetailPage({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    // TODO: Load provider detail via BLoC
    return Scaffold(
      appBar: AppBar(title: const Text('Provider Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar + name header
            Row(
              children: [
                const CircleAvatar(radius: 36, child: Icon(Icons.person)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Provider Name',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      const RatingBarWidget(rating: 4.5),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Description
            Text(
              'About',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Provider description will be loaded here.',
            ),
            const SizedBox(height: 24),

            // Contact info
            Text(
              'Contact',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const ListTile(
              leading: Icon(Icons.phone),
              title: Text('+1 234 567 890'),
              contentPadding: EdgeInsets.zero,
            ),
            const Spacer(),

            // Book button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.goNamed(
                  RouteNames.bookingForm,
                  queryParameters: {'providerId': providerId},
                ),
                child: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
