import 'package:flutter/material.dart';

/// Horizontal filter bar overlaid on the map.
class MapFilterBar extends StatelessWidget {
  const MapFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search providers…',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  isDense: true,
                ),
                onSubmitted: (query) {
                  // TODO: Dispatch filter event
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: 'Filters',
              onPressed: () {
                // TODO: Show filter bottom sheet
              },
            ),
          ],
        ),
      ),
    );
  }
}
