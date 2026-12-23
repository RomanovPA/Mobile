import 'package:flutter_test/flutter_test.dart';
import 'package:send_data/main.dart';

void main() {
  test('Model Album.fromJson berhasil parsing JSON', () {
    final mockJson = {'id': 1, 'title': 'Test Album'};
    final album = Album.fromJson(mockJson);
    expect(album.id, 1);
    expect(album.title, 'Test Album');
  });
}
