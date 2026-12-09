import fs from 'fs';
import path from 'path';

const fullSql = fs.readFileSync(path.resolve('supabase', 'migrations', '20261009_zipspot_complete_schema.sql'), 'utf-8');

const ddlEndIdx = fullSql.indexOf('-- SEED GUJARAT SMART PARKING FACILITIES');
const slotsStartIdx = fullSql.indexOf('-- SEED PARKING SLOTS');

const ddlSql = fullSql.slice(0, ddlEndIdx);
const facilitiesSql = fullSql.slice(ddlEndIdx, slotsStartIdx);
const slotsSql = fullSql.slice(slotsStartIdx);

fs.writeFileSync(path.resolve('supabase', 'migrations', '01_ddl.sql'), ddlSql, 'utf-8');
fs.writeFileSync(path.resolve('supabase', 'migrations', '02_facilities.sql'), facilitiesSql, 'utf-8');
fs.writeFileSync(path.resolve('supabase', 'migrations', '03_slots.sql'), slotsSql, 'utf-8');

console.log('01_ddl.sql size:', ddlSql.length);
console.log('02_facilities.sql size:', facilitiesSql.length);
console.log('03_slots.sql size:', slotsSql.length);
