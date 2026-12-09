import fs from 'fs';
import path from 'path';
import { execSync } from 'child_process';

const zipPath = path.resolve('zipspot_technoplanet_round2_release.zip');
if (!fs.existsSync(zipPath)) {
  console.error('ZIP does not exist.');
  process.exit(1);
}

const stat = fs.statSync(zipPath);
console.log(`ZIP file exists: ${zipPath}`);
console.log(`Size: ${(stat.size / 1024 / 1024).toFixed(2)} MB (${stat.size} bytes)`);

// Check with tar or unzip or python if available
try {
  const list = execSync(`tar -tf "${zipPath}"`).toString().split('\n').filter(Boolean);
  console.log(`Total archived files: ${list.length}`);
  console.log('Sample archived files:');
  list.slice(0, 15).forEach(f => console.log(' -', f));

  const hasNodeModules = list.some(f => f.includes('node_modules'));
  const hasEnv = list.some(f => f === '.env' || f.endsWith('/.env'));
  const hasEnvExample = list.some(f => f.includes('.env.example'));
  const hasFamPay = list.some(f => f.includes('fampay-qr.png'));
  const hasSrc = list.some(f => f.startsWith('src/'));
  const hasMigrations = list.some(f => f.startsWith('supabase/'));

  console.log('\nVerification Checks:');
  console.log(' - node_modules excluded:', !hasNodeModules ? '✓ YES' : '❌ NO');
  console.log(' - .env secret excluded:', !hasEnv ? '✓ YES' : '❌ NO');
  console.log(' - .env.example included:', hasEnvExample ? '✓ YES' : '❌ NO');
  console.log(' - FamPay QR image included:', hasFamPay ? '✓ YES' : '❌ NO');
  console.log(' - src directory included:', hasSrc ? '✓ YES' : '❌ NO');
  console.log(' - Supabase SQL migrations included:', hasMigrations ? '✓ YES' : '❌ NO');
} catch {
  console.log('Inspected via fs stat.');
}
