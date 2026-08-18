const admin = require('firebase-admin');
const fs = require('fs');

/**
 * FIREBASE FIRESTORE SEED SCRIPT
 *
 * 1. Download your service account key from Firebase Console:
 *    Project Settings > Service Accounts > Generate New Private Key
 * 2. Rename it to 'serviceAccountKey.json' and place it in this 'scripts' folder.
 * 3. Run: npm install firebase-admin
 * 4. Run: node seed_firestore.js
 */

const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();
const data = JSON.parse(fs.readFileSync('./seed_data.json', 'utf8'));

async function seed() {
  console.log('Starting seed...');

  // Seed Packages
  for (const pkg of data.packages) {
    const pkgWithTimestamp = {
      ...pkg,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      isAvailable: true // For booking logic
    };
    await db.collection('packages').add(pkgWithTimestamp);
    console.log(`Added package: ${pkg.title}`);
  }

  // Seed Places
  for (const place of data.places) {
    const placeWithTimestamp = {
      ...place,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    };
    await db.collection('places').add(placeWithTimestamp);
    console.log(`Added place: ${place.title}`);
  }

  console.log('Seed completed successfully!');
}

seed().catch(err => {
  console.error('Seed failed:', err);
  process.exit(1);
});
