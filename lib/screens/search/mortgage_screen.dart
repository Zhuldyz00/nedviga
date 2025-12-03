import 'package:flutter/material.dart';
import '../../models/mortgage_offer.dart';
import '../../widgets/mortgage_card.dart';

class MortgageScreen extends StatelessWidget {
  const MortgageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final offers = [
      const MortgageOffer(
        id: 'mo1',
        bank: 'Otbasі Bank',
        annualRate: 6.5,
        termYears: 20,
        initialPaymentPercent: 20,
        monthlyPayment: 420_000,
        programType: 'Бақытты отбасы',
      ),
      const MortgageOffer(
        id: 'mo2',
        bank: 'Kaspi Bank',
        annualRate: 7.9,
        termYears: 15,
        initialPaymentPercent: 15,
        monthlyPayment: 510_000,
        programType: 'Smart Mortgage',
      ),
      const MortgageOffer(
        id: 'mo3',
        bank: 'Halyk Home',
        annualRate: 5.0,
        termYears: 25,
        initialPaymentPercent: 10,
        monthlyPayment: 365_000,
        programType: 'Green ипотека',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ипотекалық бағдарламалар'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCalculatorCard(context),
          const SizedBox(height: 20),
          const Text(
            'Дайын бағдарламалар',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...offers.map(
            (offer) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MortgageCard(offer: offer),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Жылдам калькулятор',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(
                child: _CalculatorField(
                  label: 'Пәтер құны',
                  hint: '150 000 000 ₸',
                  icon: Icons.home_work,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _CalculatorField(
                  label: 'Алғашқы жарна',
                  hint: '20%',
                  icon: Icons.savings,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(
                child: _CalculatorField(
                  label: 'Мерзім',
                  hint: '20 жыл',
                  icon: Icons.access_time,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _CalculatorField(
                  label: 'Ставка',
                  hint: '6.5%',
                  icon: Icons.percent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Төлемді есептеу'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;

  const _CalculatorField({
    required this.label,
    required this.hint,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }
}

