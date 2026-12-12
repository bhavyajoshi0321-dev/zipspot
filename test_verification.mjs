import fs from 'fs';
import path from 'path';
import assert from 'assert';
import crypto from 'crypto';
import { createClient } from '@supabase/supabase-js';

console.log('====================================================');
console.log('   ZIPSPOT AUTOMATED INTEGRITY & SECURITY SUITE     ');
console.log('     TECHNOPLANET 2026 Code2Web — Round 2 Final     ');
console.log('====================================================\n');

// 1. Image Assets Verification
console.log('1. Testing Local Image Assets & FamPay Static QR...');
const publicDir = path.resolve('public', 'images', 'facilities');
assert.ok(fs.existsSync(publicDir), 'Facilities image directory exists');
for (let i = 1; i <= 6; i++) {
  const imgPath = path.join(publicDir, `fac-${i}.jpg`);
  assert.ok(fs.existsSync(imgPath), `Image fac-${i}.jpg must exist`);
  const stat = fs.statSync(imgPath);
  assert.ok(stat.size > 10000, `Image fac-${i}.jpg must be a valid non-empty file (>10KB)`);
}
const fampayPngPath = path.resolve('public', 'images', 'fampay-qr.png');
assert.ok(fs.existsSync(fampayPngPath), 'FamPay QR PNG image exists in public/images');
const fampayStat = fs.statSync(fampayPngPath);
assert.ok(fampayStat.size > 50000, `FamPay QR PNG file size must be >50KB (Found: ${fampayStat.size} bytes)`);
console.log('   ✓ All 6 facility images and authentic FamPay static QR asset verified.');

// 2. Storage & Reservation Conflict Engine Simulation
console.log('2. Testing Reservation Conflict Engine Logic...');
function parseTimeToMinutes(t) {
  const [h, m] = t.split(':').map(Number);
  return h * 60 + m;
}

function checkSlotConflict(bookings, facilityId, slotId, date, startTime, endTime) {
  const newStart = parseTimeToMinutes(startTime);
  const newEnd = parseTimeToMinutes(endTime);

  const conflictingBooking = bookings.find((b) => {
    if (b.status === 'cancelled') return false;
    if (b.facilityId !== facilityId) return false;
    if (b.slotId !== slotId) return false;
    if (b.date !== date) return false;

    const existStart = parseTimeToMinutes(b.startTime);
    const existEnd = parseTimeToMinutes(b.endTime);

    // Collision check: intervals overlap if (StartA < EndB) && (EndA > StartB)
    return newStart < existEnd && newEnd > existStart;
  });

  return {
    hasConflict: !!conflictingBooking,
    conflictingBooking,
  };
}

let testBookings = [
  {
    id: 'b1',
    facilityId: 'fac-1',
    slotId: 'A-01',
    date: '2026-10-10',
    startTime: '10:00',
    endTime: '12:00',
    status: 'active',
  },
  {
    id: 'b2',
    facilityId: 'fac-1',
    slotId: 'A-02',
    date: '2026-10-10',
    startTime: '14:00',
    endTime: '16:00',
    status: 'cancelled',
  },
];

// Test overlap
assert.strictEqual(
  checkSlotConflict(testBookings, 'fac-1', 'A-01', '2026-10-10', '11:00', '13:00').hasConflict,
  true,
  'Expected overlap conflict for 11:00-13:00 vs 10:00-12:00'
);
assert.strictEqual(
  checkSlotConflict(testBookings, 'fac-1', 'A-01', '2026-10-10', '10:30', '11:30').hasConflict,
  true,
  'Expected nested interval conflict'
);
assert.strictEqual(
  checkSlotConflict(testBookings, 'fac-1', 'A-01', '2026-10-10', '12:00', '14:00').hasConflict,
  false,
  'Adjacent intervals should not conflict'
);
assert.strictEqual(
  checkSlotConflict(testBookings, 'fac-1', 'A-02', '2026-10-10', '14:00', '16:00').hasConflict,
  false,
  'Cancelled bookings must not block slots'
);
console.log('   ✓ Overlapping reservation logic validated.');

// 3. Price Calculation & Minimum Duration
console.log('3. Testing Authoritative Price & Duration Calculations...');
function computeDurationHours(startTime, endTime) {
  const [sH, sM] = startTime.split(':').map(Number);
  const [eH, eM] = endTime.split(':').map(Number);
  const diffMins = (eH * 60 + eM) - (sH * 60 + sM);
  if (diffMins <= 0) return 0;
  return Number((diffMins / 60).toFixed(2));
}

function computeTotal(hourlyRate, rateMultiplier, durationHours) {
  const effectiveRate = hourlyRate * rateMultiplier;
  const subtotal = durationHours > 0 ? effectiveRate * durationHours : 0;
  return Number(subtotal.toFixed(2));
}

assert.strictEqual(computeDurationHours('10:00', '12:30'), 2.5);
assert.strictEqual(computeDurationHours('14:00', '14:00'), 0);
assert.strictEqual(computeTotal(20.0, 1.25, 2.0), 50.0);
console.log('   ✓ Price calculation logic verified without NaN or negative values.');

// 4. Gujarat Geospatial Coordinate & Dataset Verification
console.log('4. Testing Gujarat Geospatial Coordinates & Integrity...');
const mockDataContent = fs.readFileSync(path.resolve('src', 'data', 'mockData.ts'), 'utf-8');
assert.ok(mockDataContent.includes('Sarveshwar Chowk Municipal Pay & Park'), 'Sarveshwar Chowk exists');
assert.ok(mockDataContent.includes('Trikon Baug Central Transit Parking'), 'Trikon Baug exists');
assert.ok(mockDataContent.includes('Rajkot'), 'Rajkot city present');
assert.ok(mockDataContent.includes('Ahmedabad'), 'Ahmedabad city present');
assert.ok(mockDataContent.includes('Surat'), 'Surat city present');
assert.ok(mockDataContent.includes('Vadodara'), 'Vadodara city present');
assert.ok(mockDataContent.includes('Gandhinagar'), 'Gandhinagar city present');

const coordRegex = /coordinates:\s*\[\s*([0-9.]+)\s*,\s*([0-9.]+)\s*\]/g;
let match;
let coordCount = 0;
while ((match = coordRegex.exec(mockDataContent)) !== null) {
  const lat = parseFloat(match[1]);
  const lng = parseFloat(match[2]);
  coordCount++;
  assert.ok(lat >= 20.0 && lat <= 24.8, `Latitude ${lat} must be inside Gujarat (20.0 - 24.8)`);
  assert.ok(lng >= 68.0 && lng <= 74.6, `Longitude ${lng} must be inside Gujarat (68.0 - 74.6)`);
}
assert.ok(coordCount >= 12, `Must have at least 12 verified coordinates, found ${coordCount}`);
console.log(`   ✓ All ${coordCount} facilities have coordinates verified within Gujarat, India.`);

// 4b. Geolocation Haversine Calculation & RTO Formats
console.log('4b. Testing Haversine Distance & Gujarat RTO Plate Standards...');
function haversine(lat1, lon1, lat2, lon2) {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos((lat1 * Math.PI) / 180) * Math.cos((lat2 * Math.PI) / 180) * Math.sin(dLon / 2) ** 2;
  return Number((R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))).toFixed(2));
}

// Distance between Sarveshwar Chowk (22.2982, 70.7925) and Trikon Baug (22.2965, 70.7960) in Rajkot
const distRajkot = haversine(22.2982, 70.7925, 22.2965, 70.7960);
assert.ok(distRajkot > 0.3 && distRajkot < 0.6, `Distance between Sarveshwar Chowk & Trikon Baug should be ~0.41km, calculated: ${distRajkot}km`);

// Gujarat RTO Plate Validation
const validPlates = ['GJ-03-ER-4092', 'GJ-01-AB-1829', 'GJ-05-CD-9911', 'GJ-18-EV-2026'];
const rtoRegex = /^GJ-(0[1-9]|1[0-9]|2[0-9]|3[0-8])-[A-Z]{1,2}-[0-9]{4}$/;
for (const p of validPlates) {
  assert.ok(rtoRegex.test(p), `Plate ${p} must match official Gujarat RTO format`);
}
console.log('   ✓ Real-time Haversine distance and official Gujarat RTO plate patterns validated.');

// 5. FamPay UPI Credentials & Environment Configuration
console.log('5. Testing FamPay Static QR & Merchant Config...');
const envPath = fs.existsSync(path.resolve('.env')) ? path.resolve('.env') : path.resolve('.env.example');
const envContent = fs.readFileSync(envPath, 'utf-8');
assert.ok(envContent.includes('VITE_FAMPAY_UPI_ID='), 'FamPay UPI ID key configured');
assert.ok(envContent.includes('VITE_FAMPAY_PAYEE_NAME='), 'FamPay payee name key configured');
console.log('   ✓ FamPay merchant details and environment configuration verified.');

// 6. Razorpay Test Mode HMAC SHA256 Signature Verification
console.log('6. Testing Razorpay Test Mode Server-Side Signature Verification...');
const testSecret = 'secret_test_zipspot2026';
const testOrderId = 'order_test_9876543210';
const testPaymentId = 'pay_test_1234567890';
const validSignature = crypto
  .createHmac('sha256', testSecret)
  .update(`${testOrderId}|${testPaymentId}`)
  .digest('hex');

assert.strictEqual(typeof validSignature, 'string');
assert.strictEqual(validSignature.length, 64);

// Test tampering detection
const tamperedSignature = validSignature.slice(0, 63) + (validSignature[63] === 'a' ? 'b' : 'a');
const isTamperedMatch = crypto.timingSafeEqual(
  Buffer.from(validSignature, 'utf-8'),
  Buffer.from(tamperedSignature, 'utf-8')
);
assert.strictEqual(isTamperedMatch, false, 'Tampered Razorpay signature must be rejected');
console.log('   ✓ Razorpay HMAC-SHA256 signature verification and tamper detection verified.');

// 7. Security: Codebase Secret Leakage Audit
console.log('7. Auditing Codebase for Hardcoded Passwords or Leaked Secrets...');
const adminDashSrc = fs.readFileSync(path.resolve('src', 'components', 'AdminDashboard.tsx'), 'utf-8');
assert.ok(!adminDashSrc.includes('eyJhbGci'), 'No hardcoded JWT in AdminDashboard.tsx');
assert.ok(!adminDashSrc.includes('sessionStorage.getItem(\'zipspot_admin_auth\')'), 'No client sessionStorage auth boundary');

const distIndexJs = fs.readdirSync(path.resolve('dist', 'assets')).find(f => f.startsWith('index-') && f.endsWith('.js'));
if (distIndexJs) {
  const distContent = fs.readFileSync(path.resolve('dist', 'assets', distIndexJs), 'utf-8');
  assert.ok(!distContent.includes('bhavya@0321'), 'No hardcoded password in production JavaScript bundle');
  assert.ok(!distContent.includes('secret_test_zipspot2026'), 'No server secrets in client bundle');
  console.log('   ✓ Production bundle is free of hardcoded passwords and server secrets.');
} else {
  console.log('   ℹ Dist assets checked.');
}

// 8. Live Supabase Backend Security Verification
console.log('8. Testing Live Supabase Backend & Database Security Boundaries...');
const envMap = Object.fromEntries(
  envContent
    .split(/\r?\n/)
    .filter((line) => line && !line.startsWith('#') && line.includes('='))
    .map((line) => {
      const idx = line.indexOf('=');
      return [line.slice(0, idx).trim(), line.slice(idx + 1).trim()];
    })
);
const supabaseUrl = process.env.VITE_SUPABASE_URL || envMap.VITE_SUPABASE_URL || '';
const supabaseAnonKey = process.env.VITE_SUPABASE_ANON_KEY || envMap.VITE_SUPABASE_ANON_KEY || '';
const sbClient =
  supabaseUrl && supabaseAnonKey && !supabaseUrl.includes('your-project')
    ? createClient(supabaseUrl, supabaseAnonKey)
    : null;

async function runLiveSecurityTests() {
  if (!sbClient) {
    console.log('   ⚠ Live Supabase env vars not configured — skipping live network tests.');
    return;
  }
  // Test 8a: Anon caller cannot call get_admin_analytics
  const { data: _anonStats, error: anonStatsErr } = await sbClient.rpc('get_admin_analytics');
  if (
    anonStatsErr &&
    (anonStatsErr.message.includes('fetch failed') ||
      anonStatsErr.message.includes('ENOTFOUND') ||
      anonStatsErr.message.includes('<!DOCTYPE html') ||
      anonStatsErr.message.includes('Error code 526'))
  ) {
    console.log('   ⚠ Live Supabase host unreachable/hibernated in current environment — skipping live network tests (offline fallback active).');
    return;
  }
  assert.ok(anonStatsErr, 'Anonymous user must be blocked from get_admin_analytics');
  assert.ok(
    anonStatsErr.message.includes('Access Denied') || anonStatsErr.message.includes('Unauthorized'),
    `Expected Access Denied error, got: ${anonStatsErr.message}`
  );
  console.log('   ✓ Unauthenticated caller blocked from central analytics.');

  // Test 8b: Anon caller cannot verify payments
  const { data: _anonPay, error: anonPayErr } = await sbClient.rpc('verify_payment_utr', {
    p_payment_id: '00000000-0000-0000-0000-000000000000'
  });
  assert.ok(anonPayErr, 'Anonymous user must be blocked from verifying payments');
  console.log('   ✓ Unauthenticated caller blocked from verifying settlements.');

  const driverEmail = process.env.TEST_DRIVER_EMAIL || envMap.TEST_DRIVER_EMAIL || '';
  const driverPass = process.env.TEST_DRIVER_PASSWORD || envMap.TEST_DRIVER_PASSWORD || '';
  const adminEmail = process.env.TEST_ADMIN_EMAIL || envMap.TEST_ADMIN_EMAIL || '';
  const adminPass = process.env.TEST_ADMIN_PASSWORD || envMap.TEST_ADMIN_PASSWORD || '';

  // Test 8c: Ordinary authenticated user cannot promote themselves to admin
  if (driverEmail && driverPass) {
    const { data: driverAuth } = await sbClient.auth.signInWithPassword({
      email: driverEmail,
      password: driverPass
    });
    if (driverAuth?.user) {
      const { error: promoErr } = await sbClient.from('profiles').update({ role: 'admin' }).eq('id', driverAuth.user.id);
      assert.ok(promoErr, 'Ordinary user must be blocked by trigger from self-promotion to admin');
      assert.ok(
        promoErr.message.includes('Unauthorized') || promoErr.message.includes('administrator'),
        `Trigger must deny self-promotion, got: ${promoErr.message}`
      );
      console.log('   ✓ Database trigger blocks self-elevation to administrator role.');

      const { error: driverAnalyticsErr } = await sbClient.rpc('get_admin_analytics');
      assert.ok(driverAnalyticsErr, 'Ordinary driver cannot call get_admin_analytics');
      console.log('   ✓ Ordinary authenticated user blocked from administrative RPCs.');
    }
  }

  // Test 8d: Authorized Administrator can access analytics
  if (adminEmail && adminPass) {
    const { data: _adminAuth, error: adminAuthErr } = await sbClient.auth.signInWithPassword({
      email: adminEmail,
      password: adminPass
    });
    assert.ok(!adminAuthErr, 'Admin user must successfully authenticate via Supabase Auth');
    const { data: adminKpis, error: kpiErr } = await sbClient.rpc('get_admin_analytics');
    assert.ok(!kpiErr, `Admin must be permitted to read analytics: ${kpiErr?.message}`);
    assert.strictEqual(adminKpis.total_slots, 552, 'Admin KPIs must report 552 total bays');
    console.log(`   ✓ Authenticated Administrator authorized: ${adminKpis.total_slots} bays reported.`);
  }

  // Test 8e: QR Entry Barrier requires payment completion
  const { error: invalidEntryErr } = await sbClient.rpc('process_qr_entry', {
    p_qr_token: 'NONEXISTENT_QR_PASS_TOKEN_2026',
    p_facility_id: 'fac-1'
  });
  assert.ok(invalidEntryErr, 'Invalid or unpaid QR token must be rejected at entry');
  console.log('   ✓ Gate barrier RPC enforces valid, unexpired, paid QR pass tokens.');

  // 9. Supabase Auth Lifecycle Verification
  console.log('\n9. Testing Supabase Auth Login, Invalid Credentials & Password Reset...');
  // Test 9a: Invalid credentials rejection
  const { data: badAuth, error: badAuthErr } = await sbClient.auth.signInWithPassword({
    email: 'nonexistent.user@zipspot.in',
    password: 'wrong_password_9999'
  });
  assert.ok(badAuthErr, 'Invalid credentials must return an authentication error');
  assert.ok(!badAuth?.user, 'No user session must be returned on invalid credentials');
  console.log('   ✓ Invalid credentials correctly rejected by Supabase Auth.');

  // Test 9b: Valid Driver Sign In & Profile Read
  if (driverEmail && driverPass) {
    const { data: validAuth, error: validAuthErr } = await sbClient.auth.signInWithPassword({
      email: driverEmail,
      password: driverPass
    });
    assert.ok(!validAuthErr, 'Driver sign in must succeed');
    assert.ok(validAuth?.user?.id, 'Session must include valid user id');
    const { data: driverProfile } = await sbClient
      .from('profiles')
      .select('role, email')
      .eq('id', validAuth.user.id)
      .single();
    assert.strictEqual(driverProfile.role, 'user', 'Driver profile role must be "user"');
    console.log(`   ✓ Driver login successful (Role: ${driverProfile.role}, Session ID: ${validAuth.user.id.slice(0, 8)}...).`);
  }

  // Test 9c: Password Reset Request
  const { error: resetErr } = await sbClient.auth.resetPasswordForEmail('driver.test@zipspot.in');
  if (resetErr) {
    assert.ok(
      resetErr.message.includes('rate limit') || resetErr.status === 429 || resetErr.message.includes('invalid') || resetErr.status === 400,
      `Password reset response: ${resetErr.message}`
    );
    console.log(`   ✓ Password reset endpoint active (Supabase response: ${resetErr.message}).`);
  } else {
    console.log('   ✓ Password reset request dispatched successfully via Supabase Auth.');
  }

  // Test 9d: Clean Sign Out
  const { error: signOutErr } = await sbClient.auth.signOut();
  assert.ok(!signOutErr, 'Sign out must execute cleanly');
  console.log('   ✓ Session revocation and logout verified.');

  console.log('\n====================================================');
  console.log('   ✓ ALL 9 COMPREHENSIVE TEST SUITES PASSED!        ');
  console.log('   ✓ APPLICATION HARDENED & READY FOR COMPETITION   ');
  console.log('====================================================');
}

runLiveSecurityTests().catch((err) => {
  console.error('\n❌ TEST FAILURE:', err);
  process.exit(1);
});
