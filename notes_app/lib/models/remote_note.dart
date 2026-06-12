/// DTO for a note coming from the remote REST API
/// (https://jsonplaceholder.typicode.com/posts).
///
/// Demonstrates JSON deserialization into a plain Dart model. The repository
/// converts instances of this class into local Drift rows when importing.
class RemoteNote {
  const RemoteNote({
    required this.id,
    required this.title,
    required this.body,
  });

  final int id;
  final String title;
  final String body;

  factory RemoteNote.fromJson(Map<String, dynamic> json) {
    return RemoteNote(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'body': body};
}
