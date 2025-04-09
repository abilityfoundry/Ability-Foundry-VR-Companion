//const functions = require('firebase-functions');
const admin = require('firebase-admin');
const sgMail = require('@sendgrid/mail');
admin.initializeApp();

sgMail.setApiKey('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'); // Replace with your SendGrid API Key
const functions = require('firebase-functions/v2');
const functionsV1 = require("firebase-functions/v1");
const logger = require('firebase-functions/logger');
const emailSender = "noreply@playxogo.com";
const { onDocumentCreated } = require('firebase-functions/v2/firestore');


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
        from: emailSender,  // Use a verified sender email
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
                nickname: '',
                gender: null,
                date_of_birth: null,
                description: null,
                avatar_url: null,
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




// Callable Cloud Function to send a subscription request
exports.subscribeRequest = functions.https.onCall(async (request) => {
    // Verify that the caretaker is authenticated
    const auth = request.auth;
    if (!auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }

    const caretakerUid = auth.uid;
    const clientEmail = request.data.email;

    // Validate clientEmail
    if (!clientEmail) {
        throw new functions.https.HttpsError('invalid-argument', 'Client email is required.');
    }

    // Generate a unique token
    const subscribeToken = Math.random().toString(36).substring(2);

    // Store the session in Firestore
    const expirationTime = Date.now() + 300000; // Token expires after 5 minutes
    await admin.firestore().collection('subscribeSessions').doc(subscribeToken).set({
        caretakerUid: caretakerUid,
        clientEmail: clientEmail,
        approved: false,
        expirationTime: expirationTime
    });

    // Create the approval link
    const approvalLink = `https://approvesubscribe-pqqffneoia-uc.a.run.app?token=${subscribeToken}`;

    // Send approval link via SendGrid
    const msg = {
        to: clientEmail,
        from: emailSender, // Use a verified sender email
        subject: 'Approve Subscription Request',
        text: `Hello,

A caretaker has requested to subscribe to notifications for you. If you approve, please click the link below:

${approvalLink}

If you did not expect this email, you can ignore it.

Thank you.`,
        html: `<p>Hello,</p>
<p>A caretaker has requested to subscribe to notifications for you. If you approve, please click the link below:</p>
<p><a href="${approvalLink}">Approve Subscription</a></p>
<p>If you did not expect this email, you can ignore it.</p>
<p>Thank you.</p>`
    };

    try {
        await sgMail.send(msg);
        return { message: 'Subscription request sent.' };
    } catch (error) {
        logger.error('Error sending approval link:', error);
        throw new functions.https.HttpsError('internal', 'Error sending approval link: ' + error.message);
    }
});

// Import FieldValue for array operations
const { FieldValue } = require('firebase-admin').firestore;

// Cloud Function to handle subscription approval
exports.approveSubscribe = functions.https.onRequest(async (request, response) => {
    const token = request.query.token;

    if (!token) {
        return response.status(400).send("Token is required.");
    }

    // Retrieve the subscription session from Firestore
    const sessionRef = admin.firestore().collection('subscribeSessions').doc(token);
    const sessionDoc = await sessionRef.get();

    if (!sessionDoc.exists) {
        logger.error("Invalid token:", token);
        return response.status(400).send("Invalid or expired token.");
    }

    const sessionData = sessionDoc.data();

    // Check if the token has expired
    if (Date.now() > sessionData.expirationTime) {
        logger.error("Token expired for:", token);
        return response.status(400).send("Token has expired.");
    }

    // Mark the session as approved
    await sessionRef.update({ approved: true });

    const caretakerUid = sessionData.caretakerUid;
    const clientEmail = sessionData.clientEmail;

    // Get client_id from clientEmail
    const clientQuerySnapshot = await admin.firestore()
        .collection('client_accounts')
        .where('email', '==', clientEmail)
        .limit(1)
        .get();

    if (clientQuerySnapshot.empty) {
        logger.error("Client with email not found:", clientEmail);
        return response.status(400).send("Client account not found.");
    }

    const clientDoc = clientQuerySnapshot.docs[0];
    const clientId = clientDoc.id;

    // Ensure caretaker account exists
    const caretakerAccountRef = admin.firestore().collection('caretaker_accounts').doc(caretakerUid);
    const caretakerDoc = await caretakerAccountRef.get();

    if (!caretakerDoc.exists) {
        // Caretaker account does not exist, create it
        try {
            const userRecord = await admin.auth().getUser(caretakerUid);
            const caretakerEmail = userRecord.email || '';

            // Create the caretaker account document
            await caretakerAccountRef.set({
                email: caretakerEmail,
                nickname: ''
            });
        } catch (error) {
            logger.error("Error fetching caretaker's email:", error);
            return response.status(500).send("Error fetching caretaker's email.");
        }
    }

    // Check if the subscription already exists
    const subscriptionQuerySnapshot = await admin.firestore()
        .collection('subscriptions')
        .where('caretaker_id', '==', caretakerUid)
        .where('client_id', '==', clientId)
        .limit(1)
        .get();

    if (!subscriptionQuerySnapshot.empty) {
        // Subscription already exists
        response.status(200).send('Subscription already exists. You can now close this window.');
        return;
    }

    // Create a new subscription document
    const subscriptionsRef = admin.firestore().collection('subscriptions');
    await subscriptionsRef.add({
        caretaker_id: caretakerUid,
        client_id: clientId
    });

    // Inform the user in the browser
    response.status(200).send('Subscription approved. You can now close this window.');
});

// Cloud Function triggered on creation of a new task document
exports.sendTaskNotification = onDocumentCreated('tasks/{taskId}', async (event) => {
    const taskData = event.data.data();
    const taskId = event.params.taskId;
    const clientId = taskData.uid;
  
    // Get all caretakers subscribed to this client
    const subscriptionsSnapshot = await admin.firestore()
      .collection('subscriptions')
      .where('client_id', '==', clientId)
      .get();
  
    if (subscriptionsSnapshot.empty) {
      logger.info('No caretakers subscribed to this client.');
      return;
    }
  
    const caretakerIds = subscriptionsSnapshot.docs.map(doc => doc.data().caretaker_id);
  
    // Get FCM tokens for each caretaker
    let tokens = [];
  
    for (const caretakerId of caretakerIds) {
      const caretakerDoc = await admin.firestore()
        .collection('caretaker_accounts')
        .doc(caretakerId)
        .get();
  
      if (caretakerDoc.exists && caretakerDoc.data().fcm_tokens) {
        tokens = tokens.concat(caretakerDoc.data().fcm_tokens);
      }
    }
  
    if (tokens.length === 0) {
      logger.info('No tokens to send notifications to.');
      return;
    }
  
    // Create the message payload with platform-specific sound settings
    const message = {
      notification: {
        title: 'New Task Created',
        body: `A new task "${taskData.task}" has been created.`,
      },
      data: {
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        taskId: taskId,
        clientId: clientId,
      },
      android: {
        notification: {
          sound: 'default',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
          },
        },
      },
      tokens: tokens, // Include the tokens array here
    };
  
    // Send notifications to all tokens using sendMulticast
    try {
      const response = await admin.messaging().sendEachForMulticast(message);
  
      // Handle potential invalid tokens
      const failedTokens = [];
      response.responses.forEach((resp, idx) => {
        if (!resp.success) {
          logger.error('Failure sending notification to', tokens[idx], resp.error);
          if (
            resp.error.code === 'messaging/invalid-registration-token' ||
            resp.error.code === 'messaging/registration-token-not-registered'
          ) {
            // Add the invalid token to the list
            failedTokens.push(tokens[idx]);
          }
        }
      });
  
      // Remove invalid tokens from the database
      if (failedTokens.length > 0) {
        for (const caretakerId of caretakerIds) {
          await admin.firestore()
            .collection('caretaker_accounts')
            .doc(caretakerId)
            .update({
              fcm_tokens: admin.firestore.FieldValue.arrayRemove(...failedTokens),
            });
        }
      }
  
      logger.info('Notifications sent:', response);
    } catch (error) {
      logger.error('Error sending notifications:', error);
    }
  });

  exports.generateCustomToken = functions.https.onCall(async (request)  => {
    // Verify the request is authenticated and authorized
    // if (!request.auth) {
    //   throw new HttpsError('unauthenticated', 'Request not authenticated');
    // }
  
    const userId = request.data.userId;
    if (!userId) {
      throw new HttpsError('invalid-argument', 'User ID is required');
    }
  
    try {
      const customToken = await admin.auth().createCustomToken(userId);
      return { customToken };
    } catch (error) {
      logger.error('Error creating custom token:', error);
      throw new HttpsError('internal', error.message);
    }
  });


// Function to change caretaker's avatar
exports.changeAvatar = functions.https.onCall(async (request) => {
  // Verify that the user is authenticated
  if (!request.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated.');
  }

  const caretakerUid = request.auth.uid;
  const base64Image = request.data.base64Image;

  if (!base64Image) {
    throw new functions.https.HttpsError('invalid-argument', 'Image data is required.');
  }

  try {
    // Decode the Base64 image
    const buffer = Buffer.from(base64Image, 'base64');

    // Define the file path and name (store under avatars/)
    const fileName = `avatars/${caretakerUid}.jpg`;
    const file = admin.storage().bucket().file(fileName);

    // Delete old avatar if it exists
    await file.delete().catch(() => {
      // Ignore errors if the file does not exist
    });

    // Upload the image to Firebase Storage
    await file.save(buffer, {
      metadata: {
        contentType: 'image/jpeg',
      },
      resumable: false,
    });

    // Get the download URL
    const [downloadURL] = await file.getSignedUrl({
      action: 'read',
      expires: '03-01-2500',
    });

    // Update Firestore with new avatar URL
    const caretakerRef = admin.firestore().collection('caretaker_accounts').doc(caretakerUid);
    await caretakerRef.update({
      avatar_url: downloadURL,
    });

    return { avatarUrl: downloadURL };
  } catch (error) {
    console.error('Error in changeAvatar function:', error);
    throw new functions.https.HttpsError('internal', 'Error changing avatar.');
  }
});



  // Function to change client's avatar
exports.changeClientAvatar = functions.https.onCall(async (request) => {
  // Verify that the user is authenticated
  if (!request.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated.');
  }

  const caretakerUid = request.auth.uid;
  const clientUid = request.data.clientUid;
  const base64Image = request.data.base64Image;

  if (!clientUid || !base64Image) {
    throw new functions.https.HttpsError('invalid-argument', 'Client UID and image data are required.');
  }

  try {
    // Check if the caretaker is subscribed to the client
    const subscriptionsRef = admin.firestore().collection('subscriptions');
    const subscriptionSnapshot = await subscriptionsRef
      .where('caretaker_id', '==', caretakerUid)
      .where('client_id', '==', clientUid)
      .limit(1)
      .get();

    if (subscriptionSnapshot.empty) {
      throw new functions.https.HttpsError('permission-denied', 'Caretaker is not subscribed to this client.');
    }

    // Decode the Base64 image
    const buffer = Buffer.from(base64Image, 'base64');

    // Define the file path and name (store under avatars/)
    const fileName = `avatars/${clientUid}.jpg`;
    const file = admin.storage().bucket().file(fileName);

    // Delete old avatar if it exists
    await file.delete().catch(() => {
      // Ignore errors if the file does not exist
    });

    // Upload the image to Firebase Storage
    await file.save(buffer, {
      metadata: {
        contentType: 'image/jpeg',
      },
      resumable: false,
    });

    // Get the download URL
    const [downloadURL] = await file.getSignedUrl({
      action: 'read',
      expires: '03-01-2500',
    });

    // Update Firestore with new avatar URL
    const clientRef = admin.firestore().collection('client_accounts').doc(clientUid);
    await clientRef.update({
      avatar_url: downloadURL,
    });

    return { avatarUrl: downloadURL };
  } catch (error) {
    console.error('Error in changeClientAvatar function:', error);
    throw new functions.https.HttpsError('internal', 'Error changing client avatar.');
  }
});


// Triggered when a new user is created in Firebase Authentication
exports.sendWelcomeEmail = functionsV1.auth.user().onCreate(async (user) => {
  const email = user.email;
  const displayName = user.displayName || 'User';

  if (!email) {
    console.log('No email available for new user. Skipping welcome email.');
    return;
  }

  // Compose the welcome email
  const msg = {
    to: email,
    from: emailSender, // Use a verified sender email
    subject: 'Welcome to XOGO!',
    text: `Hi ${displayName},\n\nWelcome to XOGO! We're excited to have you on board.\n\nBest Regards,\nThe XOGO Team`,
    html: `
      <p>Hi ${displayName},</p>
      <p>Welcome to <strong>XOGO</strong>! We're excited to have you on board.</p>
      <p>Best Regards,<br/>The XOGO Team</p>
    `,
  };

  try {
    await sgMail.send(msg);
    console.log(`Welcome email sent to ${email}`);
  } catch (error) {
    console.error('Error sending welcome email:', error);
  }
});