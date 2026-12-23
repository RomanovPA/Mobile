import 'package:flutter_test/flutter_test.dart';
import 'package:post_app/main.dart';

void main() {
  test('Model Post.fromJson berhasil mem-parsing data JSON', () {
    final mockJson = {
      'userId': 1,
      'id': 101,
      'title': 'Judul Test Post',
      'body': 'Isi pesan dari unit test',
    };

    final post = Post.fromJson(mockJson);

    expect(post.userId, 1);
    expect(post.id, 101);
    expect(post.title, 'Judul Test Post');
    expect(post.body, 'Isi pesan dari unit test');
  });
}
