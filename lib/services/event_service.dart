import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Créer un événement
  Future<String> createEvent(EventModel event) async {
    try {
      final docRef = await _firestore.collection('events').add(event.toJson());
      return docRef.id;
    } catch (e) {
      throw 'Erreur lors de la création de l\'événement: $e';
    }
  }

  // Obtenir un événement par ID
  Future<EventModel?> getEventById(String eventId) async {
    try {
      final doc = await _firestore.collection('events').doc(eventId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return EventModel.fromJson(data);
      }
      return null;
    } catch (e) {
      throw 'Erreur lors de la récupération de l\'événement: $e';
    }
  }

  // Obtenir les événements de l'utilisateur
  Future<List<EventModel>> getUserEvents(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .where('attendees', arrayContains: userId)
          .orderBy('startDate', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EventModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la récupération des événements: $e';
    }
  }

  // Obtenir les événements publics
  Future<List<EventModel>> getPublicEvents() async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .where('isPublic', isEqualTo: true)
          .where('startDate', isGreaterThan: Timestamp.now())
          .orderBy('startDate')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EventModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la récupération des événements publics: $e';
    }
  }

  // Rechercher des événements
  Future<List<EventModel>> searchEvents(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _firestore
          .collection('events')
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThan: '$query\uf8ff')
          .where('isPublic', isEqualTo: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EventModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la recherche d\'événements: $e';
    }
  }

  // Participer à un événement
  Future<void> attendEvent(String eventId, String userId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'attendees': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw 'Erreur lors de la participation à l\'événement: $e';
    }
  }

  // Annuler la participation
  Future<void> cancelAttendance(String eventId, String userId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'attendees': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw 'Erreur lors de l\'annulation de participation: $e';
    }
  }

  // Inviter à un événement
  Future<void> inviteToEvent(String eventId, List<String> userIds) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'invited': FieldValue.arrayUnion(userIds),
      });
    } catch (e) {
      throw 'Erreur lors de l\'invitation: $e';
    }
  }

  // Mettre à jour un événement
  Future<void> updateEvent(String eventId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('events').doc(eventId).update(updates);
    } catch (e) {
      throw 'Erreur lors de la mise à jour de l\'événement: $e';
    }
  }

  // Supprimer un événement
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).delete();
    } catch (e) {
      throw 'Erreur lors de la suppression de l\'événement: $e';
    }
  }

  // Obtenir les participants d'un événement
  Future<List<UserModel>> getEventAttendees(String eventId) async {
    try {
      final event = await getEventById(eventId);
      if (event == null) return [];

      List<UserModel> attendees = [];
      for (String attendeeId in event.attendees) {
        final userDoc =
            await _firestore.collection('users').doc(attendeeId).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          userData['id'] = userDoc.id;
          attendees.add(UserModel.fromJson(userData));
        }
      }

      return attendees;
    } catch (e) {
      throw 'Erreur lors de la récupération des participants: $e';
    }
  }

  // Vérifier si l'utilisateur participe
  Future<bool> isAttending(String eventId, String userId) async {
    try {
      final event = await getEventById(eventId);
      return event?.attendees.contains(userId) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Vérifier si l'utilisateur est invité
  Future<bool> isInvited(String eventId, String userId) async {
    try {
      final event = await getEventById(eventId);
      return event?.invited.contains(userId) ?? false;
    } catch (e) {
      return false;
    }
  }
}
