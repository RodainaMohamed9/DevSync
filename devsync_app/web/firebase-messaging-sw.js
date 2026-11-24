importScripts(
  "https://www.gstatic.com/firebasejs/9.0.0/firebase-app-compat.js"
);

importScripts(
  "https://www.gstatic.com/firebasejs/9.0.0/firebase-messaging-compat.js"
);

firebase.initializeApp({
  apiKey: "AIzaSyDKEj2ieb9o1iI8pCUwg71ys2OD1BxZtOM",
  authDomain: "devsync-t5.firebaseapp.com",
  projectId: "devsync-t5",
  storageBucket: "devsync-t5.firebasestorage.app",
  messagingSenderId: "130870403047",
  appId: "1:130870403047:web:05493cac747ea244c7a742",
  measurementId: "G-2P6GB4PFYG",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  // FCM automatically displays notification payloads.
  // Avoid displaying the same notification twice.
  if (payload.notification) {
    return;
  }

  const data = payload.data || {};

  return self.registration.showNotification(
    data.title || "DevSync",
    {
      body: data.body || "You have a new notification.",
      icon: "/icons/Icon-192.png",
      data: data,
    }
  );
});