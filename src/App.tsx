import React, { useState, useMemo, useEffect } from 'react';
import type { 
  FilterState, 
  ParkingFacility, 
  ParkingSlot, 
  SearchParams,
  AppRole 
} from './types';
import { MOCK_FACILITIES } from './data/mockData';
import { getStoredBookings } from './utils/storage';
import { fetchFacilitiesFromSupabase, supabase } from './services/supabase';
import { calculateHaversineDistanceKm, getCurrentCoordinates } from './utils/geolocation';
import { type AppLanguage } from './i18n/translations';
import { Navbar } from './components/Navbar';
import { HeroSection } from './components/HeroSection';
import { SmartMatch } from './components/SmartMatch';
import { ParkingDiscovery } from './components/ParkingDiscovery';
import { FacilityDetailModal } from './components/FacilityDetailModal';
import { SlotSelector } from './components/SlotSelector';
import { ReservationModal } from './components/ReservationModal';
import { MyBookingsModal } from './components/MyBookingsModal';
import { UserDashboard } from './components/UserDashboard';
import { AttendantDashboard } from './components/AttendantDashboard';
import { AdminDashboard } from './components/AdminDashboard';
import { AuthModal, type UserSession } from './components/AuthModal';
import { HowItWorks } from './components/HowItWorks';
import { Footer } from './components/Footer';
import { ArrowLeft } from 'lucide-react';

export const App: React.FC = () => {
  // Current Date string YYYY-MM-DD
  const [todayStr] = useState(() => new Date().toISOString().split('T')[0]);

  // Role Switcher: 'user' | 'attendant' | 'admin'
  const [currentRole, setCurrentRole] = useState<AppRole>('user');

  // Light / Night-Drive Theme State
  const [theme, setTheme] = useState<'light' | 'dark'>(() => {
    try {
      return localStorage.getItem('zipspot_theme') === 'dark' ? 'dark' : 'light';
    } catch {
      return 'light';
    }
  });

  // Multi-Language State (EN | GU | HI)
  const [language, setLanguage] = useState<AppLanguage>(() => {
    try {
      const saved = localStorage.getItem('zipspot_lang');
      return saved === 'gu' || saved === 'hi' ? saved : 'en';
    } catch {
      return 'en';
    }
  });

  useEffect(() => {
    document.documentElement.lang = language;
    try {
      localStorage.setItem('zipspot_lang', language);
    } catch {
      // ignore
    }
  }, [language]);

  useEffect(() => {
    document.documentElement.dataset.theme = theme;
    try {
      localStorage.setItem('zipspot_theme', theme);
    } catch {
      // ignore
    }
  }, [theme]);

  // Supabase User Auth & Session
  const [userSession, setUserSession] = useState<UserSession | null>(null);
  const [showAuthModal, setShowAuthModal] = useState(false);
  const [authModalMode, setAuthModalMode] = useState<'login' | 'signup' | 'forgot_password'>('login');

  // Supabase Live Facilities (initial fallback to MOCK_FACILITIES)
  const [facilities, setFacilities] = useState<ParkingFacility[]>(MOCK_FACILITIES);

  // Live Geolocation State
  const [userLocation, setUserLocation] = useState<[number, number] | null>(null);
  const [isLocating, setIsLocating] = useState(false);
  const [locationError, setLocationError] = useState<string | null>(null);
  const [isRefreshingAvailability, setIsRefreshingAvailability] = useState(false);

  // Search parameters from Hero
  const [searchParams, setSearchParams] = useState<SearchParams>({
    location: '',
    vehicleType: 'car',
    date: todayStr,
    startTime: '10:00',
    endTime: '13:00',
  });

  // Filter & Sort state for discovery
  const [filterState, setFilterState] = useState<FilterState>({
    searchQuery: '',
    city: 'All Cities',
    area: 'All Areas',
    vehicleType: 'all',
    maxPrice: 60.0,
    onlyAvailable: false,
    amenities: [],
    sortBy: 'distance',
  });

  // View mode: 'split' (Map + Cards side-by-side) or 'grid'
  const [viewMode, setViewMode] = useState<'split' | 'grid'>('split');

  // Interactive selections
  const [selectedFacility, setSelectedFacility] = useState<ParkingFacility | null>(
    MOCK_FACILITIES[0]
  );
  const [activeFacilityForDetail, setActiveFacilityForDetail] = useState<ParkingFacility | null>(null);
  const [activeFacilityForSlot, setActiveFacilityForSlot] = useState<ParkingFacility | null>(null);
  const [selectedSlotForBooking, setSelectedSlotForBooking] = useState<ParkingSlot | null>(null);

  // Modals & Dashboards
  const [showReservationModal, setShowReservationModal] = useState(false);
  const [showMyBookings, setShowMyBookings] = useState(false);
  const [showUserDashboard, setShowUserDashboard] = useState(false);
  const [showAttendantDashboard, setShowAttendantDashboard] = useState(false);
  const [showAdminDashboard, setShowAdminDashboard] = useState(false);
  const [bookingsVersion, setBookingsVersion] = useState(0);

  // Load facilities from Supabase PostgreSQL on mount
  useEffect(() => {
    let isMounted = true;
    fetchFacilitiesFromSupabase().then((data) => {
      if (isMounted && data && data.length > 0) {
        setFacilities(data);
        setSelectedFacility((prev) => prev ?? data[0]);
      }
    });
    return () => {
      isMounted = false;
    };
  }, []);

  // Supabase Auth Session Persistence & Listener
  useEffect(() => {
    let isMounted = true;

    const restoreSession = async () => {
      try {
        const { data: { session } } = await supabase.auth.getSession();
        if (session?.user && isMounted) {
          const { data: profile } = await supabase
            .from('profiles')
            .select('role, full_name, email')
            .eq('id', session.user.id)
            .maybeSingle();

          const loadedRole = (profile?.role as AppRole) || 'user';
          setUserSession({
            id: session.user.id,
            email: session.user.email || '',
            fullName: profile?.full_name || session.user.email?.split('@')[0] || 'Driver',
            role: loadedRole,
          });
          setCurrentRole(loadedRole);
        }
      } catch (err) {
        console.error('Session restore error:', err);
      }
    };

    restoreSession();

    const { data: authListener } = supabase.auth.onAuthStateChange(async (_event, session) => {
      if (session?.user && isMounted) {
        const { data: profile } = await supabase
          .from('profiles')
          .select('role, full_name, email')
          .eq('id', session.user.id)
          .maybeSingle();

        const loadedRole = (profile?.role as AppRole) || 'user';
        setUserSession({
          id: session.user.id,
          email: session.user.email || '',
          fullName: profile?.full_name || session.user.email?.split('@')[0] || 'Driver',
          role: loadedRole,
        });
      } else if (isMounted) {
        setUserSession(null);
      }
    });

    return () => {
      isMounted = false;
      authListener?.subscription?.unsubscribe();
    };
  }, []);

  const handleSignOut = async () => {
    try {
      await supabase.auth.signOut();
    } catch (err) {
      console.error('Sign out error:', err);
    } finally {
      setUserSession(null);
      setCurrentRole('user');
    }
  };

  // Handle Live Geolocation Discovery Trigger
  const handleLocateMe = async () => {
    setIsLocating(true);
    setLocationError(null);

    const { coordinates, error } = await getCurrentCoordinates(10000);
    setIsLocating(false);

    if (error || !coordinates) {
      setLocationError(error?.userGuidance || 'Unable to retrieve your current location.');
      return;
    }

    const userCoords: [number, number] = [coordinates.lat, coordinates.lng];
    setUserLocation(userCoords);

    // Calculate dynamic distances to all facilities
    const facilitiesWithDist = facilities.map((f) => ({
      ...f,
      distanceKm: calculateHaversineDistanceKm(coordinates.lat, coordinates.lng, f.coordinates[0], f.coordinates[1]),
    }));

    facilitiesWithDist.sort((a, b) => a.distanceKm - b.distanceKm);
    setFacilities(facilitiesWithDist);

    // Set filter state to sort by distance
    setFilterState((prev) => ({
      ...prev,
      city: 'All Cities',
      sortBy: 'distance',
    }));

    if (facilitiesWithDist.length > 0) {
      setSelectedFacility(facilitiesWithDist[0]);
    }

    // Scroll smoothly to discovery view
    const discoveryEl = document.getElementById('discovery');
    if (discoveryEl) {
      discoveryEl.scrollIntoView({ behavior: 'smooth' });
    }
  };

  // Manual Availability Refresh from Supabase
  const handleRefreshAvailability = async () => {
    setIsRefreshingAvailability(true);
    try {
      const liveData = await fetchFacilitiesFromSupabase();
      if (liveData && liveData.length > 0) {
        if (userLocation) {
          const updated = liveData.map((f) => ({
            ...f,
            distanceKm: calculateHaversineDistanceKm(userLocation[0], userLocation[1], f.coordinates[0], f.coordinates[1]),
          }));
          setFacilities(updated);
        } else {
          setFacilities(liveData);
        }
      }
    } catch (err) {
      console.error('Availability refresh error:', err);
    } finally {
      setIsRefreshingAvailability(false);
    }
  };

  // Read active bookings count
  const activeBookingsCount = useMemo(() => {
    void bookingsVersion;
    const all = getStoredBookings();
    return all.filter((b) => b.status === 'active').length;
  }, [bookingsVersion]);

  // Handle Search Execution from Hero
  const handleExecuteSearch = () => {
    setFilterState((prev) => ({
      ...prev,
      searchQuery: searchParams.location,
      vehicleType: searchParams.vehicleType,
    }));

    const discoveryEl = document.getElementById('discovery');
    if (discoveryEl) {
      discoveryEl.scrollIntoView({ behavior: 'smooth' });
    }
  };

  // Sync facility availableSlots dynamically with overlapping active/pending bookings
  const syncedFacilities = useMemo(() => {
    void bookingsVersion;
    const toMins = (t: string) => {
      const [h, m] = t.split(':').map(Number);
      return h * 60 + m;
    };
    const reqStart = toMins(searchParams.startTime);
    const reqEnd = toMins(searchParams.endTime);
    const bookings = getStoredBookings();

    return facilities.map((fac) => {
      const bookedSlotsForWindow = new Set(
        bookings
          .filter((b) => {
            if (b.status === 'cancelled' || b.status === 'completed') return false;
            if (b.facilityId !== fac.id || b.date !== searchParams.date) return false;
            const existStart = toMins(b.startTime);
            const existEnd = toMins(b.endTime);
            return reqStart < existEnd && reqEnd > existStart;
          })
          .map((b) => b.slotId)
      );

      if (bookedSlotsForWindow.size === 0) return fac;

      // Only subtract bays that aren't already marked non-available in static slot inventory
      const extraTaken = Array.from(bookedSlotsForWindow).filter((slotId) => {
        const s = fac.slots.find((item) => item.id === slotId);
        return !s || s.status === 'available';
      }).length;

      return {
        ...fac,
        availableSlots: Math.max(0, fac.availableSlots - extraTaken),
      };
    });
  }, [facilities, bookingsVersion, searchParams.date, searchParams.startTime, searchParams.endTime]);

  // Filtered and sorted facilities
  const filteredFacilities = useMemo(() => {
    return syncedFacilities.filter((fac) => {
      // 1. Search Query
      if (filterState.searchQuery.trim()) {
        const query = filterState.searchQuery.toLowerCase();
        const matchName = fac.name.toLowerCase().includes(query);
        const matchCity = fac.city ? fac.city.toLowerCase().includes(query) : false;
        const matchArea = fac.area.toLowerCase().includes(query);
        const matchAddress = fac.address.toLowerCase().includes(query);
        if (!matchName && !matchCity && !matchArea && !matchAddress) return false;
      }

      // 2. City
      if (filterState.city && filterState.city !== 'All Cities' && fac.city !== filterState.city) {
        return false;
      }

      // 3. Area
      if (filterState.area !== 'All Areas' && fac.area !== filterState.area) {
        return false;
      }

      // 4. Vehicle Type
      if (filterState.vehicleType !== 'all') {
        if (!fac.vehicleTypes.includes(filterState.vehicleType)) {
          return false;
        }
      }

      // 5. Max Price
      if (fac.hourlyRate > filterState.maxPrice) {
        return false;
      }

      // 6. High Availability Only
      if (filterState.onlyAvailable && fac.availableSlots < 20) {
        return false;
      }

      // 7. Amenities
      if (filterState.amenities.length > 0) {
        const hasAll = filterState.amenities.every((a) => fac.amenities.includes(a));
        if (!hasAll) return false;
      }

      return true;
    }).sort((a, b) => {
      switch (filterState.sortBy) {
        case 'distance': {
          const distA = userLocation
            ? calculateHaversineDistanceKm(userLocation[0], userLocation[1], a.coordinates[0], a.coordinates[1])
            : a.distanceKm;
          const distB = userLocation
            ? calculateHaversineDistanceKm(userLocation[0], userLocation[1], b.coordinates[0], b.coordinates[1])
            : b.distanceKm;
          return distA - distB;
        }
        case 'price-asc':
          return a.hourlyRate - b.hourlyRate;
        case 'price-desc':
          return b.hourlyRate - a.hourlyRate;
        case 'rating':
          return b.rating - a.rating;
        case 'availability':
          return b.availableSlots - a.availableSlots;
        default:
          return 0;
      }
    });
  }, [syncedFacilities, filterState, userLocation]);

  // Effective selected facility (tracks filtered list automatically when city/filters change)
  const effectiveSelectedFacility = useMemo(() => {
    if (selectedFacility && filteredFacilities.some((f) => f.id === selectedFacility.id)) {
      return selectedFacility;
    }
    return filteredFacilities[0] ?? null;
  }, [selectedFacility, filteredFacilities]);

  // Calculate duration in hours from searchParams
  const durationHours = useMemo(() => {
    const [sH, sM] = searchParams.startTime.split(':').map(Number);
    const [eH, eM] = searchParams.endTime.split(':').map(Number);
    const diffMins = (eH * 60 + eM) - (sH * 60 + sM);
    if (diffMins <= 0) return 3;
    return Number((diffMins / 60).toFixed(2));
  }, [searchParams.startTime, searchParams.endTime]);

  // Booked slot IDs for currently active facility and time window (overlap-aware)
  const activeBookedSlotIds = useMemo(() => {
    void bookingsVersion;
    if (!activeFacilityForSlot) return [];
    const toMins = (t: string) => {
      const [h, m] = t.split(':').map(Number);
      return h * 60 + m;
    };
    const reqStart = toMins(searchParams.startTime);
    const reqEnd = toMins(searchParams.endTime);

    const bookings = getStoredBookings();
    return bookings
      .filter((b) => {
        if (b.status === 'cancelled' || b.status === 'completed') return false;
        if (b.facilityId !== activeFacilityForSlot.id || b.date !== searchParams.date) return false;
        const existStart = toMins(b.startTime);
        const existEnd = toMins(b.endTime);
        return reqStart < existEnd && reqEnd > existStart;
      })
      .map((b) => b.slotId);
  }, [activeFacilityForSlot, searchParams.date, searchParams.startTime, searchParams.endTime, bookingsVersion]);

  // Close topmost modal on Escape key
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key !== 'Escape') return;
      if (showReservationModal) {
        setShowReservationModal(false);
        setSelectedSlotForBooking(null);
      } else if (activeFacilityForDetail) {
        setActiveFacilityForDetail(null);
      } else if (showMyBookings) {
        setShowMyBookings(false);
      } else if (showAuthModal) {
        setShowAuthModal(false);
      } else if (showUserDashboard) {
        setShowUserDashboard(false);
      } else if (showAttendantDashboard) {
        setShowAttendantDashboard(false);
      } else if (showAdminDashboard) {
        setShowAdminDashboard(false);
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [
    showReservationModal,
    activeFacilityForDetail,
    showMyBookings,
    showAuthModal,
    showUserDashboard,
    showAttendantDashboard,
    showAdminDashboard,
  ]);

  // Open slot selector for a specific facility
  const handleOpenSlotSelector = (fac: ParkingFacility) => {
    setActiveFacilityForSlot(fac);
    setSelectedFacility(fac);
    const slotEl = document.getElementById('slot-selector-section');
    if (slotEl) {
      slotEl.scrollIntoView({ behavior: 'smooth' });
    }
  };

  // When slot is selected from SlotSelector
  const handleSlotSelected = (slot: ParkingSlot) => {
    setSelectedSlotForBooking(slot);
    setShowReservationModal(true);
  };

  // Reset filters
  const handleResetFilters = () => {
    setFilterState({
      searchQuery: '',
      city: 'All Cities',
      area: 'All Areas',
      vehicleType: 'all',
      maxPrice: 60.0,
      onlyAvailable: false,
      amenities: [],
      sortBy: 'distance',
    });
  };

  return (
    <div className="app-shell" style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', background: 'var(--bg-subtle)' }}>
      {/* 1. TOP NAVBAR */}
      <Navbar
        currentRole={currentRole}
        onRoleChange={(role) => setCurrentRole(role)}
        onOpenUserDashboard={() => setShowUserDashboard(true)}
        onOpenAttendantDashboard={() => setShowAttendantDashboard(true)}
        onOpenAdminDashboard={() => setShowAdminDashboard(true)}
        activeBookingsCount={activeBookingsCount}
        onOpenMyBookings={() => setShowMyBookings(true)}
        onFindParkingClick={() => {
          document.getElementById('discovery')?.scrollIntoView({ behavior: 'smooth' });
        }}
        userSession={userSession}
        onOpenAuthModal={(m) => {
          setAuthModalMode(m || 'login');
          setShowAuthModal(true);
        }}
        onSignOut={handleSignOut}
        theme={theme}
        onToggleTheme={() => setTheme((prev) => (prev === 'light' ? 'dark' : 'light'))}
        language={language}
        onLanguageChange={setLanguage}
      />

      {/* 2. HERO SECTION */}
      <HeroSection
        searchParams={searchParams}
        onSearchParamsChange={(updates) => setSearchParams((prev) => ({ ...prev, ...updates }))}
        onExecuteSearch={handleExecuteSearch}
        onLocateMe={handleLocateMe}
        isLocating={isLocating}
        onSelectFacility={(fac) => {
          setSelectedFacility(fac);
          document.getElementById('discovery')?.scrollIntoView({ behavior: 'smooth' });
        }}
        language={language}
      />

      {/* 3. PARKING DISCOVERY & LISTINGS */}
      <div style={{ maxWidth: '1280px', margin: '0 auto', width: '100%', padding: '0 24px' }}>
        {/* ZipSpot Smart Match Recommendation Banner */}
        <div style={{ marginTop: '32px' }}>
          <SmartMatch
            facilities={syncedFacilities}
            selectedVehicleType={searchParams.vehicleType}
            selectedCity={filterState.city}
            maxBudget={filterState.maxPrice}
            onSelectFacility={handleOpenSlotSelector}
          />
        </div>
      </div>

      <ParkingDiscovery
        facilities={filteredFacilities}
        filterState={filterState}
        onFilterChange={(updates) => setFilterState((prev) => ({ ...prev, ...updates }))}
        onResetFilters={handleResetFilters}
        selectedFacility={effectiveSelectedFacility}
        onSelectFacility={(fac) => setSelectedFacility(fac)}
        onOpenDetails={(fac) => setActiveFacilityForDetail(fac)}
        onOpenSlotSelector={handleOpenSlotSelector}
        viewMode={viewMode}
        onToggleViewMode={setViewMode}
        userLocation={userLocation}
        onLocateMe={handleLocateMe}
        isLocating={isLocating}
        locationError={locationError}
        onDismissLocationError={() => setLocationError(null)}
        onRefreshAvailability={handleRefreshAvailability}
        isRefreshingAvailability={isRefreshingAvailability}
        theme={theme}
        language={language}
      />

      {/* 4. DEDICATED INTERACTIVE SLOT SELECTOR SECTION (WHEN ACTIVE) */}
      {activeFacilityForSlot && (
        <section
          id="slot-selector-section"
          style={{
            padding: '20px 24px 50px 24px',
            maxWidth: '1280px',
            margin: '0 auto',
            width: '100%',
          }}
        >
          <div
            style={{
              marginBottom: '16px',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
            }}
          >
            <button
              onClick={() => setActiveFacilityForSlot(null)}
              className="btn-secondary"
              style={{ padding: '8px 16px', fontSize: '0.85rem' }}
            >
              <ArrowLeft size={16} />
              <span>Back to All Facilities</span>
            </button>
            <span className="badge badge-emerald">
              ● Live Floor Sync Active
            </span>
          </div>

          <SlotSelector
            facility={activeFacilityForSlot}
            durationHours={durationHours}
            initialVehicleType={searchParams.vehicleType}
            onSlotSelected={handleSlotSelected}
            onClose={() => setActiveFacilityForSlot(null)}
            bookedSlotIds={activeBookedSlotIds}
            bookingDate={searchParams.date}
            startTime={searchParams.startTime}
            endTime={searchParams.endTime}
          />
        </section>
      )}

      {/* 5. HOW IT WORKS */}
      <HowItWorks language={language} />

      {/* 6. FOOTER */}
      <Footer
        onFindParkingClick={() => {
          document.getElementById('discovery')?.scrollIntoView({ behavior: 'smooth' });
        }}
      />

      {/* MODAL 0: Supabase Authentication Modal (Login / Sign Up / Forgot Password) */}
      <AuthModal
        isOpen={showAuthModal}
        onClose={() => setShowAuthModal(false)}
        initialMode={authModalMode}
        onAuthSuccess={(session) => {
          setUserSession(session);
          setCurrentRole(session.role);
        }}
      />

      {/* MODAL 1: Facility Detail Modal */}
      {activeFacilityForDetail && (
        <FacilityDetailModal
          facility={activeFacilityForDetail}
          onClose={() => setActiveFacilityForDetail(null)}
          onOpenSlotSelector={handleOpenSlotSelector}
        />
      )}

      {/* MODAL 2: Full Reservation Modal & Digital Pass (FamPay Integrated) */}
      {showReservationModal && activeFacilityForSlot && selectedSlotForBooking && (
        <ReservationModal
          facility={activeFacilityForSlot}
          slot={selectedSlotForBooking}
          date={searchParams.date}
          startTime={searchParams.startTime}
          endTime={searchParams.endTime}
          durationHours={durationHours}
          initialVehicleType={searchParams.vehicleType}
          onClose={() => {
            setShowReservationModal(false);
            setSelectedSlotForBooking(null);
          }}
          onBookingConfirmed={() => {
            setBookingsVersion((v) => v + 1);
          }}
          onViewMyBookings={() => {
            setShowReservationModal(false);
            setShowMyBookings(true);
          }}
        />
      )}

      {/* MODAL 3: My Bookings & Passes Drawer/Modal */}
      {showMyBookings && (
        <MyBookingsModal
          onClose={() => setShowMyBookings(false)}
          onRefreshBookings={() => setBookingsVersion((v) => v + 1)}
          language={language}
        />
      )}

      {/* MODAL 4: User Dashboard (Vehicles & Passes) */}
      <UserDashboard
        isOpen={showUserDashboard}
        onClose={() => setShowUserDashboard(false)}
      />

      {/* MODAL 5: Attendant Dashboard (Barrier Scanner & UTR Approvals) */}
      <AttendantDashboard
        isOpen={showAttendantDashboard}
        onClose={() => setShowAttendantDashboard(false)}
        facilities={syncedFacilities}
      />

      {/* MODAL 6: Admin Dashboard (Supabase KPIs & Maintenance) */}
      <AdminDashboard
        isOpen={showAdminDashboard}
        onClose={() => setShowAdminDashboard(false)}
        facilities={syncedFacilities}
      />
    </div>
  );
};

export default App;
