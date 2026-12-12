/**
 * Gujarat Regional Transport Office (RTO) District Lookup & Plate Validation
 */

export const GUJARAT_RTO_DISTRICTS: Record<string, string> = {
  'GJ-01': 'Ahmedabad',
  'GJ-02': 'Mehsana',
  'GJ-03': 'Rajkot',
  'GJ-04': 'Bhavnagar',
  'GJ-05': 'Surat',
  'GJ-06': 'Vadodara',
  'GJ-07': 'Kheda / Nadiad',
  'GJ-08': 'Banaskantha',
  'GJ-09': 'Sabarkantha',
  'GJ-10': 'Jamnagar',
  'GJ-11': 'Junagadh',
  'GJ-12': 'Kutch / Bhuj',
  'GJ-13': 'Surendranagar',
  'GJ-14': 'Amreli',
  'GJ-15': 'Valsad',
  'GJ-16': 'Bharuch',
  'GJ-17': 'Panchmahal',
  'GJ-18': 'Gandhinagar',
  'GJ-19': 'Bardoli',
  'GJ-20': 'Dahod',
  'GJ-21': 'Navsari',
  'GJ-22': 'Narmada',
  'GJ-23': 'Anand',
  'GJ-24': 'Patan',
  'GJ-25': 'Porbandar',
  'GJ-26': 'Vyara',
  'GJ-27': 'Ahmedabad East',
  'GJ-36': 'Morbi',
  'GJ-38': 'Bavla',
};

const GUJARAT_PLATE_REGEX = /^GJ-(0[1-9]|1[0-9]|2[0-9]|3[0-8])-[A-Z]{1,2}-[0-9]{4}$/;

export function lookupGujaratRto(plate: string): { prefix: string; district: string } | null {
  const normalized = plate.trim().toUpperCase();
  const prefix = normalized.slice(0, 5);
  const district = GUJARAT_RTO_DISTRICTS[prefix];
  if (!district) return null;
  return { prefix, district };
}

export function isValidGujaratPlate(plate: string): boolean {
  return GUJARAT_PLATE_REGEX.test(plate.trim().toUpperCase());
}
