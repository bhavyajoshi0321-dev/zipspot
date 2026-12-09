import type { ParkingFacility, ParkingSlot, SlotStatus } from '../types';

function generateSlots(seed: number): ParkingSlot[] {
  const slots: ParkingSlot[] = [];

  // Floor 1: 24 slots (Cars, EVs, Accessible, Two-Wheelers)
  // Row A: Standard Cars (10)
  for (let i = 1; i <= 10; i++) {
    const isMaintenance = (seed + i) % 19 === 0;
    const isOccupied = (seed * 3 + i) % 3 === 0;
    const isReserved = (seed * 7 + i) % 5 === 0;
    let status: SlotStatus = 'available';
    if (isMaintenance) status = 'maintenance';
    else if (isOccupied) status = 'occupied';
    else if (isReserved) status = 'reserved';

    slots.push({
      id: `A-${i < 10 ? '0' + i : i}`,
      floor: 1,
      row: 'A',
      col: i,
      status,
      type: 'standard',
      rateMultiplier: 1.0,
      features: ['Standard Bay (2.5m x 5m)', 'Near Main Driveway', 'Covered'],
    });
  }

  // Row B: Standard & Compact (6)
  for (let i = 1; i <= 6; i++) {
    const isOccupied = (seed * 5 + i) % 2 === 0;
    const status: SlotStatus = isOccupied ? 'occupied' : 'available';

    slots.push({
      id: `B-${i < 10 ? '0' + i : i}`,
      floor: 1,
      row: 'B',
      col: i,
      status,
      type: i <= 3 ? 'standard' : 'compact',
      rateMultiplier: i <= 3 ? 1.0 : 0.9,
      features: ['Compact / Hatchback Priority', 'Easy In-Out Turning Angle'],
    });
  }

  // Row E: EV Charging Bays (4)
  for (let i = 1; i <= 4; i++) {
    const status: SlotStatus = (seed + i) % 4 === 0 ? 'occupied' : 'available';
    slots.push({
      id: `E-${i < 10 ? '0' + i : i}`,
      floor: 1,
      row: 'E',
      col: i,
      status,
      type: 'ev',
      rateMultiplier: 1.35,
      features: ['22kW Type-2 AC Fast Charger', 'Priority EV Power Station', 'CCTV Monitored'],
    });
  }

  // Row D: Accessible Bays (2)
  for (let i = 1; i <= 2; i++) {
    const status: SlotStatus = (seed + i) % 3 === 0 ? 'reserved' : 'available';
    slots.push({
      id: `D-${i < 10 ? '0' + i : i}`,
      floor: 1,
      row: 'D',
      col: i,
      status,
      type: 'accessible',
      rateMultiplier: 1.0,
      features: ['Extra-Wide Bay (3.6m)', 'Direct Ramp to Elevator', 'Zero Threshold'],
    });
  }

  // Row M: Two-Wheeler / Scooter Bays (6)
  for (let i = 1; i <= 6; i++) {
    const isOccupied = (seed * 2 + i) % 3 === 0;
    const status: SlotStatus = isOccupied ? 'occupied' : 'available';
    slots.push({
      id: `M-${i < 10 ? '0' + i : i}`,
      floor: 1,
      row: 'M',
      col: i,
      status,
      type: 'two-wheeler',
      rateMultiplier: 0.55,
      features: ['Dedicated Bike Bollard', 'Ground Anchor Point', 'Covered Bay'],
    });
  }

  // Floor 2: 18 slots (Upper Deck / Rooftop)
  for (let i = 1; i <= 8; i++) {
    const isOccupied = (seed * 4 + i) % 2 === 0;
    slots.push({
      id: `C-${i < 10 ? '0' + i : i}`,
      floor: 2,
      row: 'C',
      col: i,
      status: isOccupied ? 'occupied' : 'available',
      type: 'standard',
      rateMultiplier: 0.95,
      features: ['Upper Deck Bay', 'Wide Turning Radius'],
    });
  }

  for (let i = 1; i <= 4; i++) {
    slots.push({
      id: `EV2-${i < 10 ? '0' + i : i}`,
      floor: 2,
      row: 'E2',
      col: i,
      status: i === 2 ? 'occupied' : 'available',
      type: 'ev',
      rateMultiplier: 1.3,
      features: ['11kW Fast Charger', 'Solar Canopy'],
    });
  }

  for (let i = 1; i <= 6; i++) {
    slots.push({
      id: `M2-${i < 10 ? '0' + i : i}`,
      floor: 2,
      row: 'M2',
      col: i,
      status: i % 2 === 0 ? 'occupied' : 'available',
      type: 'two-wheeler',
      rateMultiplier: 0.5,
      features: ['Two-Wheeler Easy Bay', 'Near Stairway B'],
    });
  }

  return slots;
}

export const GUJARAT_CITIES = [
  'All Cities',
  'Rajkot',
  'Ahmedabad',
  'Surat',
  'Vadodara',
  'Gandhinagar',
];

export const POPULAR_AREAS = [
  'All Areas',
  'Dr. Yagnik Road',
  'Trikon Baug',
  'Dharmendra Road',
  'Kalawad Road',
  '150ft Ring Road',
  'C.G. Road',
  'Maninagar',
  'Vastrapur',
  'Varachha',
  'Dumas Road',
  'Gorwa',
  'Infocity',
];

export const AMENITY_FILTERS = [
  'EV Charging',
  'Covered / Indoor',
  '24/7 Security',
  'License Plate Recognition',
  'Valet Option',
  'Wheelchair Access',
];

export const MOCK_FACILITIES: ParkingFacility[] = [
  // 1. RAJKOT: Sarveshwar Chowk
  {
    id: 'fac-1',
    name: 'Sarveshwar Chowk Municipal Pay & Park',
    tagline: 'Official RMC multi-vehicle designated surface parking off Dr. Yagnik Road.',
    address: 'Dr. Yagnik Road, Near Jagnath Plot, Rajkot, Gujarat 360001',
    area: 'Dr. Yagnik Road',
    city: 'Rajkot',
    state: 'Gujarat',
    verificationStatus: 'verified_municipal',
    source: 'Rajkot Municipal Corporation (RMC) Official Parking Policy (1,225 sq. m pay & park site)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '08:00 AM - 11:30 PM',
    pricingCurrency: '₹',
    distanceKm: 0.5,
    rating: 4.8,
    reviewCount: 342,
    hourlyRate: 20.0,
    totalSlots: 65,
    availableSlots: 42,
    coordinates: [22.2982, 70.7925],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      '24/7 Security',
      'Wheelchair Access',
      'EV Charging',
      'License Plate Recognition'
    ],
    heightLimitMeters: 2.4,
    imageUrl: '/images/facilities/fac-1.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(101),
  },

  // 2. RAJKOT: Trikon Baug
  {
    id: 'fac-2',
    name: 'Trikon Baug Central Transit Parking',
    tagline: 'Central transit hub parking serving central bazaar, ST bus depot, and civic offices.',
    address: 'Trikon Baug Junction, Opp. ST Central Bus Station, Rajkot, Gujarat 360001',
    area: 'Trikon Baug',
    city: 'Rajkot',
    state: 'Gujarat',
    verificationStatus: 'verified_municipal',
    source: 'Rajkot Municipal Corporation Public Traffic & Transport Zone & OSM',
    inventoryStatus: 'simulated_demo',
    operatingHours: '24/7 Accessible',
    pricingCurrency: '₹',
    distanceKm: 0.8,
    rating: 4.7,
    reviewCount: 418,
    hourlyRate: 20.0,
    totalSlots: 90,
    availableSlots: 38,
    coordinates: [22.2965, 70.7960],
    vehicleTypes: ['car', 'suv', 'two-wheeler'],
    amenities: [
      '24/7 Security',
      'License Plate Recognition',
      'Wheelchair Access',
      'Open Air / Surface'
    ],
    heightLimitMeters: 2.5,
    imageUrl: '/images/facilities/fac-2.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(202),
  },

  // 3. RAJKOT: Jubilee Garden
  {
    id: 'fac-3',
    name: 'Jubilee Garden Civic Perimeter Parking',
    tagline: 'Designated civic perimeter parking servicing Watson Museum and Dharmendra Road.',
    address: 'Jubilee Garden Perimeter, Near Watson Museum, Rajkot, Gujarat 360001',
    area: 'Dharmendra Road',
    city: 'Rajkot',
    state: 'Gujarat',
    verificationStatus: 'verified_municipal',
    source: 'RMC Heritage & Civic Center Designated Parking & OpenStreetMap',
    inventoryStatus: 'simulated_demo',
    operatingHours: '07:00 AM - 10:30 PM',
    pricingCurrency: '₹',
    distanceKm: 1.1,
    rating: 4.6,
    reviewCount: 285,
    hourlyRate: 15.0,
    totalSlots: 55,
    availableSlots: 24,
    coordinates: [22.3025, 70.7935],
    vehicleTypes: ['car', 'two-wheeler'],
    amenities: [
      '24/7 Security',
      'Wheelchair Access',
      'Covered / Indoor'
    ],
    heightLimitMeters: 2.2,
    imageUrl: '/images/facilities/fac-3.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(303),
  },

  // 4. RAJKOT: Crystal Mall
  {
    id: 'fac-4',
    name: 'Crystal Mall Multi-Deck Parking',
    tagline: 'Covered multi-tier commercial parking with dedicated EV chargers on Kalawad Road.',
    address: 'Opp. Rani Tower, Kalawad Road, Rajkot, Gujarat 360005',
    area: 'Kalawad Road',
    city: 'Rajkot',
    state: 'Gujarat',
    verificationStatus: 'verified_commercial',
    source: 'Verified Commercial Site & OpenStreetMap (Crystal Mall Kalawad Rd)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '09:30 AM - 11:30 PM',
    pricingCurrency: '₹',
    distanceKm: 2.4,
    rating: 4.9,
    reviewCount: 512,
    hourlyRate: 30.0,
    totalSlots: 110,
    availableSlots: 64,
    coordinates: [22.2922, 70.7815],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'EV Charging',
      'Covered / Indoor',
      '24/7 Security',
      'License Plate Recognition',
      'Valet Option',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.8,
    imageUrl: '/images/facilities/fac-4.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1543465077-db45d34b88a5?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(404),
  },

  // 5. RAJKOT: Reliance Mall 150ft Ring Road
  {
    id: 'fac-5',
    name: 'Reliance Mega Mall Parking Deck',
    tagline: 'High-capacity multi-level basement parking serving West Rajkot commercial district.',
    address: 'Near Indira Circle, 150 Feet Ring Road, Rajkot, Gujarat 360005',
    area: '150ft Ring Road',
    city: 'Rajkot',
    state: 'Gujarat',
    verificationStatus: 'verified_commercial',
    source: 'Verified Commercial Site & OpenStreetMap (Reliance Mall 150ft Ring Rd)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '09:00 AM - 11:00 PM',
    pricingCurrency: '₹',
    distanceKm: 3.2,
    rating: 4.7,
    reviewCount: 390,
    hourlyRate: 30.0,
    totalSlots: 85,
    availableSlots: 41,
    coordinates: [22.2858, 70.7685],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      '24/7 Security',
      'EV Charging',
      'License Plate Recognition',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.5,
    imageUrl: '/images/facilities/fac-5.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(505),
  },

  // 6. AHMEDABAD: Kankaria Lakefront Multi-Level
  {
    id: 'fac-6',
    name: 'Kankaria Lakefront Multi-Level Parking',
    tagline: 'Automated multi-level facility built by AMC serving Kankaria Lakefront and zoo visitors.',
    address: 'Gate No. 3, Kankaria Lakefront, Maninagar, Ahmedabad, Gujarat 380008',
    area: 'Maninagar',
    city: 'Ahmedabad',
    state: 'Gujarat',
    verificationStatus: 'verified_municipal',
    source: 'Ahmedabad Municipal Corporation (AMC) Smart City Multi-Level Project & OSM',
    inventoryStatus: 'simulated_demo',
    operatingHours: '06:00 AM - 11:00 PM',
    pricingCurrency: '₹',
    distanceKm: 215.0,
    rating: 4.8,
    reviewCount: 620,
    hourlyRate: 30.0,
    totalSlots: 140,
    availableSlots: 78,
    coordinates: [23.0063, 72.5997],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      '24/7 Security',
      'EV Charging',
      'License Plate Recognition',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.6,
    imageUrl: '/images/facilities/fac-6.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1526626607369-f89fe1ed77a9?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(606),
  },

  // 7. AHMEDABAD: C.G. Road Multi-Level
  {
    id: 'fac-7',
    name: 'C.G. Road Multi-Level Automated Parking',
    tagline: 'Central business corridor multi-tier parking with automated barrier and ALPR validation.',
    address: 'Chimanlal Girdharlal Rd, Navrangpura, Ahmedabad, Gujarat 380009',
    area: 'C.G. Road',
    city: 'Ahmedabad',
    state: 'Gujarat',
    verificationStatus: 'verified_municipal',
    source: 'AMC Smart City Automated Car Park & OpenStreetMap',
    inventoryStatus: 'simulated_demo',
    operatingHours: '08:00 AM - 11:30 PM',
    pricingCurrency: '₹',
    distanceKm: 218.0,
    rating: 4.9,
    reviewCount: 480,
    hourlyRate: 40.0,
    totalSlots: 120,
    availableSlots: 52,
    coordinates: [23.0338, 72.5568],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      '24/7 Security',
      'License Plate Recognition',
      'Valet Option',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.3,
    imageUrl: '/images/facilities/fac-1.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(707),
  },

  // 8. AHMEDABAD: Ahmedabad One Mall (Vastrapur)
  {
    id: 'fac-8',
    name: 'Ahmedabad One Mall Parking Deck',
    tagline: 'Two-level underground retail parking with EV charging bays adjacent to Vastrapur Lake.',
    address: 'Near Vastrapur Lake, Vastrapur, Ahmedabad, Gujarat 380054',
    area: 'Vastrapur',
    city: 'Ahmedabad',
    state: 'Gujarat',
    verificationStatus: 'verified_commercial',
    source: 'Verified Commercial Site & OpenStreetMap (Alpha One / Ahmedabad One)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '10:00 AM - 11:30 PM',
    pricingCurrency: '₹',
    distanceKm: 220.0,
    rating: 4.8,
    reviewCount: 750,
    hourlyRate: 40.0,
    totalSlots: 180,
    availableSlots: 92,
    coordinates: [23.0396, 72.5298],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      'EV Charging',
      '24/7 Security',
      'Wheelchair Access',
      'License Plate Recognition'
    ],
    heightLimitMeters: 2.5,
    imageUrl: '/images/facilities/fac-2.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(808),
  },

  // 9. SURAT: Surat Railway Station Multi-Level
  {
    id: 'fac-9',
    name: 'Surat Railway Station Multi-Level Car Parking',
    tagline: 'High-volume multimodal facility connecting Surat Junction and textile markets.',
    address: 'Railway Station Road, Varachha, Surat, Gujarat 395003',
    area: 'Varachha',
    city: 'Surat',
    state: 'Gujarat',
    verificationStatus: 'verified_municipal',
    source: 'Surat Municipal Corporation (SMC) & Indian Railways Multimodal Transport Hub',
    inventoryStatus: 'simulated_demo',
    operatingHours: '24/7 Accessible',
    pricingCurrency: '₹',
    distanceKm: 320.0,
    rating: 4.7,
    reviewCount: 560,
    hourlyRate: 30.0,
    totalSlots: 150,
    availableSlots: 68,
    coordinates: [21.2050, 72.8407],
    vehicleTypes: ['car', 'suv', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      '24/7 Security',
      'License Plate Recognition',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.7,
    imageUrl: '/images/facilities/fac-3.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(909),
  },

  // 10. SURAT: VR Surat Dumas Road
  {
    id: 'fac-10',
    name: 'VR Surat Dumas Road Retail Parking',
    tagline: 'Expansive surface and basement parking on Dumas Road with dedicated EV bays.',
    address: 'Dumas Rd, Magdalla, Surat, Gujarat 395007',
    area: 'Dumas Road',
    city: 'Surat',
    state: 'Gujarat',
    verificationStatus: 'verified_commercial',
    source: 'Verified Commercial Site & OpenStreetMap (VR Surat Dumas Road)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '10:00 AM - 11:00 PM',
    pricingCurrency: '₹',
    distanceKm: 328.0,
    rating: 4.8,
    reviewCount: 420,
    hourlyRate: 35.0,
    totalSlots: 130,
    availableSlots: 74,
    coordinates: [21.1442, 72.7562],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      'EV Charging',
      '24/7 Security',
      'Valet Option',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.6,
    imageUrl: '/images/facilities/fac-4.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1543465077-db45d34b88a5?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(1010),
  },

  // 11. VADODARA: Inorbit Mall
  {
    id: 'fac-11',
    name: 'Inorbit Mall Alembic Road Parking',
    tagline: 'Accessible multi-level facility serving Subhanpura and Gorwa shopping district.',
    address: 'Alembic Road, Subhanpura, Vadodara, Gujarat 390023',
    area: 'Gorwa',
    city: 'Vadodara',
    state: 'Gujarat',
    verificationStatus: 'verified_commercial',
    source: 'Verified Commercial Site & OpenStreetMap (Inorbit Mall Vadodara)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '09:30 AM - 11:00 PM',
    pricingCurrency: '₹',
    distanceKm: 275.0,
    rating: 4.8,
    reviewCount: 490,
    hourlyRate: 30.0,
    totalSlots: 110,
    availableSlots: 59,
    coordinates: [22.3168, 73.1664],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      'EV Charging',
      '24/7 Security',
      'License Plate Recognition',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.4,
    imageUrl: '/images/facilities/fac-5.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(1111),
  },

  // 12. GANDHINAGAR: Infocity IT Park
  {
    id: 'fac-12',
    name: 'Infocity IT Park Smart Parking',
    tagline: 'Broad IT corridor surface and covered parking serving software campuses and food courts.',
    address: 'Infocity IT Park, GH-0, Gandhinagar, Gujarat 382007',
    area: 'Infocity',
    city: 'Gandhinagar',
    state: 'Gujarat',
    verificationStatus: 'verified_commercial',
    source: 'Verified Commercial IT Complex & OpenStreetMap (Infocity Gandhinagar)',
    inventoryStatus: 'simulated_demo',
    operatingHours: '24/7 Accessible',
    pricingCurrency: '₹',
    distanceKm: 235.0,
    rating: 4.7,
    reviewCount: 365,
    hourlyRate: 25.0,
    totalSlots: 100,
    availableSlots: 62,
    coordinates: [23.1931, 72.6288],
    vehicleTypes: ['car', 'suv', 'ev', 'two-wheeler'],
    amenities: [
      'Covered / Indoor',
      'EV Charging',
      '24/7 Security',
      'Wheelchair Access'
    ],
    heightLimitMeters: 2.5,
    imageUrl: '/images/facilities/fac-6.jpg',
    fallbackImageUrl: 'https://images.unsplash.com/photo-1526626607369-f89fe1ed77a9?auto=format&fit=crop&w=800&q=80',
    floors: [1, 2],
    slots: generateSlots(1212),
  },
];
