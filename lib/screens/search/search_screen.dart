import 'package:flutter/material.dart';
import '../../widgets/search_filter_card.dart';
import 'mortgage_screen.dart';
import 'residences_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Іздеу және салыстыру'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SearchFilterCard(
            title: 'Тұрғын кешендер',
            description: 'Жаңа үйлер мен резиденцияларды салыстыру',
            icon: Icons.apartment,
            color: Colors.blueGrey,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ResidencesScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SearchFilterCard(
            title: 'Ипотека және қаржыландыру',
            description: 'Ставкалар, банктер және төлем калькуляторы',
            icon: Icons.account_balance,
            color: Colors.teal,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MortgageScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SearchFilterCard(
            title: 'Баға мен сапаны салыстыру',
            description: 'Әртүрлі опцияларды салыстыру',
            icon: Icons.compare_arrows,
            color: Colors.orange,
            onTap: () {
              _showComparisonDialog(context);
            },
          ),
          const SizedBox(height: 16),
          SearchFilterCard(
            title: 'Фильтрлер мен рейтингтер',
            description: 'Фильтрлер мен рейтингтер бойынша сұрыптау',
            icon: Icons.filter_list,
            color: Colors.purple,
            onTap: () {
              _showFiltersDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showComparisonDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Объектілерді салыстыру'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Салыстыру параметрлері:'),
              SizedBox(height: 8),
              Text('• 1м² бағасы мен жалпы құн'),
              Text('• Құрылыс кезеңі және тапсыру уақыты'),
              Text('• Инфрақұрылым және сервистер'),
              Text('• Ипотекалық шарттар'),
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

  void _showFiltersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фильтрлер'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Баға диапазоны'),
              SizedBox(height: 8),
              Text('Локация және аудан'),
              SizedBox(height: 8),
              Text('Құрылыс кезеңі'),
              SizedBox(height: 8),
              Text('Ипотека қолжетімділігі'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Жабу'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Қолдану'),
          ),
        ],
      ),
    );
  }
}

