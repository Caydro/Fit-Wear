import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/listing/data/services/listing_mappers.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

abstract final class ChatMappers {
  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;

  static ChatMessage message(Map<String, dynamic> json) {
    final photo = (json['photo'] as Map?)?.cast<String, dynamic>();
    final deal = (json['deal'] as Map?)?.cast<String, dynamic>();
    final currency = deal?['currency'] as String?;
    Money? money(Object? minor) =>
        minor is num && currency != null ? Money(minor.toInt(), currency) : null;
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      type: enumFromApi(MessageType.values, json['type']) ?? MessageType.text,
      senderId: json['sender_id'] as String?,
      body: json['body'] as String?,
      photoThumbUrl: photo?['thumb_url'] as String?,
      photoUrl: photo?['medium_url'] as String?,
      deal: deal == null
          ? null
          : DealCard(
              dealId: deal['id'] as String?,
              event: deal['event'] as String? ?? '',
              kind: enumFromApi(DealKind.values, deal['kind']) ?? DealKind.purchase,
              amount: money(deal['amount_minor']),
              topUp: money(deal['top_up_minor']),
              topUpPayer: switch (deal['top_up_payer']) {
                'buyer' => DealParty.buyer,
                'seller' => DealParty.seller,
                _ => null,
              },
              offeredCount: (deal['offered_count'] as num?)?.toInt() ?? 0,
            ),
      createdAt: _date(json['created_at']) ?? DateTime.now(),
    );
  }

  static Conversation conversation(Map<String, dynamic> json) {
    final last = json['last_message'];
    final open = (json['open_deal'] as Map?)?.cast<String, dynamic>();
    return Conversation(
      id: json['id'] as String,
      myRole: json['my_role'] == 'seller' ? DealRole.seller : DealRole.buyer,
      item: ListingMappers.card((json['item'] as Map).cast<String, dynamic>()),
      otherParty: ListingMappers.seller((json['other_party'] as Map).cast<String, dynamic>()),
      lastMessage: last is Map ? message(last.cast<String, dynamic>()) : null,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      otherReadAt: _date(json['other_read_at']),
      contactUnlocked: json['contact_unlocked'] as bool? ?? false,
      isBlocked: json['is_blocked'] as bool? ?? false,
      openDeal: open == null
          ? null
          : OpenDealSummary(
              id: open['id'] as String,
              status: enumFromApi(DealStatus.values, open['status']) ?? DealStatus.pending,
              kind: enumFromApi(DealKind.values, open['kind']) ?? DealKind.purchase,
            ),
      lastMessageAt: _date(json['last_message_at']),
    );
  }

  static AppNotification notification(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? const {};
    return AppNotification(
      id: json['id'] as String,
      type: data['type'] as String? ?? '',
      data: data,
      readAt: _date(json['read_at']),
      createdAt: _date(json['created_at']),
    );
  }
}
