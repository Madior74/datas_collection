import fs from "fs";
import admin from "firebase-admin";

admin.initializeApp({
  credential: admin.credential.cert("./appConfig.json"),
});

const db = admin.firestore();

async function exportCollections() {
  const collections = ["users", "groupes", "reunions"];
  const result = {};

  for (const col of collections) {
    const snapshot = await db.collection(col).get();
    result[col] = snapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));
    console.log(`✅ Exporté ${snapshot.size} documents de ${col}`);
  }

  fs.writeFileSync("backup.json", JSON.stringify(result, null, 2));
  console.log("🎉 Export terminé -> backup.json");
}

exportCollections();
