const functions = require('firebase-functions');
const admin = require('firebase-admin');
const sgMail = require('@sendgrid/mail');
admin.initializeApp();

const SENDGRID_API_KEY = functions.config().SENDGRID_API_KEY
const VERIFIED_SENDER_EMAIL = functions.config().sendgrid.sender_email;
sgMail.setApiKey(SENDGRID_API_KEY);

// Cloud Function to send a login request email with the approval link
exports.loginRequest = functions.https.onRequest((req, res) => {
    const email = req.body.email;

    // Validate email
    if (!email) {
        return res.status(400).send('Email is required.');
    }

    // Generate a unique login token
    const loginToken = Math.random().toString(36).substring(2);

    // Store the token in Firestore
    const expirationTime = Date.now() + 300000;  // Token expires after 5 minutes
    admin.firestore().collection('loginSessions').doc(loginToken).set({
        email: email,
        approved: false,
        expirationTime: expirationTime
    });

    // Create the approval link
    const approvalLink = `https://approvelogin-pqqffneoia-uc.a.run.app?token=${loginToken}`;

    // Send approval link via SendGrid
    const msg = {
        to: email,
        from: VERIFIED_SENDER_EMAIL,  // Use a verified sender email
        subject: 'Approve Your Login',
        text: `Click the link to approve your login: ${approvalLink}`,
        html: `<p>Click the link to approve your login: <a href="${approvalLink}">Approve Login</a></p>`
    };

    // Send the email and return response
    sgMail.send(msg).then(() => {
        res.status(200).send({ message: 'Login request sent.', loginToken }); // Return the loginToken
    }).catch(error => {
        console.error('Error sending approval link:', error);
        res.status(500).send('Error sending approval link: ' + error.message);
    });
});

// Cloud Function to handle login approval
exports.approveLogin = functions.https.onRequest(async (req, res) => {
    const token = req.query.token;  // Get the token from the URL

    if (!token) {
        return res.status(400).send("Token is required.");
    }

    // Retrieve the login session from Firestore
    const sessionRef = admin.firestore().collection('loginSessions').doc(token);
    const sessionDoc = await sessionRef.get();

    if (!sessionDoc.exists) {
        console.error("Invalid token:", token);
        return res.status(400).send("Invalid or expired token.");
    }

    const sessionData = sessionDoc.data();

    // Check if the token has expired
    if (Date.now() > sessionData.expirationTime) {
        console.error("Token expired for:", token);
        return res.status(400).send("Token has expired.");
    }

    // Mark the session as approved
    await sessionRef.update({ approved: true });

    // Inform the user in the browser
    res.status(200).send('Login approved. You can now return to the app.');
});

// Callable Cloud Function to get the custom token
// Callable Cloud Function to get the custom token
exports.getCustomToken = functions.https.onCall(async (data, context) => {
    console.log('Received data:', data);

    let token = data.token;

    // If 'token' is not found directly, check if it's nested under 'data'
    if (!token && data.data && data.data.token) {
        token = data.data.token;
        console.log('Token found in nested data:', token);
    }

    if (!token) {
        console.error('Token is missing in received data:', data);
        throw new functions.https.HttpsError('invalid-argument', 'Token is required.');
    }

    // Retrieve the login session from Firestore
    const sessionRef = admin.firestore().collection('loginSessions').doc(token);
    const sessionDoc = await sessionRef.get();

    if (!sessionDoc.exists) {
        throw new functions.https.HttpsError('not-found', 'Invalid or expired token.');
    }

    const sessionData = sessionDoc.data();

    // Check if the token has expired or not approved
    if (Date.now() > sessionData.expirationTime || !sessionData.approved) {
        throw new functions.https.HttpsError('failed-precondition', 'Session not approved or expired.');
    }

    const email = sessionData.email;

    try {
        // Check if the user exists; create if not
        let userRecord;
        let isNewUser = false;

        try {
            userRecord = await admin.auth().getUserByEmail(email);
            console.log(`User found for email: ${email}`);
        } catch (error) {
            if (error.code === 'auth/user-not-found') {
                // Create new user
                console.log(`No user found for email: ${email}, creating new user.`);
                userRecord = await admin.auth().createUser({ email });
                isNewUser = true;
                console.log(`User created successfully for email: ${email}`);
            } else {
                throw error;
            }
        }

        // If new user, create a Firestore document
        if (isNewUser) {
            const clientId = userRecord.uid;
            const clientAccountRef = admin.firestore().collection('client_accounts').doc(clientId);

            await clientAccountRef.set({
                email: email,
                aac_data: {},
                game_data: {},
                nickname: ''
            });

            console.log(`Created client account document for user ID: ${clientId}`);
        }

        // Generate a custom auth token
        const customToken = await admin.auth().createCustomToken(userRecord.uid);

        // Return the custom token
        return { customToken };
    } catch (error) {
        console.error('Error during login or registration:', error);
        throw new functions.https.HttpsError('internal', 'Error during login or registration: ' + error.message);
    }
});

