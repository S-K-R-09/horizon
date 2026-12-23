
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final controller = TextEditingController();
  final service = WeatherService();

  Future<List<City>>? results;
  bool isSearching = false;

  Future<void> search() async {
    final query = controller.text.trim();

    if (query.isEmpty || isSearching) {
      return;
    }

    FocusScope.of(context).unfocus();

    final future = service.searchCities(query);

    setState(() {
      isSearching = true;
      results = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error.
    } finally {
      if (mounted) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search city'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              autofocus: false,
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => search(),
              decoration: InputDecoration(
                hintText: 'City name, e.g. Bengaluru',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: isSearching ? null : search,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: results == null
                  ? const Center(
                      child: Text(
                        'Enter a city to look up its weather.',
                      ),
                    )
                  : FutureBuilder<List<City>>(
                      future: results,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  snapshot.error
                                      .toString()
                                      .replaceFirst('Exception: ', ''),
                                  textAlign: TextAlign.center,
                                ),
                                TextButton(
                                  onPressed:
                                      isSearching ? null : search,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          );
                        }

                        final cities = snapshot.data ?? [];

                        if (cities.isEmpty) {
                          return const Center(
                            child: Text('No matching cities.'),
                          );
                        }

                        return ListView.builder(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: cities.length,
                          itemBuilder: (context, i) {
                            final city = cities[i];

                            return ListTile(
                              leading: const Icon(
                                Icons.location_on_outlined,
                                color: primaryBlue,
                              ),
                              title: Text(city.name),
                              subtitle: Text(city.label),
                              onTap: () {
                                Navigator.pop(context, city);
                              },
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
