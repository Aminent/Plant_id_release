// src/firebase.js
import { initializeApp } from "firebase/app";
import { getFirestore } from "firebase/firestore";
import { getAuth } from "firebase/auth";
import { getStorage } from "firebase/storage";

// ✅ Utilise la bonne config Web ici :
const firebaseConfig = {
  apiKey: "AIzaSyBL13iY93B_QuSJrZDb-W30oNGpc3PSvJo",
  authDomain: "plant-project-cbe9c.firebaseapp.com",
  projectId: "plant-project-cbe9c",
  storageBucket: "plant-project-cbe9c.appspot.com", 
  messagingSenderId: "109163971154",
  appId: "1:109163971154:web:4835d5a85a72962a79158b",
  measurementId: "G-PG8KTSCCKM"
};

const app = initializeApp(firebaseConfig);

// 👉 Tu peux ignorer getAnalytics dans un dashboard React
export const db = getFirestore(app);
export const auth = getAuth(app);
export const storage = getStorage(app);