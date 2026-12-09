/**
 * Geospatial & Geolocation Utilities for ZipSpot (Gujarat-First)
 */

export interface Coordinates {
  lat: number;
  lng: number;
  accuracy?: number;
}

export interface GeolocationErrorState {
  code: number;
  message: string;
  userGuidance: string;
}

// Centroids of major Gujarat smart mobility hubs
export const GUJARAT_CITY_CENTROIDS: Record<string, Coordinates> = {
  Rajkot: { lat: 22.3039, lng: 70.8022 },
  Ahmedabad: { lat: 23.0225, lng: 72.5714 },
  Surat: { lat: 21.1702, lng: 72.8311 },
  Vadodara: { lat: 22.3072, lng: 73.1812 },
  Gandhinagar: { lat: 23.2156, lng: 72.6369 },
};

/**
 * Calculate great-circle distance between two GPS coordinates using the Haversine formula
 * Returns distance in kilometers (km)
 */
export function calculateHaversineDistanceKm(
  lat1: number,
  lon1: number,
  lat2: number,
  lon2: number
): number {
  const R = 6371; // Earth's mean radius in km
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  const distance = R * c;
  return Number(distance.toFixed(2));
}

/**
 * Format distance for display with clear straight-line disclosure
 */
export function formatDistance(distanceKm: number): string {
  if (distanceKm < 1) {
    const meters = Math.round(distanceKm * 1000);
    return `${meters}m`;
  }
  return `${distanceKm.toFixed(1)} km`;
}

/**
 * Generate external navigation link (Google Maps / OpenStreetMap)
 */
export function getDirectionsUrl(lat: number, lng: number, facilityName?: string): string {
  const destinationQuery = encodeURIComponent(`${lat},${lng}${facilityName ? ` (${facilityName})` : ''}`);
  return `https://www.google.com/maps/dir/?api=1&destination=${destinationQuery}&travelmode=driving`;
}

/**
 * Obtain current user GPS coordinates via standard HTML5 Geolocation API
 * Handles timeouts, permission rejection, and insecure contexts cleanly
 */
export function getCurrentCoordinates(
  timeoutMs = 10000
): Promise<{ coordinates: Coordinates | null; error: GeolocationErrorState | null }> {
  return new Promise((resolve) => {
    if (typeof window === 'undefined' || !navigator.geolocation) {
      resolve({
        coordinates: null,
        error: {
          code: 0,
          message: 'Geolocation is not supported by your browser.',
          userGuidance: 'Please select Rajkot, Ahmedabad, or another Gujarat city from the city filter pills above.',
        },
      });
      return;
    }

    // Check if insecure context (geolocation requires HTTPS or localhost)
    if (window.location.protocol !== 'https:' && window.location.hostname !== 'localhost' && window.location.hostname !== '127.0.0.1') {
      resolve({
        coordinates: null,
        error: {
          code: -1,
          message: 'Location services require a secure HTTPS connection.',
          userGuidance: 'You can explore all Gujarat facilities using the city & locality filters below.',
        },
      });
      return;
    }

    navigator.geolocation.getCurrentPosition(
      (pos) => {
        resolve({
          coordinates: {
            lat: pos.coords.latitude,
            lng: pos.coords.longitude,
            accuracy: pos.coords.accuracy,
          },
          error: null,
        });
      },
      (err) => {
        let guidance = 'Please allow location permission in your browser to discover nearby bays.';
        if (err.code === err.PERMISSION_DENIED) {
          guidance = 'Location permission was denied. You can click the lock/settings icon in your browser address bar to allow location access, or select a Gujarat city below.';
        } else if (err.code === err.TIMEOUT) {
          guidance = 'Location request timed out. Please check your GPS signal or choose your destination city manually.';
        } else if (err.code === err.POSITION_UNAVAILABLE) {
          guidance = 'GPS position currently unavailable. Please verify device location services are turned on.';
        }

        resolve({
          coordinates: null,
          error: {
            code: err.code,
            message: err.message || 'Unable to retrieve location.',
            userGuidance: guidance,
          },
        });
      },
      {
        enableHighAccuracy: true,
        timeout: timeoutMs,
        maximumAge: 30000, // Cache for 30s
      }
    );
  });
}

/**
 * Find nearby alternatives for a parking facility (e.g. when full or low on spots)
 */
export function findNearbyAlternatives<T extends { id: string; coordinates: [number, number]; availableSlots: number; city: string }>(
  facilities: T[],
  currentFacilityId: string,
  limit = 3
): (T & { alternativeDistanceKm: number })[] {
  const current = facilities.find((f) => f.id === currentFacilityId);
  if (!current) return [];

  const [cLat, cLng] = current.coordinates;

  return facilities
    .filter((f) => f.id !== currentFacilityId && f.city === current.city && f.availableSlots > 0)
    .map((f) => ({
      ...f,
      alternativeDistanceKm: calculateHaversineDistanceKm(cLat, cLng, f.coordinates[0], f.coordinates[1]),
    }))
    .sort((a, b) => a.alternativeDistanceKm - b.alternativeDistanceKm)
    .slice(0, limit);
}
