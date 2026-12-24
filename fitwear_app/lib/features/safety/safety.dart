import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/listing/data/services/listing_mappers.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

/// What is being reported.
enum ReportTarget { item, user, message }

/// Why something is reported.
enum ReportReason { fakeItem, wrongDetails, scam, offensive, prohibited, spam, other }

/// Reports and blocks: the member's safety tools.
abstract interface class SafetyRepository {
  Future<Result<void>> report(
    ReportTarget target,
    String id,
    ReportReason reason, {
    String? details,
  });
  Future<Result<List<SellerSummary>>> blocked();
  Future<Result<void>> unblock(String userId);
}

/// Reports and blocks through the API.
@LazySingleton(as: SafetyRepository)
class SafetyRepositoryImpl with RepositoryGuard implements SafetyRepository {
  SafetyRepositoryImpl(this._api, this.errorMapper);

  final ApiClient _api;

  @override
  final ErrorMapper errorMapper;

  @override
  Future<Result<void>> report(
    ReportTarget target,
    String id,
    ReportReason reason, {
    String? details,
  }) => guard(
    () => _api.post(
      '/reports',
      data: {
        'target_type': target.name,
        'target_id': id,
        'reason': enumToApi(reason),
        if (details != null && details.trim().isNotEmpty) 'details': details.trim(),
      },
    ),
  );

  @override
  Future<Result<List<SellerSummary>>> blocked() => guard(
    () async => (await _api.get('/me/blocks')).dataAsList.map(ListingMappers.seller).toList(),
  );

  @override
  Future<Result<void>> unblock(String userId) => guard(() => _api.delete('/users/$userId/block'));
}

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.fakeItem => l10n.reportFakeItem,
  ReportReason.wrongDetails => l10n.reportWrongDetails,
  ReportReason.scam => l10n.reportScam,
  ReportReason.offensive => l10n.reportOffensive,
  ReportReason.prohibited => l10n.reportProhibited,
  ReportReason.spam => l10n.reportSpam,
  ReportReason.other => l10n.reportOther,
};

/// Text for the owner when a moderator holds or hides an item.
String? moderationText(AppLocalizations l10n, ItemStatus status, String? note) => switch (status) {
  ItemStatus.pendingReview => l10n.moderationPending,
  ItemStatus.hidden => switch (note) {
    'reported' => l10n.moderationHiddenReported,
    null || '' => l10n.moderationHidden,
    _ => l10n.moderationHiddenReason(note),
  },
  _ => null,
};

/// Asks why, then sends the report. Shows the result as a snackbar.
Future<void> reportFlow(
  BuildContext context, {
  required SafetyRepository safety,
  required ReportTarget target,
  required String id,
}) async {
  final choice = await showModalBottomSheet<(ReportReason, String)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _ReportSheet(target: target),
  );
  if (choice == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final result = await safety.report(target, id, choice.$1, details: choice.$2);
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok() => l10n.reportThanks,
        Err(:final failure) => failure.localizedMessage(l10n),
      }),
    ),
  );
}

/// Choosing a reason and adding details.
class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.target});

  final ReportTarget target;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason? _reason;
  final _details = TextEditingController();

  static const _detailsMax = 1000;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reasons = widget.target == ReportTarget.item
        ? ReportReason.values
        : ReportReason.values.where(
            (r) => r != ReportReason.fakeItem && r != ReportReason.wrongDetails,
          );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.reportTitle, style: context.textStyles.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final reason in reasons)
                  ChoiceChip(
                    label: Text(reportReasonLabel(l10n, reason)),
                    selected: _reason == reason,
                    onSelected: (_) => setState(() => _reason = reason),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _details,
              maxLength: _detailsMax,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: l10n.reportDetailsHint),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.reportSend,
              onPressed: _reason == null
                  ? null
                  : () => Navigator.pop(context, (_reason!, _details.text)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The blocked members and the change in progress.
class BlockedState extends Equatable {
  const BlockedState({this.status = LoadStatus.loading, this.members = const [], this.failure});

  final LoadStatus status;
  final List<SellerSummary> members;
  final Failure? failure;

  @override
  List<Object?> get props => [status, members, failure];
}

/// Members this member blocked, with unblock.
class BlockedViewModel extends Cubit<BlockedState> {
  BlockedViewModel(this._safety) : super(const BlockedState());

  final SafetyRepository _safety;

  Future<void> load() async {
    final result = await _safety.blocked();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => BlockedState(status: LoadStatus.ready, members: value),
      Err(:final failure) => BlockedState(status: LoadStatus.failure, failure: failure),
    });
  }

  Future<void> unblock(SellerSummary member) async {
    final before = state.members;
    emit(
      BlockedState(
        status: LoadStatus.ready,
        members: before.where((m) => m.id != member.id).toList(),
      ),
    );
    final result = await _safety.unblock(member.id);
    if (isClosed) return;
    if (result case Err(:final failure)) {
      emit(BlockedState(status: LoadStatus.ready, members: before, failure: failure));
    }
  }
}

/// Blocked members, each with a button to unblock.
class BlockedView extends StatelessWidget {
  const BlockedView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<BlockedViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedMembers)),
      body: BlocConsumer<BlockedViewModel, BlockedState>(
        listenWhen: (a, b) =>
            b.failure != null && b.status == LoadStatus.ready && a.failure != b.failure,
        listener: (context, state) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.failure!.localizedMessage(l10n)))),
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading => const Center(child: FwLoader()),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
          LoadStatus.ready when state.members.isEmpty => EmptyView(
            icon: Icons.block_rounded,
            title: l10n.blockedEmpty,
          ),
          LoadStatus.ready => ListView(
            padding: context.listPadding,
            children: [
              for (final member in state.members)
                ListTile(
                  leading: Avatar(
                    size: AppSizes.minTapTarget,
                    url: member.avatarUrl,
                    name: member.name,
                  ),
                  title: Text(member.name ?? l10n.someone),
                  trailing: TextButton(
                    onPressed: () => viewModel.unblock(member),
                    child: Text(l10n.unblock),
                  ),
                ),
            ],
          ),
        },
      ),
    );
  }
}
