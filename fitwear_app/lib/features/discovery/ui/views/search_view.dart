import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/paged_item_grid.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/ui/view_models/filter_sheet_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/item_feed_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/search_view_model.dart';
import 'package:fit_wear/features/discovery/ui/widgets/discovery_item_tile.dart';
import 'package:fit_wear/features/discovery/ui/widgets/filter_sheet.dart';
import 'package:fit_wear/features/discovery/ui/widgets/sort_sheet.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S11 search: recent searches, suggestions as you type, results with filters, sort and save.
class SearchView extends StatefulWidget {
  const SearchView({
    required this.createResults,
    required this.createFilters,
    required this.onOpenItem,
    required this.onOpenMap,
    required this.isSignedIn,
    required this.onNeedsSignIn,
    super.key,
  });

  final ItemFeedViewModel Function(SearchFilters filters, ItemSort sort) createResults;
  final FilterSheetViewModel Function(SearchFilters filters) createFilters;
  final void Function(BuildContext context, ItemCard item) onOpenItem;
  final void Function(BuildContext context, SearchFilters filters) onOpenMap;
  final bool Function() isSignedIn;
  final void Function(BuildContext context) onNeedsSignIn;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late final TextEditingController _text;
  final _focus = FocusNode();
  ItemFeedViewModel? _results;

  @override
  void initState() {
    super.initState();
    final state = context.read<SearchViewModel>().state;
    _text = TextEditingController(text: state.text);
    if (state.phase == SearchPhase.results) _startResults(state);
  }

  void _startResults(SearchState state) {
    final results = _results;
    if (results == null) {
      _createResults(state);
    } else {
      unawaited(results.update(filters: state.filters, sort: state.sort));
    }
  }

  ItemFeedViewModel _createResults(SearchState state) {
    final results = _results = widget.createResults(state.filters, state.sort);
    unawaited(results.refresh());
    return results;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    unawaited(_results?.close());
    super.dispose();
  }

  Future<void> _openFilters(SearchState state) async {
    final applied = await showFilterSheet(
      context,
      create: () => widget.createFilters(state.filters),
      isSignedIn: widget.isSignedIn(),
    );
    if (applied != null && mounted) context.read<SearchViewModel>().applyFilters(applied);
  }

  Future<void> _openSort(SearchState state) async {
    final sort = await showSortSheet(context, state.sort);
    if (sort != null && mounted) context.read<SearchViewModel>().setSort(sort);
  }

  Future<void> _save(SearchState state) async {
    if (!widget.isSignedIn()) {
      widget.onNeedsSignIn(context);
      return;
    }
    final viewModel = context.read<SearchViewModel>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _SaveSearchDialog(
        initial: state.filters.query.isNotEmpty
            ? state.filters.query
            : state.filters.categoryName ?? '',
      ),
    );
    if (name != null && name.trim().isNotEmpty) await viewModel.saveSearch(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<SearchViewModel>();
    return BlocConsumer<SearchViewModel, SearchState>(
      listenWhen: (a, b) =>
          (b.phase == SearchPhase.results &&
              (a.phase != b.phase || a.filters != b.filters || a.sort != b.sort)) ||
          a.saveStatus != b.saveStatus ||
          a.text != b.text,
      listener: (context, state) {
        if (_text.text != state.text) _text.text = state.text;
        if (state.phase == SearchPhase.results) setState(() => _startResults(state));
        final messenger = ScaffoldMessenger.of(context);
        if (state.saveStatus == SaveSearchStatus.saved) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.searchSaved)));
        } else if (state.saveStatus == SaveSearchStatus.failed && state.saveFailure != null) {
          messenger.showSnackBar(
            SnackBar(content: Text(state.saveFailure!.localizedMessage(l10n))),
          );
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          leading: state.phase == SearchPhase.idle && !Navigator.canPop(context)
              ? null
              : BackButton(
                  onPressed: () {
                    if (state.phase == SearchPhase.idle) {
                      Navigator.maybePop(context);
                    } else {
                      _focus.unfocus();
                      viewModel.clear();
                    }
                  },
                ),
          titleSpacing: state.phase == SearchPhase.idle ? null : 0,
          title: TextField(
            controller: _text,
            focusNode: _focus,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearAll,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => viewModel.textChanged(''),
                    ),
              isDense: true,
            ),
            onChanged: viewModel.textChanged,
            onSubmitted: viewModel.submit,
          ),
          actions: [
            if (state.phase == SearchPhase.results)
              IconButton(
                tooltip: l10n.mapView,
                icon: const Icon(Icons.map_outlined),
                onPressed: () => widget.onOpenMap(context, state.filters),
              ),
          ],
        ),
        body: switch (state.phase) {
          SearchPhase.idle => _Idle(state: state),
          SearchPhase.typing => _Suggestions(state: state),
          SearchPhase.results => _Results(
            state: state,
            results: _results ?? _createResults(state),
            onFilters: () => _openFilters(state),
            onSort: () => _openSort(state),
            onSave: () => _save(state),
            onOpenItem: widget.onOpenItem,
          ),
        },
      ),
    );
  }
}

/// Before typing: recent searches and "browse all".
class _Idle extends StatelessWidget {
  const _Idle({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<SearchViewModel>();
    final browse = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.grid_view_rounded),
        label: Text(l10n.browseAll),
        onPressed: () => viewModel.browse(const SearchFilters()),
      ),
    );
    if (state.recent.isEmpty) {
      return ListView(
        padding: context.listPadding,
        children: [
          StatusView(
            icon: Icons.search_rounded,
            title: l10n.searchStartTitle,
            message: l10n.searchStartBody,
          ),
          browse,
        ],
      );
    }
    return ListView(
      padding: context.listPadding,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.recentSearches, style: context.textStyles.titleSmall),
                ),
              ),
              TextButton(onPressed: viewModel.clearRecent, child: Text(l10n.clearAll)),
            ],
          ),
        ),
        for (final query in state.recent)
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: Text(query),
            onTap: () => viewModel.submit(query),
            trailing: IconButton(
              tooltip: l10n.remove,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => viewModel.removeRecent(query),
            ),
          ),
        browse,
      ],
    );
  }
}

/// While typing: brands and kinds of clothing that match.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<SearchViewModel>();
    return ListView(
      padding: context.listPadding,
      children: [
        ListTile(
          leading: const Icon(Icons.search_rounded),
          title: Text(l10n.searchFor(state.text.trim())),
          onTap: viewModel.submit,
        ),
        for (final suggestion in state.suggestions)
          ListTile(
            leading: Icon(
              suggestion.type == SuggestionType.brand
                  ? Icons.sell_outlined
                  : Icons.checkroom_outlined,
            ),
            title: Text(suggestion.label),
            subtitle: Text(
              suggestion.type == SuggestionType.brand
                  ? l10n.suggestionBrand
                  : l10n.suggestionCategory,
            ),
            onTap: () => viewModel.pickSuggestion(suggestion),
          ),
      ],
    );
  }
}

/// Items found, with filters, order and "save this search".
class _Results extends StatelessWidget {
  const _Results({
    required this.state,
    required this.results,
    required this.onFilters,
    required this.onSort,
    required this.onSave,
    required this.onOpenItem,
  });

  final SearchState state;
  final ItemFeedViewModel results;
  final VoidCallback onFilters;
  final VoidCallback onSort;
  final VoidCallback onSave;
  final void Function(BuildContext context, ItemCard item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<SearchViewModel>();
    final active = state.filters.activeCount;
    final bar = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          FilterChip(
            avatar: const Icon(Icons.tune_rounded),
            label: Text(active == 0 ? l10n.filters : l10n.filtersCount(active)),
            selected: active > 0,
            onSelected: (_) => onFilters(),
          ),
          const SizedBox(width: AppSpacing.xs),
          ActionChip(
            avatar: const Icon(Icons.swap_vert_rounded),
            label: Text(sortLabel(l10n, state.sort)),
            onPressed: onSort,
          ),
          if (state.filters.categoryName != null) ...[
            const SizedBox(width: AppSpacing.xs),
            InputChip(
              label: Text(state.filters.categoryName!),
              onDeleted: () => viewModel.applyFilters(state.filters.copyWith(clearCategory: true)),
            ),
          ],
          const SizedBox(width: AppSpacing.xs),
          ActionChip(
            avatar: Icon(
              state.saveStatus == SaveSearchStatus.saved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
            label: Text(l10n.saveSearch),
            onPressed:
                state.saveStatus == SaveSearchStatus.saving ||
                    state.saveStatus == SaveSearchStatus.saved
                ? null
                : onSave,
          ),
        ],
      ),
    );
    return BlocProvider.value(
      value: results,
      child: BlocBuilder<ItemFeedViewModel, PagedState<ItemCard>>(
        builder: (context, page) => PagedItemGrid<ItemCard>(
          state: page,
          header: bar,
          skeleton: const ItemCardSkeleton(),
          empty: EmptyView(
            icon: Icons.search_off_rounded,
            title: l10n.noResultsTitle,
            message: l10n.noResultsBody,
            actionLabel: active > 0 ? l10n.clearFilters : null,
            onAction: active > 0 ? viewModel.clearFilters : null,
          ),
          onRefresh: results.refresh,
          onLoadMore: results.loadMore,
          itemBuilder: (context, item) =>
              DiscoveryItemTile(item: item, onTap: () => onOpenItem(context, item)),
        ),
      ),
    );
  }
}

/// Asks for a name for the saved search.
class _SaveSearchDialog extends StatefulWidget {
  const _SaveSearchDialog({required this.initial});

  final String initial;

  @override
  State<_SaveSearchDialog> createState() => _SaveSearchDialogState();
}

class _SaveSearchDialogState extends State<_SaveSearchDialog> {
  late final _name = TextEditingController(text: widget.initial);

  static const _maxLength = 80;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.saveSearchTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.saveSearchBody),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: _maxLength,
            decoration: InputDecoration(labelText: l10n.saveSearchName),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _name.text), child: Text(l10n.save)),
      ],
    );
  }
}
