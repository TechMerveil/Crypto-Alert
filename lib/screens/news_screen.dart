import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/news_provider.dart';
import '../widgets/error_message.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelles Crypto')),
      body: RefreshIndicator(
        onRefresh: () => context.read<NewsProvider>().fetchNews(),
        child: Consumer<NewsProvider>(
          builder: (context, newsProvider, child) {
            if (newsProvider.isLoading && newsProvider.news.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (newsProvider.error.isNotEmpty && newsProvider.news.isEmpty) {
              return ErrorMessage(
                message: newsProvider.error,
                onRetry: () => newsProvider.fetchNews(),
              );
            }

            if (newsProvider.news.isEmpty) {
              return const Center(child: Text('Aucune nouvelle disponible'));
            }

            return ListView.builder(
              itemCount: newsProvider.news.length,
              itemBuilder: (context, index) {
                final news = newsProvider.news[index];
                return _buildNewsCard(context, news);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildNewsCard(BuildContext context, news) {
    final dateFormat = DateFormat.yMMMd().add_Hm();
    final formattedDate = dateFormat.format(news.publishedAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen de la noticia
          if (news.imageUrl.isNotEmpty)
            Image.network(
              news.imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.image_not_supported, size: 50),
                    ),
                  ),
            ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título
                Text(
                  news.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Fuente y fecha
                Row(
                  children: [
                    Text(
                      news.source,
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(' • '),
                    Text(
                      formattedDate,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Descripción
                Text(news.description, style: const TextStyle(fontSize: 14)),

                const SizedBox(height: 16),

                // Botón para leer más
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      // Aquí se abriría la URL en un navegador o WebView
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Ouverture de l\'article: ${news.url}'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Lire plus'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
