import 'package:dio/dio.dart';
import '../models/support_ticket.dart';
import '../utils/app_logger.dart';
import 'api_service.dart';

class SupportTicketsApiService {
  final ApiService _apiService;

  SupportTicketsApiService(this._apiService);

  /// Get paginated support tickets for a business outlet
  Future<SupportTicketsPaginatedData> getSupportTickets({
    required String businessId,
    required String outletId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      appLog('Fetching support tickets: page=$page, limit=$limit');
      
      final response = await _apiService.get(
        '/business/$businessId/outlets/$outletId/support/tickets',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['status'] == 'success' && data['data'] != null) {
          return SupportTicketsPaginatedData.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Failed to load support tickets');
        }
      } else {
        throw Exception('Failed to load support tickets');
      }
    } on DioException catch (e) {
      appLog('Error fetching support tickets: ${e.message}');
      throw Exception(e.response?.data['message'] ?? 'Failed to load support tickets');
    } catch (e) {
      appLog('Unexpected error fetching support tickets: $e');
      rethrow;
    }
  }

  /// Create a new support ticket
  Future<SupportTicket> createSupportTicket({
    required String businessId,
    required String outletId,
    required String category,
    required String subject,
    required String description,
    required String priority,
  }) async {
    try {
      appLog('Creating support ticket: category=$category, subject=$subject');
      
      final response = await _apiService.post(
        '/business/$businessId/outlets/$outletId/support/tickets',
        data: {
          'category': category,
          'subject': subject,
          'description': description,
          'priority': priority,
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        final data = response.data;
        appLog('Create ticket response: $data');
        
        if (data['status'] == 'success' && data['data'] != null) {
          // The ticket is nested inside data.ticket
          final ticketData = data['data']['ticket'] ?? data['data'];
          appLog('Parsing ticket data: $ticketData');
          
          try {
            final ticket = SupportTicket.fromJson(ticketData);
            appLog('Successfully parsed ticket: ${ticket.id}');
            return ticket;
          } catch (parseError) {
            appLog('Error parsing ticket JSON: $parseError');
            appLog('Ticket data was: $ticketData');
            throw Exception('Failed to parse ticket data: $parseError');
          }
        } else {
          appLog('API returned non-success status: ${data['status']}');
          throw Exception(data['message'] ?? 'Failed to create support ticket');
        }
      } else {
        appLog('Invalid response code: ${response.statusCode}');
        throw Exception('Failed to create support ticket');
      }
    } on DioException catch (e) {
      appLog('Error creating support ticket: ${e.message}');
      throw Exception(e.response?.data['message'] ?? 'Failed to create support ticket');
    } catch (e) {
      appLog('Unexpected error creating support ticket: $e');
      rethrow;
    }
  }

  /// Get conversation messages for a specific ticket
  Future<Map<String, dynamic>> getTicketConversation({
    required String businessId,
    required String outletId,
    required String ticketId,
  }) async {
    try {
      appLog('Fetching ticket conversation: ticketId=$ticketId');
      
      final response = await _apiService.get(
        '/business/$businessId/outlets/$outletId/support/tickets/$ticketId/conversation',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['status'] == 'success' && data['data'] != null) {
          final responseData = data['data'];
          return {
            'messages': (responseData['messages'] as List?)
                    ?.map((e) => ConversationMessage.fromJson(e))
                    .toList() ?? [],
            'ticket': SupportTicket.fromJson(responseData['ticket']),
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to load conversation');
        }
      } else {
        throw Exception('Failed to load conversation');
      }
    } on DioException catch (e) {
      appLog('Error fetching ticket conversation: ${e.message}');
      throw Exception(e.response?.data['message'] ?? 'Failed to load conversation');
    } catch (e) {
      appLog('Unexpected error fetching ticket conversation: $e');
      rethrow;
    }
  }

  /// Reply to a support ticket
  Future<ConversationMessage> replyToTicket({
    required String businessId,
    required String outletId,
    required String ticketId,
    required String message,
  }) async {
    try {
      appLog('Replying to ticket: ticketId=$ticketId');
      
      final response = await _apiService.post(
        '/business/$businessId/outlets/$outletId/support/tickets/$ticketId/reply',
        data: {
          'message': message,
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        final data = response.data;
        if (data['status'] == 'success' && data['data'] != null) {
          final messageData = data['data']['message'];
          return ConversationMessage.fromJson(messageData);
        } else {
          throw Exception(data['message'] ?? 'Failed to send reply');
        }
      } else {
        throw Exception('Failed to send reply');
      }
    } on DioException catch (e) {
      appLog('Error replying to ticket: ${e.message}');
      throw Exception(e.response?.data['message'] ?? 'Failed to send reply');
    } catch (e) {
      appLog('Unexpected error replying to ticket: $e');
      rethrow;
    }
  }
}
