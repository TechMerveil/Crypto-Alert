// Scripts for firebase_messaging
importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-messaging.js");

// NOTA: Estas son configuraciones simuladas con valores ficticios.
// En una aplicación real, deberías obtener las configuraciones reales
// usando Firebase CLI o la Firebase Console
firebase.initializeApp({
  apiKey: "AIzaSyAgDIUC5gOL8VsDKA9gEt7zVMolYdpjGWw",
  authDomain: "crypto-alert-demo.firebaseapp.com",
  projectId: "crypto-alert-demo",
  storageBucket: "crypto-alert-demo.appspot.com",
  messagingSenderId: "123456789012",
  appId: "1:123456789012:web:abcdefghijklmnopqrstuv",
  measurementId: "G-ABCDEFGHIJ"
});

const messaging = firebase.messaging();

// Optional background handler
messaging.onBackgroundMessage((payload) => {
  console.log("Handling background message: ", payload);

  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/favicon.ico"
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
}); 