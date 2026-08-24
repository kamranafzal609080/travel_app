const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const fs = require('fs');
const path = require('path');

/**
 * FIREBASE FIRESTORE SEED SCRIPT (Modular V11+ Compatible)
 */

const serviceAccountPath = path.join(__dirname, 'serviceAccountKey.json');
const seedDataPath = path.join(__dirname, 'seed_data.json');

if (!fs.existsSync(serviceAccountPath)) {
  console.error('Error: serviceAccountKey.json not found in scripts folder.');
  process.exit(1);
}

const serviceAccount = require(serviceAccountPath);

// Initialize Firebase Admin with the modular API
initializeApp({
  credential: cert(serviceAccount)
});

const db = getFirestore();

async function seed() {
  console.log('Starting seed process for project: ' + serviceAccount.project_id);

  const data = JSON.parse(fs.readFileSync(seedDataPath, 'utf8'));

  // 1. Seed Packages
  let packageCount = 0;
  for (const pkg of data.packages) {
    let packageId;
    const existing = await db.collection('packages').where('title', '==', pkg.title).get();

    if (existing.empty) {
      const pkgWithTimestamp = {
        ...pkg,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
        isAvailable: true
      };
      const docRef = await db.collection('packages').add(pkgWithTimestamp);
      packageId = docRef.id;
      console.log(`[Package] Added: ${pkg.title} (${packageId})`);
      packageCount++;
    } else {
      packageId = existing.docs[0].id;
     console.log(`[Package] Updating package data: ${pkg.title} (${packageId})`);

     await db.collection('packages').doc(packageId).update({
       image: pkg.image,
       location: pkg.location,
       price: pkg.price,
       priceUnit: pkg.priceUnit,
       rating: pkg.rating,
       reviews: pkg.reviews,
       duration: pkg.duration,
       description: pkg.description,
       gallery: pkg.gallery,
       included: pkg.included,
       isPopular: pkg.isPopular,
       isTop: pkg.isTop,
       isFeatured: pkg.isFeatured,
       category: pkg.category,
       latitude: pkg.latitude,
       longitude: pkg.longitude,
       isAvailable: true,
       updatedAt: FieldValue.serverTimestamp()
     });
      packageCount++;
    }

    // Seed Availability for this package
    await seedAvailability(packageId, pkg.title);
  }

  // 2. Seed Places
  let placeCount = 0;
  for (const place of data.places) {
    const existing = await db.collection('places').where('title', '==', place.title).get();
    if (existing.empty) {
      const placeWithTimestamp = {
        ...place,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp()
      };
      await db.collection('places').add(placeWithTimestamp);
      console.log(`[Place] Added: ${place.title}`);
      placeCount++;
    } else {
      const placeId = existing.docs[0].id;
      console.log(`[Place] Updating coordinates for: ${place.title}`);
      await db.collection('places').doc(placeId).update({
        latitude: place.latitude,
        longitude: place.longitude,
        updatedAt: FieldValue.serverTimestamp()
      });
      placeCount++;
    }
  }

  console.log('\n--- SEED SUMMARY ---');
  console.log(`Packages processed: ${packageCount}`);
  console.log(`Places processed:   ${placeCount}`);
  console.log('--------------------\n');
  console.log('Seed completed successfully!');
}

async function seedAvailability(packageId, title) {
  const availabilityCol = db.collection('packages').doc(packageId).collection('availability');

  // Check if availability already exists to avoid massive duplication
  const existingAvail = await availabilityCol.limit(1).get();
  if (!existingAvail.empty) {
    console.log(`  [Avail] Already exists for ${title}. Skipping date generation.`);
    return;
  }

  console.log(`  [Avail] Generating 30 days for ${title}...`);

  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());

  for (let i = 0; i < 30; i++) {
    const availDate = new Date(today);
    availDate.setDate(today.getDate() + i);

    // Make some dates unavailable for testing (e.g., every 7th day)
    const isAvailable = i % 7 !== 0;

    const availDoc = {
      date: Timestamp.fromDate(availDate),
      isAvailable: isAvailable,
      remainingSlots: isAvailable ? Math.floor(Math.random() * 10) + 1 : 0,
      price: 500 + (Math.random() * 100) // Random price fluctuation
    };

    await availabilityCol.add(availDoc);
  }
}

seed().catch(err => {
  console.error('Seed failed:', err);
  process.exit(1);
});
