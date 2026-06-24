
class Attachment {
  final String id;
  final String name;
  final String description;
  final String url;
  final String type;
  final int sizeBytes;
  final int uploadedAt;

  Attachment({
    required this.id,
    required this.name,
    required this.description,
    required this.url,
    required this.type,
    required this.sizeBytes,
    required this.uploadedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'url': url,
    'type': type,
    'sizeBytes': sizeBytes,
    'uploadedAt': uploadedAt,
  };

  factory Attachment.fromMap(Map<String, dynamic> map) => Attachment(
    id: map['id'] ?? '',
    name: map['name'] ?? 'Unknown',
    description: map['description'] ?? '',
    url: map['url'] ?? '',
    type: map['type'] ?? 'file',
    sizeBytes: map['sizeBytes'] ?? 0,
    uploadedAt: map['uploadedAt'] ?? 0,
  );
}

