export type VehicleType = 'car' | 'suv' | 'ev' | 'two-wheeler';

export type SlotStatus = 'available' | 'reserved' | 'occupied' | 'maintenance';

export type SlotType = 'standard' | 'ev' | 'accessible' | 'two-wheeler' | 'compact';

export interface ParkingSlot {
  id: string;
  floor: number;
  row: string;
  col: number;
  status: SlotStatus;
  type: SlotType;
  rateMultiplier: number;
  features: string[];
}

export interface ParkingFacility {
  id: string;
  name: string;
  tagline: string;
  address: string;
  area: string;
  city: string;
  state: string;
  verificationStatus: 'verified_municipal' | 'verified_commercial' | 'unverified';
  source: string;
  inventoryStatus: 'simulated_demo';
  operatingHours?: string;
  pricingCurrency?: string;
  distanceKm: number;
  rating: number;
  reviewCount: number;
  hourlyRate: number;
  totalSlots: number;
  availableSlots: number;
  coordinates: [number, number]; // [lat, lng]
  vehicleTypes: VehicleType[];
  amenities: string[];
  heightLimitMeters: number;
  imageUrl: string;
  fallbackImageUrl?: string;
  floors: number[];
  slots: ParkingSlot[];
}

export interface Booking {
  id: string;
  bookingReference: string;
  facilityId: string;
  facilityName: string;
  facilityAddress: string;
  slotId: string;
  slotType: SlotType;
  floor: number;
  vehicleType: VehicleType;
  vehiclePlate: string;
  driverName?: string;
  driverPhone?: string;
  date: string;
  startTime: string;
  endTime: string;
  durationHours: number;
  hourlyRate: number;
  totalAmount: number;
  status: 'active' | 'completed' | 'cancelled' | 'pending';
  paymentStatus?: 'completed' | 'pending_verification' | 'pending' | 'failed';
  paymentProvider?: 'RAZORPAY_TEST' | 'FAMPAY_UPI';
  createdAt: string;
  qrPayload: string;
}

export interface FilterState {
  searchQuery: string;
  city: string;
  area: string;
  vehicleType: VehicleType | 'all';
  maxPrice: number;
  onlyAvailable: boolean;
  amenities: string[];
  sortBy: 'distance' | 'price-asc' | 'price-desc' | 'rating' | 'availability';
}

export interface SearchParams {
  location: string;
  vehicleType: VehicleType;
  date: string;
  startTime: string;
  endTime: string;
}

export type AppRole = 'user' | 'attendant' | 'admin';

export interface Vehicle {
  id: string;
  user_id?: string;
  plate_number: string;
  vehicle_type: VehicleType;
  make_model: string;
  color?: string;
  is_default: boolean;
  created_at?: string;
}

export interface PaymentRecord {
  id: string;
  reservation_id: string;
  amount: number;
  currency: string;
  status: 'pending_verification' | 'completed' | 'refunded' | 'failed';
  provider: string;
  provider_reference: string;
  utr_number?: string | null;
  payer_upi?: string;
  payee_upi: string;
  verified_by?: string | null;
  verified_at?: string | null;
  refund_amount?: number;
  created_at: string;
}

export interface ParkingSession {
  id: string;
  reservation_id?: string;
  facility_id: string;
  slot_code: string;
  vehicle_plate: string;
  entry_time: string;
  exit_time?: string | null;
  overtime_minutes: number;
  overtime_amount: number;
  final_charge: number;
  status: 'active' | 'completed';
}

export interface AdminAnalytics {
  total_facilities: number;
  total_bays: number;
  occupied_bays: number;
  reserved_bays: number;
  available_bays: number;
  occupancy_rate_pct: number;
  today_reservations_count: number;
  total_verified_revenue_inr: number;
  pending_utr_verifications_count: number;
  cancelled_reservations_count: number;
}

export interface SmartMatchResult {
  facility: ParkingFacility;
  matchScore: number;
  reasons: string[];
  badge: 'Best Value' | 'Closest' | 'EV High Speed' | 'High Availability';
}
