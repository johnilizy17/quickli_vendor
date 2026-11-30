import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../models/support_ticket.dart';
import '../../../services/support_tickets_api_service.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../utils/app_logger.dart';
import '../../../store/support_tickets_store.dart';

class HelpSupportController extends GetxController {
  late final SupportTicketsApiService _supportApi;
  final store = SupportTicketsStore.to;
  
  @override
  void onInit() {
    super.onInit();
    _supportApi = SupportTicketsApiService(ApiService.to);
  }
  final issueDescriptionController = TextEditingController();
  final chatMessageController = TextEditingController();
  
  final isLoading = false.obs;
  final selectedImages = <XFile>[].obs;
  final ImagePicker _picker = ImagePicker();

  // Chat messages for current ticket
  final chatMessages = <ConversationMessage>[].obs;
  final currentTicket = Rx<SupportTicket?>(null);

  // Use store for tickets list - make them observable
  List<SupportTicket> get allTickets => store.tickets;
  List<SupportTicket> get openTickets => store.openTickets;
  List<SupportTicket> get resolvedTickets => store.resolvedTickets;
  bool get isTicketsLoading => store.isLoading.value;

  @override
  void onReady() {
    super.onReady();
    // Initialize store with business and outlet IDs
    final businessId = VendorUser.businessId.value;
    final outletId = VendorUser.outletId.value;
    if (businessId.isNotEmpty && outletId.isNotEmpty) {
      store.initialize(businessId, outletId);
      store.fetchTickets();
    }
  }

  @override
  void onClose() {
    issueDescriptionController.dispose();
    chatMessageController.dispose();
    super.onClose();
  }

  /// Load support tickets from store
  Future<void> loadTickets({bool refresh = false}) async {
    await store.fetchTickets(refresh: refresh);
  }

  /// Load more tickets (pagination)
  Future<void> loadMoreTickets() async {
    await store.loadMoreTickets();
  }

  /// Load conversation for a specific ticket
  Future<void> loadTicketConversation(SupportTicket ticket) async {
    try {
      isLoading.value = true;
      currentTicket.value = ticket;
      chatMessages.clear();

      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;

      if (businessId.isEmpty || outletId.isEmpty) {
        throw Exception('Business ID or Outlet ID not found');
      }

      final conversation = await _supportApi.getTicketConversation(
        businessId: businessId,
        outletId: outletId,
        ticketId: ticket.id,
      );

      chatMessages.value = conversation['messages'] as List<ConversationMessage>;
      currentTicket.value = conversation['ticket'] as SupportTicket;

    } catch (e) {
      appLog('Error loading conversation: $e');
      Get.snackbar('Error', 'Failed to load conversation');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        selectedImages.add(image);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture image');
    }
  }

  Future<void> pickImagesFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      selectedImages.addAll(images);
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick images');
    }
  }

  void removeImage(int index) {
    selectedImages.removeAt(index);
  }

  void reportIssue(String category) {
    Get.toNamed('/help-support/report-issue', arguments: category);
  }

  Future<void> submitTicket() async {
    final category = Get.arguments as String? ?? 'other';
    
    if (issueDescriptionController.text.isEmpty) {
      Get.snackbar('Error', 'Please describe the issue');
      return;
    }

    try {
      isLoading.value = true;

      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;

      if (businessId.isEmpty || outletId.isEmpty) {
        throw Exception('Business ID or Outlet ID not found');
      }

      final ticket = await _supportApi.createSupportTicket(
        businessId: businessId,
        outletId: outletId,
        category: category,
        subject: getCategoryName(category),
        description: issueDescriptionController.text,
        priority: 'medium',
      );

      // Add ticket to store
      store.addTicket(ticket);

      // Clear form
      issueDescriptionController.clear();
      selectedImages.clear();
      
      // Navigate back FIRST
      Get.back();
      
      // Show success message after navigation
      Future.delayed(const Duration(milliseconds: 300), () {
        Get.showSnackbar(
          GetSnackBar(
            message: 'Support ticket created successfully',
            backgroundColor: Colors.green.shade100,
            messageText: Text(
              'Support ticket created successfully',
              style: TextStyle(color: Colors.green.shade900),
            ),
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(16),
            borderRadius: 8,
          ),
        );
      });
    } on DioException catch (e) {
      appLog('DioException submitting ticket: ${e.response?.data}');
      
      // Extract backend error message from response
      String backendMessage = '';
      if (e.response?.data is Map && e.response?.data['message'] != null) {
        backendMessage = e.response!.data['message'].toString();
      }
      
      // Check for specific backend error messages
      final errorLower = backendMessage.toLowerCase();
      String userMessage = 'Failed to create support ticket. Please try again.';
      
      if (errorLower.contains('can\'t open a new ticket') || 
          errorLower.contains('cannot open a new ticket')) {
        userMessage = 'You have an open ticket. Please wait before creating another one.';
      } else if (errorLower.contains('invalid category')) {
        userMessage = 'Invalid category selected. Please try again.';
      } else if (backendMessage.isNotEmpty) {
        // Use the backend message if it's available and not generic
        userMessage = backendMessage;
      }
      
      Get.snackbar(
        'Error',
        userMessage,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      appLog('Error submitting ticket: $e');
      
      // Extract the actual error message
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }
      
      Get.snackbar(
        'Error',
        errorMessage.isNotEmpty ? errorMessage : 'Failed to create support ticket',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage() async {
    if (chatMessageController.text.isEmpty || currentTicket.value == null) return;

    final messageText = chatMessageController.text;
    chatMessageController.clear();

    // Optimistically add message
    final tempMessage = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: messageText,
      sender: VendorUser.userId.value,
      senderType: 'outlet',
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
    chatMessages.add(tempMessage);

    try {
      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;

      if (businessId.isEmpty || outletId.isEmpty) {
        throw Exception('Business ID or Outlet ID not found');
      }

      final sentMessage = await _supportApi.replyToTicket(
        businessId: businessId,
        outletId: outletId,
        ticketId: currentTicket.value!.id,
        message: messageText,
      );

      // Replace temp message with real one
      final index = chatMessages.indexWhere((m) => m.id == tempMessage.id);
      if (index != -1) {
        chatMessages[index] = sentMessage;
      }
    } catch (e) {
      appLog('Error sending message: $e');
      // Remove temp message on error
      chatMessages.removeWhere((m) => m.id == tempMessage.id);
      Get.snackbar('Error', 'Failed to send message');
    }
  }

  void openChat() {
    // Open report issue with 'other' category
    reportIssue('other');
  }

  void callSupport() {
    // Open report issue with 'other' category
    reportIssue('other');
  }

  String getCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'payout':
        return 'Payment/Payout';
      case 'payment':
        return 'Payment/Payout';
      case 'order':
        return 'Order Issue';
      case 'delivery':
        return 'Delivery Issue';
      case 'product':
        return 'Product Issue';
      case 'technical':
        return 'Technical';
      case 'account':
        return 'Account';
      case 'other':
        return 'Other';
      default:
        return 'Issue';
    }
  }

  String getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return 'Under review';
      case 'in_progress':
        return 'In progress';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return status;
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
