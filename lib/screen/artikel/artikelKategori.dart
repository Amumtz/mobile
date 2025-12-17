// file: lib/screen/artikel/artikelKategori.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../service/artikelService.dart';
import '../../model/artikel.dart';
import 'artikelView.dart';

class ArtikelKategoriPage extends StatefulWidget {
  final String? category;

  const ArtikelKategoriPage({Key? key, this.category}) : super(key: key);

  @override
  _ArtikelKategoriPageState createState() => _ArtikelKategoriPageState();
}

class _ArtikelKategoriPageState extends State<ArtikelKategoriPage> {
  // CHANGED: initialize immediately
  Future<List<Artikel>> artikelList = LocalArtikelService.getArticles();
  bool _isLoading = false;
  String _selectedCategory = 'Semua';

  final List<String> categories = [
    'Semua',
    'Kesehatan Mental',
    'Stres',
    'Tidur',
    'Resilience',
    'Kecemasan',
    'Meditasi',
    'Psikologi',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.category ?? 'Semua';
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    setState(() => _isLoading = true);
    try {
      if (_selectedCategory == 'Semua') {
        artikelList = LocalArtikelService.getArticles();
      } else {
        artikelList = LocalArtikelService.getArticlesByCategory(
          _selectedCategory,
        );
      }
    } catch (e) {
      print('Error loading articles: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Artikel ${_selectedCategory != 'Semua' ? '- $_selectedCategory' : ''}',
          style: GoogleFonts.kanit(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = category == _selectedCategory;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                          _loadArticles();
                        }
                      },
                      backgroundColor: Colors.white,
                      selectedColor: const Color(0xFF7AD8FE),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color:
                              isSelected
                                  ? const Color(0xFF7AD8FE)
                                  : Colors.grey[300]!,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadArticles();
        },
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : FutureBuilder<List<Artikel>>(
                  future: artikelList,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error: ${snapshot.error}',
                              style: GoogleFonts.kanit(color: Colors.red),
                            ),
                            ElevatedButton(
                              onPressed: _loadArticles,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.article_outlined,
                              color: Colors.grey,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tidak ada artikel tersedia',
                              style: GoogleFonts.kanit(color: Colors.grey),
                            ),
                            ElevatedButton(
                              onPressed: _loadArticles,
                              child: const Text('Refresh'),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.8,
                          ),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final artikel = snapshot.data![index];
                        return _buildArtikelCard(context, artikel);
                      },
                    );
                  },
                ),
      ),
    );
  }

  Widget _buildArtikelCard(BuildContext context, Artikel artikel) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArtikelView(artikelId: artikel.id),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Container(
                height: 120,
                width: double.infinity,
                color: const Color(0xFF7AD8FE).withOpacity(0.1),
                child:
                    articleHasImage(artikel)
                        ? Image.asset(
                          artikel.images.first.path,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                        : const Icon(
                          Icons.article_outlined,
                          size: 50,
                          color: Color(0xFF7AD8FE),
                        ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    artikel.title,
                    style: GoogleFonts.kanit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (artikel.createdAt != null)
                    Text(
                      DateFormat('dd MMM yyyy').format(artikel.createdAt!),
                      style: GoogleFonts.kanit(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    artikel.category,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool articleHasImage(Artikel a) {
    return a.images.isNotEmpty && a.images.first.path.isNotEmpty;
  }
}
