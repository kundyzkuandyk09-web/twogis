const admin = require("firebase-admin");
const {onDocumentCreated} = require("firebase-functions/v2/firestore");

admin.initializeApp();

exports.sendSocialNotification = onDocumentCreated(
  "users/{uid}/notifications/{notificationId}",
  async (event) => {
    const uid = event.params.uid;
    const data = event.data.data();
    const userDoc = await admin.firestore().collection("users").doc(uid).get();
    const tokens = userDoc.get("fcmTokens") || [];

    if (!tokens.length) return;

    const titleByType = {
      friend_request: "Новая заявка в друзья",
      friend_accept: "Заявка принята",
      message: "Новое сообщение",
    };

    const bodyByType = {
      friend_request: "Пользователь хочет добавить вас в друзья",
      friend_accept: "Теперь вы друзья",
      message: data.preview || "Откройте чат",
    };

    await admin.messaging().sendEachForMulticast({
      tokens,
      notification: {
        title: titleByType[data.type] || "2GIS Social",
        body: bodyByType[data.type] || "Новое событие",
      },
      data: {
        type: String(data.type || ""),
        fromUid: String(data.fromUid || ""),
        chatId: String(data.chatId || ""),
      },
    });
  },
);
