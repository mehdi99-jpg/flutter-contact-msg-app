class Message {
  final int id;
  final int contactID;
  final DateTime dateTime;
  final String type; // 'sent' or 'received'
  final String message;
  bool selected;

  Message({
    required this.id,
    required this.contactID,
    required this.dateTime,
    required this.type,
    required this.message,
    this.selected = false,
  });

  Message.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        contactID = (json['contactID'] as num).toInt(),
        dateTime = DateTime.parse(json['date'] as String),
        type = (json['type'] as String?) ?? 'sent',
        message = (json['message'] as String?) ?? '',
        selected = false;

  Map<String, dynamic> toJson() => {
        'id': id,
        'contactID': contactID,
        'message': message,
        'type': type,
        'date': dateTime.toString(),
      };
}
