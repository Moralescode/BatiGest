const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendNotificationOnNewMessage = functions.firestore
    .document("chats/{chatId}/messages/{messageId}")
    .onCreate(async (snapshot, context) => {
      const message = snapshot.data();
      const recipientId = message.receiverId;

      const userDoc = await admin.firestore().collection("users").doc(recipientId).get();
      const fcmToken = userDoc.data().fcmToken;

      if (fcmToken) {
        const payload = {
          notification: {
            title: `New message from ${message.senderName}`,
            body: message.message || "Image",
            sound: "default",
          },
          data: {
            chatId: context.params.chatId,
          },
        };

        try {
          await admin.messaging().sendToDevice(fcmToken, payload);
          console.log("Notification sent successfully");
        } catch (error) {
          console.error("Error sending notification:", error);
        }
      }
    });