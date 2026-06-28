import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gym_app_alpha/src/models/training_plan_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> createPaymentIntent({
    required String userId,
    required int amount,
  }) async {
    try {
      final docRef = _db
          .collection('stripe_customers')
          .doc(userId)
          .collection('payments')
          .doc();
      await docRef.set({'amount': amount, 'currency': 'usd'});
      return docRef.id;
    } catch (e, stackTrace) {
      // 🛡️ Sentinel: Securely log the original error and prevent sensitive DB structures from leaking
      log('Error creating payment intent', error: e, stackTrace: stackTrace);
      throw Exception('Failed to process request. Please try again later.');
    }
  }

  Future<void> saveTrainingPlan(TrainingPlan trainingPlan) async {
    try {
      await _db.collection('training_plans').doc(trainingPlan.id).set({
        'name': trainingPlan.name,
        'trainerId': trainingPlan.trainerId,
        'athleteId': trainingPlan.athleteId,
        'exercises': trainingPlan.exercises
            .map(
              (e) => {
                'name': e.name,
                'sets': e.sets,
                'reps': e.reps,
                'notes': e.notes,
              },
            )
            .toList(),
      });
    } catch (e, stackTrace) {
      // 🛡️ Sentinel: Securely log the original error and prevent sensitive DB structures from leaking
      log('Error saving training plan', error: e, stackTrace: stackTrace);
      throw Exception('Failed to save data. Please try again later.');
    }
  }

  Future<TrainingPlan?> getTrainingPlan(String id) async {
    try {
      final doc = await _db.collection('training_plans').doc(id).get();
      if (doc.exists) {
        final data = doc.data()!;
        return TrainingPlan(
          id: id,
          name: data['name'],
          trainerId: data['trainerId'],
          athleteId: data['athleteId'],
          exercises: (data['exercises'] as List)
              .map(
                (e) => Exercise(
                  name: e['name'],
                  sets: e['sets'],
                  reps: e['reps'],
                  notes: e['notes'],
                ),
              )
              .toList(),
        );
      }
      return null;
    } catch (e, stackTrace) {
      // 🛡️ Sentinel: Securely log the original error and prevent sensitive DB structures from leaking
      log('Error retrieving training plan', error: e, stackTrace: stackTrace);
      throw Exception('Failed to load data. Please try again later.');
    }
  }
}
