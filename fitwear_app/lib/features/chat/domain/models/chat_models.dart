import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';

/// What a chat entry is. Deal and meeting entries are drawn as tags, not bubbles.
enum MessageType { text, photo, deal, meeting, system }

/// What happened to a meeting place, as shown on its chat card.
enum MeetingEvent { proposed, accepted, declined, withdrawn, removed }

/// A spot on the map suggested in a chat.
class MeetingPlace extends Equatable {
  const MeetingPlace({
    required this.id,
    required this.point,
    this.proposedBy,
    this.name,
    this.address,
  });

  final String id;
  final GeoPoint point;
  final String? proposedBy;
  final String? name;
  final String? address;

  /// Google Maps directions; opens the app when installed, else the browser.
  Uri get directionsUri => Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '${point.latitude},${point.longitude}',
  });

  @override
  List<Object?> get props => [id, point, proposedBy, name, address];
}

/// A meeting-place entry in a chat: what happened, and to which place.
class MeetingCard extends Equatable {
  const MeetingCard({required this.event, this.place});

  final MeetingEvent event;
  final MeetingPlace? place;

  @override
  List<Object?> get props => [event, place];
}

/// The server's answer to suggesting, accepting or closing a place.
class MeetingUpdate extends Equatable {
  const MeetingUpdate({required this.conversation, required this.message});

  final Conversation conversation;
  final ChatMessage message;

  @override
  List<Object?> get props => [conversation, message];
}

/// Local delivery state of a message this device sent.
enum SendState { sent, sending, failed }

/// A deal card shown inside the chat: the terms when it was posted.
class DealCard extends Equatable {
  const DealCard({
    required this.dealId,
    required this.event,
    required this.kind,
    this.amount,
    this.topUp,
    this.topUpPayer,
    this.offeredCount = 0,
  });

  final String? dealId;
  final String event;
  final DealKind kind;
  final Money? amount;
  final Money? topUp;
  final DealParty? topUpPayer;
  final int offeredCount;

  @override
  List<Object?> get props => [dealId, event, kind, amount, topUp, topUpPayer, offeredCount];
}

/// One entry in a chat, already sent or still on its way.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.type,
    required this.createdAt,
    this.senderId,
    this.body,
    this.photoThumbUrl,
    this.photoUrl,
    this.localPhotoPath,
    this.deal,
    this.meeting,
    this.sendState = SendState.sent,
  });

  final String id;
  final String conversationId;
  final MessageType type;
  final String? senderId;
  final String? body;
  final String? photoThumbUrl;
  final String? photoUrl;

  /// A photo still uploading from this device.
  final String? localPhotoPath;
  final DealCard? deal;
  final MeetingCard? meeting;
  final DateTime createdAt;
  final SendState sendState;

  bool isMine(String? myId) => senderId != null && senderId == myId;

  ChatMessage copyWith({SendState? sendState}) => ChatMessage(
    id: id,
    conversationId: conversationId,
    type: type,
    senderId: senderId,
    body: body,
    photoThumbUrl: photoThumbUrl,
    photoUrl: photoUrl,
    localPhotoPath: localPhotoPath,
    deal: deal,
    meeting: meeting,
    createdAt: createdAt,
    sendState: sendState ?? this.sendState,
  );

  @override
  List<Object?> get props => [
    id,
    conversationId,
    type,
    senderId,
    body,
    photoThumbUrl,
    photoUrl,
    localPhotoPath,
    deal,
    meeting,
    createdAt,
    sendState,
  ];
}

/// The deal currently in play in a chat.
class OpenDealSummary extends Equatable {
  const OpenDealSummary({required this.id, required this.status, required this.kind});

  final String id;
  final DealStatus status;
  final DealKind kind;

  @override
  List<Object?> get props => [id, status, kind];
}

/// A chat about one item between two members, seen from this member's side.
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.myRole,
    required this.item,
    required this.otherParty,
    required this.unreadCount,
    required this.contactUnlocked,
    required this.isBlocked,
    this.lastMessage,
    this.otherReadAt,
    this.openDeal,
    this.pinnedMeeting,
    this.proposedMeeting,
    this.lastMessageAt,
  });

  final String id;
  final DealRole myRole;
  final ItemCard item;
  final SellerSummary otherParty;
  final ChatMessage? lastMessage;
  final int unreadCount;
  final DateTime? otherReadAt;
  final bool contactUnlocked;
  final bool isBlocked;
  final OpenDealSummary? openDeal;

  /// Where both agreed to meet.
  final MeetingPlace? pinnedMeeting;

  /// A suggestion still waiting for an answer.
  final MeetingPlace? proposedMeeting;
  final DateTime? lastMessageAt;

  Conversation copyWith({int? unreadCount, bool? isBlocked, DateTime? otherReadAt}) => Conversation(
    id: id,
    myRole: myRole,
    item: item,
    otherParty: otherParty,
    lastMessage: lastMessage,
    unreadCount: unreadCount ?? this.unreadCount,
    otherReadAt: otherReadAt ?? this.otherReadAt,
    contactUnlocked: contactUnlocked,
    isBlocked: isBlocked ?? this.isBlocked,
    openDeal: openDeal,
    pinnedMeeting: pinnedMeeting,
    proposedMeeting: proposedMeeting,
    lastMessageAt: lastMessageAt,
  );

  @override
  List<Object?> get props => [
    id,
    myRole,
    item,
    otherParty,
    lastMessage,
    unreadCount,
    otherReadAt,
    contactUnlocked,
    isBlocked,
    openDeal,
    pinnedMeeting,
    proposedMeeting,
    lastMessageAt,
  ];
}

/// One line in the notification list. [type] decides its text and icon.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.data,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String type;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime? createdAt;

  bool get isRead => readAt != null;

  String? get dealId => data['deal_id'] as String?;
  String? get conversationId => data['conversation_id'] as String?;
  String? get itemTitle => data['item_title'] as String?;
  String? get actorName => data['actor_name'] as String?;

  AppNotification markRead() => AppNotification(
    id: id,
    type: type,
    data: data,
    readAt: readAt ?? DateTime.now(),
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, type, data, readAt, createdAt];
}
