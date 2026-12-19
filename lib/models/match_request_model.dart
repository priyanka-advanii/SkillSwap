class MatchRequestModel {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String status; // 'pending', 'accepted', 'declined'

  MatchRequestModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'status': status,
    };
  }

  factory MatchRequestModel.fromMap(Map<String, dynamic> map) {
    return MatchRequestModel(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      receiverId: map['receiverId'] ?? '',
      status: map['status'] ?? 'pending',
    );
  }
}