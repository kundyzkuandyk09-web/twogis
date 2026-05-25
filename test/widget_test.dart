import 'package:flutter_test/flutter_test.dart';
import 'package:twogis/models/user_model.dart';

void main() {
  test('UserModel parses Firestore-like maps safely', () {
    final user = UserModel.fromMap('u1', {
      'username': 'Aigerim',
      'email': 'aigerim@example.com',
      'friendsCount': 2,
      'friends': ['u2', 'u3'],
      'incomingRequests': ['u4'],
      'outgoingRequests': ['u5'],
      'isOnline': true,
      'locationSharingEnabled': false,
    });

    expect(user.uid, 'u1');
    expect(user.username, 'Aigerim');
    expect(user.friends, ['u2', 'u3']);
    expect(user.isOnline, isTrue);
  });
}
