import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

// Mock browser localStorage before importing storage.ts
const memoryStore = new Map();
globalThis.localStorage = {
  getItem: (key) => (memoryStore.has(key) ? memoryStore.get(key) : null),
  setItem: (key, val) => memoryStore.set(key, String(val)),
  removeItem: (key) => memoryStore.delete(key),
  clear: () => memoryStore.clear(),
  key: (i) => Array.from(memoryStore.keys())[i] ?? null,
  get length() {
    return memoryStore.size;
  },
};

const {
  calculateHaversineDistanceKm,
  formatDistance,
  getDirectionsUrl,
} = await import('../src/utils/geolocation.ts');

const {
  lookupGujaratRto,
  isValidGujaratPlate,
} = await import('../src/utils/rto.ts');

const {
  getStoredBookings,
  saveBooking,
  checkSlotConflict,
  extendBooking,
  cancelBooking,
} = await import('../src/utils/storage.ts');

const { verifyWebhookSignature } = await import('../api/razorpay/_handlers.ts');
const { TRANSLATIONS, getTranslations } = await import('../src/i18n/translations.ts');
const { buildQrMatrix } = await import('../src/utils/qrMatrix.ts');

describe('ZipSpot Geolocation Utilities', () => {
  it('computes accurate Haversine distance between Rajkot landmarks', () => {
    const dist = calculateHaversineDistanceKm(22.2982, 70.7925, 22.2965, 70.7960);
    assert.ok(dist > 0.3 && dist < 0.6, `Expected ~0.41km, got ${dist}`);
  });

  it('formats sub-kilometer distances in meters and longer distances in km', () => {
    assert.equal(formatDistance(0.41), '410m');
    assert.equal(formatDistance(2.34), '2.3 km');
  });

  it('builds encoded Google Maps directions URLs', () => {
    const url = getDirectionsUrl(22.2982, 70.7925, 'Sarveshwar Chowk');
    assert.ok(url.startsWith('https://www.google.com/maps/dir/?api=1&destination='));
    assert.ok(url.includes('Sarveshwar%20Chowk'));
  });
});

describe('ZipSpot Gujarat RTO Utilities', () => {
  it('identifies Gujarat RTO districts from license plates', () => {
    assert.deepEqual(lookupGujaratRto('gj-03-er-4092'), { prefix: 'GJ-03', district: 'Rajkot' });
    assert.deepEqual(lookupGujaratRto('GJ-01-AB-1829'), { prefix: 'GJ-01', district: 'Ahmedabad' });
    assert.deepEqual(lookupGujaratRto('GJ-18-EV-2026'), { prefix: 'GJ-18', district: 'Gandhinagar' });
    assert.equal(lookupGujaratRto('MH-01-AB-1234'), null);
  });

  it('validates official Gujarat RTO plate format', () => {
    assert.equal(isValidGujaratPlate('GJ-03-ER-4092'), true);
    assert.equal(isValidGujaratPlate('GJ-38-A-0001'), true);
    assert.equal(isValidGujaratPlate('INVALID-123'), false);
  });
});

describe('ZipSpot Booking Storage, Conflict & Extension Engine', () => {
  beforeEach(() => {
    memoryStore.clear();
  });

  it('seeds initial booking and saves new bookings', () => {
    const seeded = getStoredBookings();
    assert.ok(seeded.length >= 1);

    saveBooking({
      id: 'b-test-1',
      bookingReference: 'ZIP-2026-1111',
      facilityId: 'fac-1',
      facilityName: 'Test Facility',
      facilityAddress: 'Rajkot',
      slotId: 'A-05',
      slotType: 'standard',
      floor: 1,
      vehicleType: 'car',
      vehiclePlate: 'GJ-03-ER-4092',
      date: '2026-12-20',
      startTime: '10:00',
      endTime: '12:00',
      durationHours: 2,
      hourlyRate: 20,
      totalAmount: 40,
      status: 'active',
      createdAt: new Date().toISOString(),
      qrPayload: 'ZIPSPOT:PASS:ZIP-2026-1111',
    });

    const all = getStoredBookings();
    assert.ok(all.some((b) => b.id === 'b-test-1'));
  });

  it('detects overlapping intervals and ignores adjacent or cancelled slots', () => {
    saveBooking({
      id: 'b-test-2',
      bookingReference: 'ZIP-2026-2222',
      facilityId: 'fac-2',
      facilityName: 'Test Hub',
      facilityAddress: 'Rajkot',
      slotId: 'B-01',
      slotType: 'standard',
      floor: 1,
      vehicleType: 'car',
      vehiclePlate: 'GJ-03-ER-4092',
      date: '2026-12-21',
      startTime: '10:00',
      endTime: '12:00',
      durationHours: 2,
      hourlyRate: 20,
      totalAmount: 40,
      status: 'active',
      createdAt: new Date().toISOString(),
      qrPayload: 'ZIPSPOT:PASS:ZIP-2026-2222',
    });

    assert.equal(checkSlotConflict('fac-2', 'B-01', '2026-12-21', '11:00', '13:00').hasConflict, true);
    assert.equal(checkSlotConflict('fac-2', 'B-01', '2026-12-21', '12:00', '14:00').hasConflict, false);

    cancelBooking('b-test-2');
    assert.equal(checkSlotConflict('fac-2', 'B-01', '2026-12-21', '10:30', '11:30').hasConflict, false);
  });

  it('extends active booking end time and recalculates total unless conflicted', () => {
    saveBooking({
      id: 'b-ext-1',
      bookingReference: 'ZIP-2026-3333',
      facilityId: 'fac-3',
      facilityName: 'Extension Hub',
      facilityAddress: 'Ahmedabad',
      slotId: 'C-01',
      slotType: 'standard',
      floor: 1,
      vehicleType: 'car',
      vehiclePlate: 'GJ-01-AB-1829',
      date: '2026-12-22',
      startTime: '10:00',
      endTime: '12:00',
      durationHours: 2,
      hourlyRate: 30,
      totalAmount: 60,
      status: 'active',
      createdAt: new Date().toISOString(),
      qrPayload: 'ZIPSPOT:PASS:ZIP-2026-3333',
    });

    const res = extendBooking('b-ext-1', 1);
    assert.equal(res.success, true);
    assert.equal(res.booking.endTime, '13:00');
    assert.equal(res.booking.durationHours, 3);
    assert.equal(res.booking.totalAmount, 90);
  });
});

describe('Razorpay Webhook HMAC Verification', () => {
  it('validates authentic HMAC-SHA256 webhook signatures and rejects tampered payloads', () => {
    const secret = 'whsec_test_zipspot_2026';
    const payload = JSON.stringify({ event: 'payment.captured', id: 'evt_123' });
    const sig = crypto.createHmac('sha256', secret).update(payload).digest('hex');

    assert.equal(verifyWebhookSignature(payload, sig, secret), true);
    assert.equal(verifyWebhookSignature(payload, sig.replace(/^./, sig[0] === 'a' ? 'b' : 'a'), secret), false);
    assert.equal(verifyWebhookSignature(payload, 'short', secret), false);
  });
});

describe('ZipSpot Multi-Language i18n (EN / GU / HI)', () => {
  it('provides complete matching keys across English, Gujarati, and Hindi', () => {
    const enKeys = Object.keys(TRANSLATIONS.en).sort();
    assert.deepEqual(Object.keys(TRANSLATIONS.gu).sort(), enKeys);
    assert.deepEqual(Object.keys(TRANSLATIONS.hi).sort(), enKeys);
    for (const lang of ['en', 'gu', 'hi']) {
      const bundle = getTranslations(lang);
      for (const k of enKeys) {
        assert.ok(typeof bundle[k] === 'string' && bundle[k].length > 0, `Missing ${lang}.${k}`);
      }
    }
  });
});

describe('ZipSpot QR Matrix & PWA Assets', () => {
  it('generates deterministic 21x21 QR matrix with finder patterns', () => {
    const m1 = buildQrMatrix('ZIPSPOT:PASS:ZIP-2026-8842');
    const m2 = buildQrMatrix('ZIPSPOT:PASS:ZIP-2026-8842');
    assert.equal(m1.length, 21);
    assert.equal(m1[0].length, 21);
    assert.deepEqual(m1, m2);
    // Top-left 7x7 finder corner border must be filled
    assert.equal(m1[0][0], true);
    assert.equal(m1[3][3], true);
    assert.equal(m1[1][1], false);
  });

  it('includes valid 192x192 and 512x512 PWA PNG icons and vercel.json', () => {
    const p192 = fs.readFileSync(path.resolve('public/icons/icon-192.png'));
    const p512 = fs.readFileSync(path.resolve('public/icons/icon-512.png'));
    assert.equal(p192.subarray(0, 4).toString('hex'), '89504e47');
    assert.equal(p192.readUInt32BE(16), 192);
    assert.equal(p512.readUInt32BE(16), 512);
    const vercelCfg = JSON.parse(fs.readFileSync(path.resolve('vercel.json'), 'utf-8'));
    assert.equal(vercelCfg.outputDirectory, 'dist');
  });
});
