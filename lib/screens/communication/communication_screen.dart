import 'package:flutter/material.dart';
import '../../widgets/communication_option_card.dart';
import 'chat_screen.dart';
import 'help_desk_screen.dart';

class CommunicationScreen extends StatelessWidget {
  const CommunicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Коммуникация және қолдау'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CommunicationOptionCard(
            title: 'Агентпен чат',
            description: 'Объект бойынша сұрақ қойып, құжат сұрау',
            icon: Icons.chat_bubble_outline,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChatScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          CommunicationOptionCard(
            title: 'Қолдау орталығы',
            description: 'Құжаттар мен процестер бойынша Help Desk',
            icon: Icons.support_agent,
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HelpDeskScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          CommunicationOptionCard(
            title: 'Қауымдастық',
            description: 'Сатып алушылар тәжірибесі мен ұсыныстар',
            icon: Icons.forum,
            color: Colors.orange,
            onTap: () {
              _showForumDialog(context);
            },
          ),
        ],
      ),
    );
  }


  void _showForumDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Қауымдастық'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Сатып алушылар мен инвесторларға арналған тақырыптар:'),
              SizedBox(height: 16),
              Text('• Объектіні таңдаудағы лайфхактар'),
              Text('• Құжат және ипотека процесі'),
              Text('• Қауіпсіз мәміле бойынша сұрақтар'),
              Text('• Фото/бейне пікірлер'),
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
                const SnackBar(content: Text('Қауымдастық ашылады')),
              );
            },
            child: const Text('Ашу'),
          ),
        ],
      ),
    );
  }
}

