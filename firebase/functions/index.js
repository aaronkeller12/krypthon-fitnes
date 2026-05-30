/**
 * KRYPTHON FITNESS — Cloud Functions
 * Despliega con: firebase deploy --only functions
 *
 * Requiere: firebase-admin, firebase-functions
 * npm install en /firebase/functions antes de deploy
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

/**
 * Escucha nuevos documentos en /notifications
 * y los despacha via FCM al token del receptor.
 */
exports.sendPushNotification = functions.firestore
  .document('notifications/{notifId}')
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const { toUid, title, body } = data;

    try {
      // Get recipient's FCM token
      const userDoc = await db.collection('users').doc(toUid).get();
      if (!userDoc.exists) {
        console.log(`User ${toUid} not found`);
        return null;
      }

      const token = userDoc.data().fcmToken;
      if (!token) {
        console.log(`No FCM token for user ${toUid}`);
        return null;
      }

      // Send push
      await messaging.send({
        token,
        notification: { title, body },
        android: {
          priority: 'high',
          notification: {
            channelId: 'krypthon_high',
            sound: 'default',
          },
        },
        apns: {
          payload: {
            aps: { sound: 'default', badge: 1 },
          },
        },
        data: data.data || {},
      });

      // Mark as delivered
      await snap.ref.update({ delivered: true, deliveredAt: new Date().toISOString() });
      console.log(`Notification sent to ${toUid}`);
      return null;
    } catch (error) {
      console.error('Error sending notification:', error);
      return null;
    }
  });

/**
 * Envía notificación cuando el admin asigna una nueva rutina.
 */
exports.onRoutineCreated = functions.firestore
  .document('routines/{routineId}')
  .onCreate(async (snap) => {
    const routine = snap.data();
    const { studentUid, title } = routine;

    await db.collection('notifications').add({
      toUid: studentUid,
      title: '💪 Nueva Rutina Asignada',
      body: `Tu entrenador te asignó: ${title}`,
      data: { type: 'routine', routineId: snap.id },
      sentAt: new Date().toISOString(),
      delivered: false,
    });
  });

/**
 * Envía notificación cuando el admin asigna un plan nutricional.
 */
exports.onNutritionPlanCreated = functions.firestore
  .document('nutrition/{planId}')
  .onCreate(async (snap) => {
    const plan = snap.data();
    const { studentUid, title } = plan;

    await db.collection('notifications').add({
      toUid: studentUid,
      title: '🥗 Nuevo Plan Nutricional',
      body: `Tu entrenador te asignó: ${title}`,
      data: { type: 'nutrition', planId: snap.id },
      sentAt: new Date().toISOString(),
      delivered: false,
    });
  });

/**
 * Notifica al admin cuando un alumno hace check-in.
 */
exports.onProgressCheckIn = functions.firestore
  .document('progress/{progressId}')
  .onCreate(async (snap) => {
    const record = snap.data();
    const { studentUid } = record;

    // Get student name
    const studentDoc = await db.collection('users').doc(studentUid).get();
    const studentName = studentDoc.exists ? studentDoc.data().name : 'Un alumno';

    // Find admin
    const admins = await db.collection('users')
      .where('role', '==', 'admin')
      .get();

    const batch = db.batch();
    admins.forEach((adminDoc) => {
      const ref = db.collection('notifications').doc();
      batch.set(ref, {
        toUid: adminDoc.id,
        title: '📸 Check-in recibido',
        body: `${studentName} registró su progreso`,
        data: { type: 'progress', studentUid },
        sentAt: new Date().toISOString(),
        delivered: false,
      });
    });
    await batch.commit();
  });
