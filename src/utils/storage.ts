import type { Booking } from '../types';

const STORAGE_KEY = 'zipspot_bookings_v2';

// Initial sample booking for authentic user demonstration
const SEED_BOOKINGS: Booking[] = [
  {
    id: 'demo-booking-1',
    bookingReference: 'ZIP-2026-8842',
    facilityId: 'fac-1',
    facilityName: 'Sarveshwar Chowk Municipal Pay & Park',
    facilityAddress: 'Dr. Yagnik Road, Near Imperial Palace Hotel, Rajkot',
    slotId: 'E-02',
    slotType: 'ev',
    floor: 1,
    vehicleType: 'ev',
    vehiclePlate: 'GJ-03-EV-2024',
    driverName: 'Aarav Patel',
    driverPhone: '+91 98250 12345',
    date: new Date().toISOString().split('T')[0],
    startTime: '10:00',
    endTime: '14:00',
    durationHours: 4,
    hourlyRate: 20.0,
    totalAmount: 80.0,
    status: 'active',
    paymentStatus: 'completed',
    paymentProvider: 'RAZORPAY_TEST',
    createdAt: new Date(Date.now() - 3600000 * 2).toISOString(),
    qrPayload: 'ZIPSPOT:PASS:ZIP-2026-8842:fac-1:E-02:GJ-03-EV-2024',
  },
];

export function getStoredBookings(): Booking[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(SEED_BOOKINGS));
      return SEED_BOOKINGS;
    }
    return JSON.parse(raw);
  } catch (err) {
    console.error('Failed to read from localStorage:', err);
    return SEED_BOOKINGS;
  }
}

export function saveBooking(booking: Booking): void {
  try {
    const current = getStoredBookings();
    const updated = [booking, ...current.filter((b) => b.id !== booking.id)];
    localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
  } catch (err) {
    console.error('Failed to save to localStorage:', err);
  }
}

export function cancelBooking(bookingId: string): void {
  try {
    const current = getStoredBookings();
    const updated = current.map((b) =>
      b.id === bookingId ? { ...b, status: 'cancelled' as const } : b
    );
    localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
  } catch (err) {
    console.error('Failed to cancel booking:', err);
  }
}

/**
 * Checks if a slot has an overlapping active booking
 */
export function checkSlotConflict(
  facilityId: string,
  slotId: string,
  date: string,
  startTime: string,
  endTime: string,
  excludeBookingId?: string
): { hasConflict: boolean; conflictingBooking?: Booking } {
  const bookings = getStoredBookings();

  const convertToMinutes = (timeStr: string) => {
    const [h, m] = timeStr.split(':').map(Number);
    return h * 60 + m;
  };

  const newStart = convertToMinutes(startTime);
  const newEnd = convertToMinutes(endTime);

  const conflict = bookings.find((b) => {
    if (b.id === excludeBookingId) return false;
    if (b.status === 'cancelled') return false;
    if (b.facilityId !== facilityId || b.slotId !== slotId) return false;
    if (b.date !== date) return false;

    const existStart = convertToMinutes(b.startTime);
    const existEnd = convertToMinutes(b.endTime);

    // Overlap condition: startA < endB && endA > startB
    return newStart < existEnd && newEnd > existStart;
  });

  return {
    hasConflict: !!conflict,
    conflictingBooking: conflict,
  };
}

/**
 * Extends an active reservation's endTime by extraHours (default 1 hr),
 * checking for slot conflicts and updating duration & totalAmount.
 */
export function extendBooking(
  bookingId: string,
  extraHours: number = 1
): { success: boolean; booking?: Booking; error?: string } {
  try {
    const current = getStoredBookings();
    const target = current.find((b) => b.id === bookingId);
    if (!target) {
      return { success: false, error: 'Reservation not found.' };
    }
    if (target.status !== 'active') {
      return { success: false, error: 'Only active reservations can be extended.' };
    }

    const [eH, eM] = target.endTime.split(':').map(Number);
    const totalEndMins = eH * 60 + eM + Math.round(extraHours * 60);
    if (totalEndMins > 23 * 60 + 59) {
      return { success: false, error: 'Cannot extend past 23:59 on the same day.' };
    }

    const nextH = String(Math.floor(totalEndMins / 60)).padStart(2, '0');
    const nextM = String(totalEndMins % 60).padStart(2, '0');
    const newEndTime = `${nextH}:${nextM}`;

    const conflict = checkSlotConflict(
      target.facilityId,
      target.slotId,
      target.date,
      target.startTime,
      newEndTime,
      target.id
    );
    if (conflict.hasConflict) {
      return {
        success: false,
        error: `Bay ${target.slotId} is already reserved at ${conflict.conflictingBooking?.startTime}.`,
      };
    }

    const newDuration = Number((target.durationHours + extraHours).toFixed(2));
    const addedCost = Number((target.hourlyRate * extraHours).toFixed(2));
    const updatedBooking: Booking = {
      ...target,
      endTime: newEndTime,
      durationHours: newDuration,
      totalAmount: Number((target.totalAmount + addedCost).toFixed(2)),
    };

    const updated = current.map((b) => (b.id === bookingId ? updatedBooking : b));
    localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
    return { success: true, booking: updatedBooking };
  } catch (err) {
    console.error('Failed to extend booking:', err);
    return { success: false, error: 'Unable to extend reservation.' };
  }
}
