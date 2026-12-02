import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/ongs_bloc.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../ong_detail/ong_detail_page.dart';
import 'widgets/cause_filter_chip.dart';
import 'widgets/ong_list_card.dart';

const _allCausesLabel = 'Todos';
const _tabIndex = 1;

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.onSelectTab});

  final ValueChanged<int>? onSelectTab;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            onChanged: (value) =>
                context.read<OngsBloc>().add(OngsSearchQueryChanged(value)),
            decoration: const InputDecoration(
              hintText: 'Buscar por nome da ONG',
              prefixIcon: Icon(Icons.search),
              filled: true,
              fillColor: AppColors.surface,
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<OngsBloc, OngsState>(
            builder: (context, state) {
              if (state.status == OngsStatus.loading && state.ongs.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == OngsStatus.failure && state.ongs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'Erro ao carregar ONGs.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => context.read<OngsBloc>().add(
                            const OngsLoadRequested(),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final causeFilters = state.availableCauses;
              final results = state.filteredOngs;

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
                        final cause = index == 0
                            ? null
                            : causeFilters[index - 1];
                        return Center(
                          child: CauseFilterChip(
                            label: cause?.label ?? _allCausesLabel,
                            selected: cause == state.selectedCause,
                            onTap: () => context.read<OngsBloc>().add(
                              OngsCauseFilterChanged(cause),
                            ),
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
                        : RefreshIndicator(
                            onRefresh: () async {
                              context.read<OngsBloc>().add(
                                const OngsLoadRequested(),
                              );
                            },
                            child: ListView.separated(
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
