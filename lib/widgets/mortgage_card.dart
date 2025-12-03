import 'package:flutter/material.dart';
import '../models/mortgage_offer.dart';

class MortgageCard extends StatelessWidget {
  final MortgageOffer offer;

  const MortgageCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.blueGrey.shade50,
                  child: Text(
                    offer.bank.substring(0, 2).toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.bank,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        offer.programType,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.percent, size: 16),
                  label: Text('${offer.annualRate.toStringAsFixed(1)}%'),
                  backgroundColor: Colors.green.shade50,
                  labelStyle: const TextStyle(color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Metric(
                  title: 'Ай сайынғы төлем',
                  value: '${offer.monthlyPayment ~/ 1000} 000 ₸',
                ),
                _Metric(
                  title: 'Мерзім',
                  value: '${offer.termYears} жыл',
                ),
                _Metric(
                  title: 'Бастапқы жарна',
                  value: '${offer.initialPaymentPercent.toStringAsFixed(0)}%',
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Банкпен байланысу'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String title;
  final String value;

  const _Metric({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

