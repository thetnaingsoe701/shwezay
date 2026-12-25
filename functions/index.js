// Zaeelink server functions. Deployed by .github/workflows/deploy-firebase.yml.
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { setGlobalOptions } = require('firebase-functions/v2');
const admin = require('firebase-admin');
const crypto = require('crypto');

admin.initializeApp();
setGlobalOptions({ region: 'asia-southeast1', maxInstances: 2 });

// Must match adminEmail in lib/data/cloud.dart and isAdmin() in firestore.rules.
const ADMIN_EMAIL = 'thetnaingsoe701@gmail.com';
// No 0/o, 1/l/i: easy to read out over the phone.
const CHARS = 'abcdefghjkmnpqrstuvwxyz23456789';

/**
 * Admin only. Gives a user a new temporary password.
 * data.uid: the account's id (a seller's shop id), or
 * data.login: the account's login email (a phone account's hidden email, see Cloud.phoneLogin).
 * The user must choose their own password after logging in with it (pwReset/{uid} flag).
 */
exports.adminResetPassword = onCall({ invoker: 'public' }, async (req) => {
  const t = req.auth && req.auth.token;
  if (!t || t.email !== ADMIN_EMAIL || t.email_verified !== true) {
    throw new HttpsError('permission-denied', 'Admin only');
  }
  const uid = String((req.data && req.data.uid) || '').trim();
  const login = String((req.data && req.data.login) || '').trim().toLowerCase();
  if (!uid && !/^\S+@\S+\.\S+$/.test(login)) throw new HttpsError('invalid-argument', 'Bad login');

  let user;
  try {
    user = uid ? await admin.auth().getUser(uid) : await admin.auth().getUserByEmail(login);
  } catch (e) {
    if (e.code === 'auth/user-not-found') throw new HttpsError('not-found', 'No account');
    throw e;
  }
  if ((user.email || '').toLowerCase() === ADMIN_EMAIL) throw new HttpsError('failed-precondition', 'Not for the admin account');
  let password = '';
  for (let i = 0; i < 6; i++) password += CHARS[crypto.randomInt(CHARS.length)];

  await admin.auth().updateUser(user.uid, { password });
  await admin.auth().revokeRefreshTokens(user.uid); // logs out the old sessions
  await admin.firestore().doc(`pwReset/${user.uid}`).set({ at: admin.firestore.FieldValue.serverTimestamp() });
  console.log(`password reset for ${user.uid}`);
  return { password };
});
