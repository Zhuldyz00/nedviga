import 'package:flutter/material.dart';
import '../../widgets/info_item_card.dart';
import 'properties_screen.dart';
import 'reviews_screen.dart';

class InformationScreen extends StatelessWidget {
  const InformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ақпараттық функция'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InfoItemCard(
            title: 'Объектілер каталогы',
            description: 'Жаңа тұрғын үй, townhouse және loft жобалары',
            icon: Icons.apartment,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PropertiesScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          InfoItemCard(
            title: 'Құжаттар және процестер',
            description: 'Ипотека, брондау, тапсырылу кезеңдері',
            icon: Icons.description_outlined,
            color: Colors.orange,
            onTap: () {
              _showProcessInfo(context);
            },
          ),
          const SizedBox(height: 16),
          InfoItemCard(
            title: 'Пікірлер мен рейтингтер',
            description: 'Пайдаланушылар пікірлері мен рейтингтер',
            icon: Icons.star,
            color: Colors.amber,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReviewsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showProcessInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Құжаттар және процесс'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ипотека:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('• Бастапқы жарна 10-30%\n• Ставка 5-12%\n• Талап етілетін құжаттар: жеке куәлік, табыс анықтамасы, шот үзіндісі'),
              SizedBox(height: 16),
              Text(
                'Брондау және шарттар:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('• Онлайн брондау 24 сағатқа дейін сақталады\n• Шартқа қол қою үшін ЭЦҚ немесе кеңседе болу қажет'),
              SizedBox(height: 16),
              Text(
                'Тапсыру және кепілдіктер:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('• Handover акты, техникалық паспорт\n• Кепілдік мерзімі — 24 айға дейін'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Жабу'),
          ),
        ],
      ),
    );
  }
}

