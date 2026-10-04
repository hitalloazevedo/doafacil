import 'package:flutter/material.dart';

import '../core/data/ong_repository.dart';
import '../core/models/shared/cause.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../ong_detail/ong_detail_page.dart';
import 'widgets/cause_filter_chip.dart';
import 'widgets/ong_list_card.dart';

const _allCausesLabel = 'Todos';
const _tabIndex = 1;

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    this.onSelectTab,
    this.ongRepository = const OngRepository(),
  });

  final ValueChanged<int>? onSelectTab;
  final OngRepository ongRepository;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final Future<List<Ong>> _ongsFuture = widget.ongRepository.fetchOngs();

  final _searchController = TextEditingController();
  String _query = '';
  Cause? _selectedCause;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Cause> _causeFilters(List<Ong> ongs) {
    final causes = {for (final ong in ongs) ...ong.causes};
    return [
      for (final cause in Cause.values)
        if (causes.contains(cause)) cause,
    ];
  }

  List<Ong> _filteredOngs(List<Ong> ongs) {
    final normalizedQuery = _query.trim().toLowerCase();
    return ongs.where((ong) {
      if (normalizedQuery.isNotEmpty &&
          !ong.name.toLowerCase().contains(normalizedQuery)) {
        return false;
      }
      if (_selectedCause != null && !ong.causes.contains(_selectedCause)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
        Expanded(
          child: FutureBuilder<List<Ong>>(
            future: _ongsFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final ongs = snapshot.data!;
              final causeFilters = _causeFilters(ongs);
              final results = _filteredOngs(ongs);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: causeFilters.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        // Index 0 is the "Todos" chip, which clears the filter.
                        final cause = index == 0
                            ? null
                            : causeFilters[index - 1];
                        return Center(
                          child: CauseFilterChip(
                            label: cause?.label ?? _allCausesLabel,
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
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) => OngListCard(
                              ong: results[index],
                              onTap: () => openOngDetail(
                                context,
                                results[index],
                                currentTab: _tabIndex,
                                onSelectTab: widget.onSelectTab,
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
