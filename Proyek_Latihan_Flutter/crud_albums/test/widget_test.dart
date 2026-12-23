import 'package:flutter_test/flutter_test.dart';
import 'package:crud_albums/main.dart';

void main() {
  test('Model Album.fromJson dan toJson berfungsi dengan benar', () {
    final mockJson = {
      'userId': 1,
      'id': 101,
      'title': 'Test Album CRUD',
    };

    final album = Album.fromJson(mockJson);
    expect(album.userId, 1);
    expect(album.id, 101);
    expect(album.title, 'Test Album CRUD');

    final jsonKembali = album.toJson();
    expect(jsonKembali['id'], 101);
    expect(jsonKembali['title'], 'Test Album CRUD');
  });

  test('Album.copyWith berhasil memperbarui field', () {
    const albumAwal = Album(userId: 1, id: 1, title: 'Judul Lama');
    final albumBaru = albumAwal.copyWith(title: 'Judul Baru');

    expect(albumBaru.title, 'Judul Baru');
    expect(albumBaru.id, 1);
    expect(albumBaru.userId, 1);
  });
}
