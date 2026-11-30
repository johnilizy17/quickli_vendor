class SupportTicket {
  final String id;
  final String category;
  final String subject;
  final String description;
  final String priority;
  final String status;
  final String createdAt;
  final String updatedAt;
  final LastMessage? lastMessage;

  SupportTicket({
    required this.id,
    required this.category,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['_id'] ?? json['id'] ?? '',
      category: json['category'] ?? '',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'open',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      lastMessage: json['lastMessage'] != null 
          ? LastMessage.fromJson(json['lastMessage']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'subject': subject,
      'description': description,
      'priority': priority,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'lastMessage': lastMessage?.toJson(),
    };
  }

  String get formattedTicketNumber => '#TKT-${id.substring(id.length - 4)}';

  String get formattedDate {
    try {
      final date = DateTime.parse(createdAt);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inDays == 0) {
        return 'Today ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays == 1) {
        return 'Yesterday';
      } else if (diff.inDays < 7) {
        return '${diff.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return createdAt;
    }
  }
}

class LastMessage {
  final String id;
  final String ticketId;
  final String senderType;
  final String senderId;
  final String message;
  final bool seen;
  final String createdAt;
  final String updatedAt;

  LastMessage({
    required this.id,
    required this.ticketId,
    required this.senderType,
    required this.senderId,
    required this.message,
    required this.seen,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      id: json['_id'] ?? '',
      ticketId: json['ticketId'] ?? '',
      senderType: json['senderType'] ?? '',
      senderId: json['senderId'] ?? '',
      message: json['message'] ?? '',
      seen: json['seen'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'ticketId': ticketId,
      'senderType': senderType,
      'senderId': senderId,
      'message': message,
      'seen': seen,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class SupportTicketsPaginatedData {
  final List<SupportTicket> docs;
  final int totalDocs;
  final int limit;
  final int page;
  final int totalPages;
  final int pagingCounter;
  final bool hasPrevPage;
  final bool hasNextPage;
  final int? prevPage;
  final int? nextPage;

  SupportTicketsPaginatedData({
    required this.docs,
    required this.totalDocs,
    required this.limit,
    required this.page,
    required this.totalPages,
    required this.pagingCounter,
    required this.hasPrevPage,
    required this.hasNextPage,
    this.prevPage,
    this.nextPage,
  });

  factory SupportTicketsPaginatedData.fromJson(Map<String, dynamic> json) {
    return SupportTicketsPaginatedData(
      docs: (json['docs'] as List?)?.map((e) => SupportTicket.fromJson(e)).toList() ?? [],
      totalDocs: json['totalDocs'] ?? 0,
      limit: json['limit'] ?? 10,
      page: json['page'] ?? 1,
      totalPages: json['totalPages'] ?? 0,
      pagingCounter: json['pagingCounter'] ?? 0,
      hasPrevPage: json['hasPrevPage'] ?? false,
      hasNextPage: json['hasNextPage'] ?? false,
      prevPage: json['prevPage'],
      nextPage: json['nextPage'],
    );
  }
}

class ConversationMessage {
  final String id;
  final String message;
  final String sender;
  final String senderType;
  final String createdAt;
  final String updatedAt;

  ConversationMessage({
    required this.id,
    required this.message,
    required this.sender,
    required this.senderType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConversationMessage.fromJson(Map<String, dynamic> json) {
    return ConversationMessage(
      id: json['_id'] ?? '',
      message: json['message'] ?? '',
      sender: json['sender'] ?? '',
      senderType: json['senderType'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  bool get isVendor => senderType == 'outlet';

  String get formattedTime {
    try {
      final date = DateTime.parse(createdAt);
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    } catch (e) {
      return '';
    }
  }
}
