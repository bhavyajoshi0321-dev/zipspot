import fs from 'fs';
import path from 'path';
import { execSync } from 'child_process';

const targetZip = path.resolve('zipspot_technoplanet_round2_release.zip');
const stageDir = path.resolve('_release_stage');

if (fs.existsSync(targetZip)) {
  fs.unlinkSync(targetZip);
}
if (fs.existsSync(stageDir)) {
  fs.rmSync(stageDir, { recursive: true, force: true });
}

fs.mkdirSync(stageDir, { recursive: true });

const itemsToInclude = [
  'src',
  'public',
  'supabase',
  'package.json',
  'package-lock.json',
  'tsconfig.json',
  'tsconfig.app.json',
  'tsconfig.node.json',
  'vite.config.ts',
  'index.html',
  '.env.example',
  'test_verification.mjs',
  'README.md'
];

console.log('Staging files for clean packaging...');
for (const item of itemsToInclude) {
  const srcPath = path.resolve(item);
  const destPath = path.join(stageDir, item);
  if (fs.existsSync(srcPath)) {
    const stat = fs.statSync(srcPath);
    if (stat.isDirectory()) {
      fs.cpSync(srcPath, destPath, { recursive: true });
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

console.log('Compressing staged files into ZIP archive...');
const psCmd = `powershell.exe -NoProfile -Command "Compress-Archive -Path '${stageDir}\\*' -DestinationPath '${targetZip}' -Force"`;
execSync(psCmd, { stdio: 'inherit' });

// Clean up staging directory
fs.rmSync(stageDir, { recursive: true, force: true });

if (fs.existsSync(targetZip)) {
  const stat = fs.statSync(targetZip);
  console.log(`\n====================================================`);
  console.log(`✓ Clean Release ZIP Successfully Created!`);
  console.log(`✓ Path: ${targetZip}`);
  console.log(`✓ Size: ${(stat.size / 1024 / 1024).toFixed(2)} MB (${stat.size} bytes)`);
  console.log(`====================================================`);
} else {
  console.error('Failed to create ZIP package.');
  process.exit(1);
}
