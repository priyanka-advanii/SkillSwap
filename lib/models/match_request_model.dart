class MatchRequestModel {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String message; // quick intro message written by the sender
  final String status; // 'pending', 'accepted', 'declined'
  final int createdAt; // milliseconds since epoch

  MatchRequestModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    this.receiverName = '',
    this.message = '',
    required this.status,
    this.createdAt = 0,
  });

  bool involves(String uid) => senderId == uid || receiverId == uid;

  String otherId(String me) => me == senderId ? receiverId : senderId;

  String otherName(String me) {
    final n = me == senderId ? receiverName : senderName;
    return n.isEmpty ? 'Skill Peer' : n;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'message': message,
      'status': status,
      'createdAt': createdAt,
      'participants': [senderId, receiverId],
    };
  }

  factory MatchRequestModel.fromMap(Map<String, dynamic> map) {
    return MatchRequestModel(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      receiverId: map['receiverId'] ?? '',
      receiverName: map['receiverName'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}
