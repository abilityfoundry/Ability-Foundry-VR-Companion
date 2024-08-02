// Import the functions you need from the SDKs you need
import { initializeApp } from "firebase/app";
import { getAuth, signInWithEmailAndPassword } from "firebase/auth";
import { getFirestore, collection, query, where, getDocs } from "firebase/firestore";

// Your web app's Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyDm_Fljlgv35w4FuVC-wxM9-jooPmpW_K0",
  authDomain: "xogo-test.firebaseapp.com",
  projectId: "xogo-test",
  storageBucket: "xogo-test.appspot.com",
  messagingSenderId: "1035672669052",
  appId: "1:1035672669052:web:c2a9d42b03acc8ffc8b2f9"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);

function login() {
  const email = document.getElementById("loginEmail").value;
  const password = document.getElementById("loginPassword").value;

  signInWithEmailAndPassword(auth, email, password)
    .then((userCredential) => {
      // Logged in
      const user = userCredential.user;
      console.log("User logged in:", user);
      // Fetch user data after login
      fetchUserData(user.uid);
    })
    .catch((error) => {
      console.error("Error logging in:", error);
    });
}

async function fetchUserData(uid) {
  const q = query(collection(db, "profiles"), where("uid", "==", uid));
  const querySnapshot = await getDocs(q);
  const userDataDisplay = document.getElementById("userData");
  userDataDisplay.innerHTML = ''; // Clear previous data

  querySnapshot.forEach((doc) => {
    const data = doc.data();
    userDataDisplay.innerHTML += `<div>
      <p>Profile Name: ${data.profile_name}</p>
      <p>Settings 1: ${data.settings1}</p>
      <p>Settings 2: ${data.settings2}</p>
      <p>Created Time: ${data.created_time}</p>
    </div>`;
  });
}
