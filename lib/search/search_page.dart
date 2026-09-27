import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'models/ong.dart';
import 'widgets/cause_filter_chip.dart';
import 'widgets/ong_list_card.dart';

const _allCausesFilter = 'Todos';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _ongs = [
    Ong(
      name: 'Mesa Solidária',
      description:
          'Garantindo segurança alimentar para famílias em situação de '
          'vulnerabilidade extrema na região.',
      causes: ['Alimentos', 'Higiene'],
    ),
    Ong(
      name: 'Agasalho Acolhedor',
      description:
          'Coleta e distribuição de roupas de frio, cobertores e calçados '
          'para pessoas em situação de rua.',
      causes: ['Roupas', 'Calçados'],
    ),
    Ong(
      name: 'Espaço Criança Feliz',
      description:
          'Apoio educacional e recreativo no contraturno escolar para '
          'crianças de comunidades carentes.',
      causes: ['Brinquedos', 'Livros'],
    ),
  ];

  final _searchController = TextEditingController();
  String _query = '';
  String _selectedCause = _allCausesFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _causeFilters {
    final causes = <String>{for (final ong in _ongs) ...ong.causes};
    return [_allCausesFilter, ...causes];
  }

  List<Ong> get _filteredOngs {
    final normalizedQuery = _query.trim().toLowerCase();
    return _ongs.where((ong) {
      if (normalizedQuery.isNotEmpty &&
          !ong.name.toLowerCase().contains(normalizedQuery)) {
        return false;
      }
      if (_selectedCause != _allCausesFilter &&
          !ong.causes.contains(_selectedCause)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredOngs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Buscar por nome da ONG',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.surface,
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _causeFilters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cause = _causeFilters[index];
              return Center(
                child: CauseFilterChip(
                  label: cause,
                  selected: cause == _selectedCause,
                  onTap: () => setState(() => _selectedCause = cause),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhuma ONG encontrada.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) =>
                      OngListCard(ong: results[index]),
                ),
        ),
      ],
    );
  }
}
