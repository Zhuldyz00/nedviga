import 'package:flutter/material.dart';
import '../../widgets/marketing_card.dart';

class MarketingScreen extends StatelessWidget {
  const MarketingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Маркетинг және жарнама'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Девелоперлер мен агенттіктерге',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          MarketingCard(
            title: 'Digital жарнама',
            description: 'Каталогта және email-да орналастыру',
            icon: Icons.campaign,
            color: Colors.blue,
            onTap: () {
              _showAdvertisingDialog(context);
            },
          ),
          const SizedBox(height: 16),
          MarketingCard(
            title: 'Сатылым кампаниялары',
            description: 'Жеңілдіктер, кешбэк және трейд-ин сценарийлері',
            icon: Icons.local_offer,
            color: Colors.orange,
            onTap: () {
              _showSpecialOffers(context);
            },
          ),
          const SizedBox(height: 16),
          MarketingCard(
            title: 'Сатылым аналитикасы',
            description: 'Лид ағымы мен брондау панелі',
            icon: Icons.analytics,
            color: Colors.green,
            onTap: () {
              _showAnalytics(context);
            },
          ),
        ],
      ),
    );
  }

  void _showAdvertisingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Digital жарнама'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Қолжетімді форматтар:'),
              SizedBox(height: 16),
              Text('• Басты бет және каталог баннерлері'),
              Text('• Push және email жіберілімдер'),
              Text('• Lead capture формалары'),
              Text('• AR турларға демеушілік'),
              SizedBox(height: 16),
              Text('Байланыс:'),
              Text('marketing@nedviga.app'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Жабу'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Сізбен байланысамыз')),
              );
            },
            child: const Text('Байланысу'),
          ),
        ],
      ),
    );
  }

  void _showSpecialOffers(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сатылым кампаниялары'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Қолжетімді сценарийлер:'),
              SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(Icons.apartment, color: Colors.blue),
                  title: Text('Launch promo'),
                  subtitle: Text('Алғашқы 20 брондау · 5% жеңілдік'),
                ),
              ),
              SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(Icons.currency_exchange, color: Colors.green),
                  title: Text('Trade-in'),
                  subtitle: Text('Ескі пәтерді қабылдап, үстіне төлеу'),
                ),
              ),
              SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(Icons.house, color: Colors.orange),
                  title: Text('Ready-to-live'),
                  subtitle: Text('Жиһаз және техника пакеті'),
                ),
              ),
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

  void _showAnalytics(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сатылым аналитикасы'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Қолжетімді көрсеткіштер:'),
              SizedBox(height: 16),
              Text('• Лидтер мен брондау динамикасы'),
              Text('• Конверсия және қайнар көздері'),
              Text('• Қызығушылық картасы (жоба/қала)'),
              Text('• Ипотека статусы және төлем қабілеттілігі'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Жабу'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Статистика ашылады')),
              );
            },
            child: const Text('Көру'),
          ),
        ],
      ),
    );
  }
}

