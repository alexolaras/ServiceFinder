import '../domain/entities/conversation_entity.dart';
import '../domain/entities/message_entity.dart';

class MockMessagesData {
  static final List<ConversationEntity> conversations = [
    ConversationEntity(
      id: 'c1',
      providerId: '1',
      providerName: 'Sarah Johnson',
      providerSpecialty: 'Master Plumber',
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=400',
      lastMessage: 'I can be there at 2 PM tomorrow. Does that work for you?',
      lastMessageTime: DateTime(2026, 3, 19, 10, 30),
      unreadCount: 2,
      isOnline: true,
      messages: [
        MessageEntity(
          id: 'm1',
          conversationId: 'c1',
          senderId: 'user',
          text: 'Hi Sarah, I need help with a leaking pipe in my bathroom.',
          timestamp: DateTime(2026, 3, 19, 9, 15),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm2',
          conversationId: 'c1',
          senderId: 'sarah',
          text:
              'Hi! I can definitely help you with that. Can you send me a photo of the leak?',
          timestamp: DateTime(2026, 3, 19, 9, 20),
          isFromUser: false,
        ),
        MessageEntity(
          id: 'm3',
          conversationId: 'c1',
          senderId: 'user',
          text: "Sure, here you go. It's been leaking for 2 days now.",
          timestamp: DateTime(2026, 3, 19, 9, 25),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm4',
          conversationId: 'c1',
          senderId: 'sarah',
          text: 'I can be there at 2 PM tomorrow. Does that work for you?',
          timestamp: DateTime(2026, 3, 19, 10, 30),
          isFromUser: false,
        ),
      ],
    ),
    ConversationEntity(
      id: 'c2',
      providerId: '3',
      providerName: 'Jennifer Lee',
      providerSpecialty: 'Professional Cleaner',
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400',
      lastMessage: 'Thank you! Looking forward to cleaning your home.',
      lastMessageTime: DateTime(2026, 3, 18, 16, 45),
      unreadCount: 0,
      isOnline: false,
      messages: [
        MessageEntity(
          id: 'm5',
          conversationId: 'c2',
          senderId: 'user',
          text: 'Hi Jennifer, I saw you have great reviews for deep cleaning.',
          timestamp: DateTime(2026, 3, 18, 15, 30),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm6',
          conversationId: 'c2',
          senderId: 'jennifer',
          text:
              'Thank you! Yes, I specialize in deep cleaning. What size is your home?',
          timestamp: DateTime(2026, 3, 18, 15, 45),
          isFromUser: false,
        ),
        MessageEntity(
          id: 'm7',
          conversationId: 'c2',
          senderId: 'user',
          text: "It's a 2-bedroom apartment, about 1000 sq ft.",
          timestamp: DateTime(2026, 3, 18, 16, 0),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm8',
          conversationId: 'c2',
          senderId: 'jennifer',
          text:
              'Perfect! That would be \$150 for a deep clean. Would you like to book for next Tuesday?',
          timestamp: DateTime(2026, 3, 18, 16, 15),
          isFromUser: false,
        ),
        MessageEntity(
          id: 'm9',
          conversationId: 'c2',
          senderId: 'user',
          text: 'Yes, that sounds great! See you then.',
          timestamp: DateTime(2026, 3, 18, 16, 30),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm10',
          conversationId: 'c2',
          senderId: 'jennifer',
          text: 'Thank you! Looking forward to cleaning your home.',
          timestamp: DateTime(2026, 3, 18, 16, 45),
          isFromUser: false,
        ),
      ],
    ),
    ConversationEntity(
      id: 'c3',
      providerId: '4',
      providerName: 'Robert Garcia',
      providerSpecialty: 'Master Carpenter',
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400',
      lastMessage: 'The cabinets look amazing! Thanks again.',
      lastMessageTime: DateTime(2026, 3, 15, 14, 20),
      unreadCount: 0,
      isOnline: false,
      messages: [
        MessageEntity(
          id: 'm11',
          conversationId: 'c3',
          senderId: 'user',
          text:
              'Hi Robert, the custom cabinets you built are absolutely beautiful!',
          timestamp: DateTime(2026, 3, 15, 14, 0),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm12',
          conversationId: 'c3',
          senderId: 'robert',
          text:
              "I'm so glad you're happy with them! It was a pleasure working on your project.",
          timestamp: DateTime(2026, 3, 15, 14, 10),
          isFromUser: false,
        ),
        MessageEntity(
          id: 'm13',
          conversationId: 'c3',
          senderId: 'user',
          text: 'The cabinets look amazing! Thanks again.',
          timestamp: DateTime(2026, 3, 15, 14, 20),
          isFromUser: true,
        ),
      ],
    ),
    ConversationEntity(
      id: 'c4',
      providerId: '2',
      providerName: 'Marcus Thompson',
      providerSpecialty: 'Licensed Electrician',
      providerAvatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
      lastMessage: 'The panel upgrade is complete. Everything is working perfectly.',
      lastMessageTime: DateTime(2026, 3, 10, 11, 30),
      unreadCount: 0,
      isOnline: false,
      messages: [
        MessageEntity(
          id: 'm14',
          conversationId: 'c4',
          senderId: 'user',
          text: "Hey Marcus, how's the panel upgrade going?",
          timestamp: DateTime(2026, 3, 10, 10, 0),
          isFromUser: true,
        ),
        MessageEntity(
          id: 'm15',
          conversationId: 'c4',
          senderId: 'marcus',
          text: 'Almost done! Just doing final checks now.',
          timestamp: DateTime(2026, 3, 10, 11, 0),
          isFromUser: false,
        ),
        MessageEntity(
          id: 'm16',
          conversationId: 'c4',
          senderId: 'marcus',
          text: 'The panel upgrade is complete. Everything is working perfectly.',
          timestamp: DateTime(2026, 3, 10, 11, 30),
          isFromUser: false,
        ),
      ],
    ),
  ];

  static List<MessageEntity> getMessages(String conversationId) {
    final conv = conversations.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => conversations.first,
    );
    return List.from(conv.messages);
  }

  /// Formats a conversation timestamp the same way as the Figma design:
  /// - Same day → "10:30 AM"
  /// - Yesterday → "Yesterday"
  /// - Older → "Mar 15"
  static String formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inHours < 24) {
      return formatMessageTime(time);
    } else if (diff.inDays < 2) {
      return 'Yesterday';
    } else {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return '${months[time.month - 1]} ${time.day}';
    }
  }

  /// Formats a message timestamp as "10:30 AM".
  static String formatMessageTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
