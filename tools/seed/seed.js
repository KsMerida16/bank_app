#!/usr/bin/env node
'use strict';

/**
 * Carga de datos de demostración para BankPick.
 *
 *   node seed.js --dry-run     -> muestra lo que crearía (no requiere llave)
 *   node seed.js --yes         -> crea usuarios en Authentication y documentos en Firestore
 *
 * Requiere (solo sin --dry-run):
 *   GOOGLE_APPLICATION_CREDENTIALS = ruta a la llave de cuenta de servicio (.json)
 *     (o, para emuladores locales: FIRESTORE_EMULATOR_HOST y FIREBASE_AUTH_EMULATOR_HOST)
 *   SEED_PASSWORD                  = contraseña (mín. 8) para los usuarios demo
 *
 * Es idempotente: ids determinísticos y `set`, se puede ejecutar varias veces.
 * Seguridad: no se guardan CVV ni números de tarjeta reales (valores enmascarados).
 */

const DEMO_USERS = [
  {
    key: 'ana',
    email: 'ana.demo@example.com',
    userName: 'anademo',
    firstName: 'Ana',
    lastName: 'Demo',
    gender: 'female',
  },
  {
    key: 'carlos',
    email: 'carlos.demo@example.com',
    userName: 'carlosdemo',
    firstName: 'Carlos',
    lastName: 'Demo',
    gender: 'male',
  },
];

const CATEGORIES = [
  { category: 'Grocery', description: 'Supermercado', sign: '-', min: 80, max: 650 },
  { category: 'Entertainment', description: 'Cine y streaming', sign: '-', min: 40, max: 220 },
  { category: 'Music', description: 'Suscripción de música', sign: '-', min: 30, max: 60 },
  { category: 'Transfer', description: 'Transferencia recibida', sign: '+', min: 200, max: 1500 },
  { category: 'Transfer', description: 'Transferencia enviada', sign: '-', min: 100, max: 900 },
];

const CATALOGS = [
  { table: 'movement_category', code: 'GROCERY', description_en: 'Grocery', description_es: 'Supermercado' },
  { table: 'movement_category', code: 'ENTERTAINMENT', description_en: 'Entertainment', description_es: 'Entretenimiento' },
  { table: 'movement_category', code: 'MUSIC', description_en: 'Music', description_es: 'Música' },
  { table: 'movement_category', code: 'TRANSFER', description_en: 'Transfer', description_es: 'Transferencia' },
  { table: 'account_type', code: 'SAVINGS', description_en: 'Savings', description_es: 'Ahorro' },
  { table: 'account_type', code: 'CHECKING', description_en: 'Checking', description_es: 'Monetaria' },
];

// Generador pseudoaleatorio determinístico (mismos datos en cada corrida).
function rng(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s * 1664525 + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

function pad(n) {
  return String(n).padStart(2, '0');
}

function buildDocsForUser(user, uid, index) {
  const rand = rng(1000 + index);
  const docs = { users: [], accounts: [], cards: [], movs: [] };

  docs.users.push({
    id: uid,
    data: {
      user_name: user.userName,
      email: user.email,
      first_name: user.firstName,
      last_name: user.lastName,
      gender: user.gender,
      image: '',
    },
  });

  docs.accounts.push(
    {
      id: `${uid}_acc_1`,
      data: {
        user_id: uid,
        number: `10${index}0000${1111 + index}`,
        type: 'Ahorro',
        currency: 'GTQ',
        name: 'Cuenta de ahorro',
        balance: 12500.5 + index * 1000,
      },
    },
    {
      id: `${uid}_acc_2`,
      data: {
        user_id: uid,
        number: `20${index}0000${2222 + index}`,
        type: 'Monetaria',
        currency: 'GTQ',
        name: 'Cuenta monetaria',
        balance: 4300.75 + index * 500,
      },
    },
  );

  // Enmascarado a propósito: nunca guardar PAN completo ni CVV.
  const cardNumber = `**** **** **** ${4242 + index}`;
  const accountNumbers = [docs.accounts[0].data.number, docs.accounts[1].data.number];

  docs.cards.push({
    id: `${uid}_card_1`,
    data: {
      user_id: uid,
      card_number: cardNumber,
      card_name: `${user.firstName} ${user.lastName}`.toUpperCase(),
      card_expiration: '12/29',
    },
  });

  const now = new Date();
  for (let i = 0; i < 12; i += 1) {
    const tpl = CATEGORIES[Math.floor(rand() * CATEGORIES.length)];
    const amount = Math.round((tpl.min + rand() * (tpl.max - tpl.min)) * 100) / 100;
    const day = new Date(now.getTime() - (12 - i) * 86400000);
    const date = `${day.getFullYear()}-${pad(day.getMonth() + 1)}-${pad(day.getDate())}`;
    const timestamp = `${date}T${pad(8 + (i % 10))}:${pad((i * 7) % 60)}:00`;
    docs.movs.push({
      id: `${uid}_mov_${pad(i + 1)}`,
      data: {
        user_id: uid,
        date,
        timestamp, // único por usuario y ordenable como texto (cursor de paginación)
        description: tpl.description,
        amount,
        type: tpl.sign === '+' ? 'Crédito' : 'Débito',
        sign: tpl.sign,
        category: tpl.category,
        // Producto del carrusel: las compras van a la tarjeta y las
        // transferencias a una de las cuentas.
        product_id:
          tpl.category === 'Transfer'
            ? accountNumbers[Math.floor(rand() * accountNumbers.length)]
            : cardNumber,
      },
    });
  }
  return docs;
}

function printSummary(all) {
  for (const [name, docs] of Object.entries(all)) {
    console.log(`  ${name}: ${docs.length} documento(s)`);
  }
}

async function main() {
  const args = new Set(process.argv.slice(2));
  const dryRun = args.has('--dry-run');
  const confirmed = args.has('--yes');

  if (!dryRun && !confirmed) {
    console.error('Usa --dry-run para simular o --yes para ejecutar de verdad.');
    process.exit(1);
  }

  let admin = null;
  let projectId = '(simulación)';
  const useEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
  if (!dryRun) {
    const password = process.env.SEED_PASSWORD;
    if (!password || password.length < 8) {
      console.error('Define SEED_PASSWORD (mínimo 8 caracteres) para los usuarios demo.');
      process.exit(1);
    }
    admin = require('firebase-admin');
    if (useEmulator) {
      // Emuladores locales: no hace falta llave de cuenta de servicio.
      projectId = process.env.GCLOUD_PROJECT || 'bankpick-dev';
      admin.initializeApp({ projectId });
    } else {
      const keyPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
      const fs = require('fs');
      if (!keyPath || !fs.existsSync(keyPath)) {
        console.error('Define GOOGLE_APPLICATION_CREDENTIALS con la ruta a la llave de cuenta de servicio.');
        process.exit(1);
      }
      const key = JSON.parse(fs.readFileSync(keyPath, 'utf8'));
      projectId = key.project_id;
      admin.initializeApp({ credential: admin.credential.cert(key) });
    }
  }

  console.log(`Proyecto destino: ${projectId}`);

  const all = { users: [], accounts: [], cards: [], movs: [], catalogs: [] };

  for (const [index, user] of DEMO_USERS.entries()) {
    let uid = `uid-simulado-${user.key}`;
    if (!dryRun) {
      try {
        uid = (await admin.auth().getUserByEmail(user.email)).uid;
        console.log(`Usuario existente: ${user.email}`);
      } catch (e) {
        if (e.code !== 'auth/user-not-found') throw e;
        uid = (
          await admin.auth().createUser({
            email: user.email,
            password: process.env.SEED_PASSWORD,
            displayName: `${user.firstName} ${user.lastName}`,
          })
        ).uid;
        console.log(`Usuario creado: ${user.email}`);
      }
    }
    const docs = buildDocsForUser(user, uid, index);
    for (const key of Object.keys(docs)) all[key].push(...docs[key]);
  }

  CATALOGS.forEach((c, i) =>
    all.catalogs.push({ id: `${c.table}_${c.code}`.toLowerCase(), data: c }),
  );

  if (dryRun) {
    console.log('\nSIMULACIÓN. Se crearían:');
    printSummary(all);
    console.log('\nEjemplo de movimiento:', JSON.stringify(all.movs[0].data));
    console.log('Ejemplo de tarjeta:', JSON.stringify(all.cards[0].data));
    return;
  }

  const db = admin.firestore();
  for (const [collection, docs] of Object.entries(all)) {
    const batch = db.batch();
    for (const { id, data } of docs) batch.set(db.collection(collection).doc(id), data);
    await batch.commit();
  }
  // Favorita de demostración: Ana guarda la cuenta de ahorro de Carlos.
  const ana = all.users[0];
  const carlosSavings = all.accounts.find((a) => a.id === `${all.users[1].id}_acc_1`);
  await db
    .collection('users')
    .doc(ana.id)
    .collection('favorites')
    .doc(carlosSavings.data.number)
    .set({ alias: 'Carlos', account_number: carlosSavings.data.number });

  console.log('\nListo. Documentos escritos:');
  printSummary(all);
  console.log('\nInicia sesión en la app con ana.demo@example.com o carlos.demo@example.com y tu SEED_PASSWORD.');
}

main().catch((e) => {
  console.error('Error:', e.message);
  process.exit(1);
});