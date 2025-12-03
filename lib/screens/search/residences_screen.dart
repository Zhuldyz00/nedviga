import 'package:flutter/material.dart';
import '../../data/residential_projects.dart';
import '../../models/residence.dart';
import '../../theme/app_theme.dart';
import '../../widgets/residence_card.dart';

class ResidencesScreen extends StatefulWidget {
  const ResidencesScreen({super.key});

  @override
  State<ResidencesScreen> createState() => _ResidencesScreenState();
}

class _ResidencesScreenState extends State<ResidencesScreen> {
  final List<Residence> _residences = ResidentialProjects.getResidences();
  String _selectedStatus = 'Барлығы';

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedStatus == 'Барлығы'
        ? _residences
        : _residences.where((r) => r.status == _selectedStatus).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AppBar(
              title: const Text('Жаңа тұрғын кешендер'),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildFilters(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filtered.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ResidenceCard(residence: filtered[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const statuses = ['Барлығы', 'Сату ашық', 'Құрылыс жүріп жатыр', 'Дайын кешен', 'Pre-sale', 'Дайын үйлер', 'Алғашқы саты'];
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = _selectedStatus == status;
          return ChoiceChip(
            label: Text(status),
            selected: isSelected,
            onSelected: (_) => setState(() => _selectedStatus = status),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: statuses.length,
      ),
    );
  }
}
