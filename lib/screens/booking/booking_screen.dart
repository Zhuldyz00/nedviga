import 'package:flutter/material.dart';
import '../../widgets/booking_option_card.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Көрсетілім және брондау'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BookingOptionCard(
            title: 'Көрсетілімге жазылу',
            description: 'Онлайн өтінім қалдырып, агентпен байланысу',
            icon: Icons.event_available,
            color: Colors.blue,
            onTap: () {
              _showBookingDialog(context);
            },
          ),
          const SizedBox(height: 16),
          BookingOptionCard(
            title: 'Төлем сценарийлері',
            description: 'Kaspi, Халық, бөліп төлеу және кепіл шарттары',
            icon: Icons.payment,
            color: Colors.green,
            onTap: () {
              _showPaymentMethods(context);
            },
          ),
          const SizedBox(height: 16),
          BookingOptionCard(
            title: 'Алдын ала келісім',
            description: 'Резерв келісімшартын PDF ретінде алу',
            icon: Icons.receipt_long,
            color: Colors.orange,
            onTap: () {
              _showReceiptDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Көрсетілімге жазылу'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Аты-жөні',
                ),
              ),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Телефон',
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Email',
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Қарау күні',
                ),
                readOnly: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Болдырмау'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Сұраныс сәтті жіберілді')),
              );
            },
            child: const Text('Жіберу'),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethods(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Төлем сценарийлері'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.account_balance, color: Colors.blue),
              title: const Text('Kaspi / Халық ипотекасы'),
              onTap: () {
                Navigator.pop(context);
                _processPayment(context, 'Ипотека банкі арқылы');
              },
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz, color: Colors.green),
              title: const Text('Trade-in / бөліп төлеу'),
              onTap: () {
                Navigator.pop(context);
                _processPayment(context, 'Trade-in');
              },
            ),
            ListTile(
              leading: const Icon(Icons.security, color: Colors.orange),
              title: const Text('Қолма-қол + сейф'),
              onTap: () {
                Navigator.pop(context);
                _processPayment(context, 'Қолма-қол');
              },
            ),
          ],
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

  void _processPayment(BuildContext context, String method) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$method сценарийі'),
        content: const Text('Менеджер сізбен детальдарды нақтылайды.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showReceiptDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Алдын ала келісім'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Келісім №: RZ-203'),
              SizedBox(height: 8),
              Text('Күні: 15.01.2025'),
              SizedBox(height: 8),
              Text('Объект: Skyline Residence · 3 бөлмелі'),
              SizedBox(height: 8),
              Text('Құн: 185 000 000 ₸'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Жабу'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              // Print or save receipt
              Navigator.pop(context);
            },
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('PDF жүктеу'),
          ),
        ],
      ),
    );
  }
}

