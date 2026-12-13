import React, { useState } from 'react';
import type { FilterState, ParkingFacility } from '../types';
import { GUJARAT_CITIES, POPULAR_AREAS, AMENITY_FILTERS, MOCK_FACILITIES } from '../data/mockData';
import { getTranslations, type AppLanguage } from '../i18n/translations';
import { InteractiveMap } from './InteractiveMap';
import { FacilityCard } from './FacilityCard';
import { 
  Search, 
  MapPin, 
  SlidersHorizontal, 
  RotateCcw, 
  Grid3X3, 
  Layout, 
  Check, 
  Sparkles,
  Info,
  Maximize2,
  Navigation,
  RefreshCw,
  AlertTriangle,
  X,
  Loader2,
  Heart
} from 'lucide-react';

interface ParkingDiscoveryProps {
  facilities: ParkingFacility[];
  filterState: FilterState;
  onFilterChange: (updates: Partial<FilterState>) => void;
  onResetFilters: () => void;
  selectedFacility: ParkingFacility | null;
  onSelectFacility: (fac: ParkingFacility) => void;
  onOpenDetails: (fac: ParkingFacility) => void;
  onOpenSlotSelector: (fac: ParkingFacility) => void;
  viewMode: 'split' | 'grid';
  onToggleViewMode: (mode: 'split' | 'grid') => void;
  userLocation?: [number, number] | null;
  onLocateMe?: () => void;
  isLocating?: boolean;
  locationError?: string | null;
  onDismissLocationError?: () => void;
  onRefreshAvailability?: () => void;
  isRefreshingAvailability?: boolean;
  theme?: 'light' | 'dark';
  language?: AppLanguage;
}

export const ParkingDiscovery: React.FC<ParkingDiscoveryProps> = ({
  facilities,
  filterState,
  onFilterChange,
  onResetFilters,
  selectedFacility,
  onSelectFacility,
  onOpenDetails,
  onOpenSlotSelector,
  viewMode,
  onToggleViewMode,
  userLocation,
  onLocateMe,
  isLocating = false,
  locationError,
  onDismissLocationError,
  onRefreshAvailability,
  isRefreshingAvailability = false,
  theme = 'light',
  language = 'en',
}) => {
  const t = getTranslations(language);
  const [showAdvancedFilters, setShowAdvancedFilters] = useState(false);
  const [isMapExpanded, setIsMapExpanded] = useState(false);
  const [showingAlternativesForId, setShowingAlternativesForId] = useState<string | null>(null);
  const [onlyFavorites, setOnlyFavorites] = useState(false);
  const [favoriteIds, setFavoriteIds] = useState<string[]>(() => {
    try {
      const saved = localStorage.getItem('zipspot_favorites');
      return saved ? (JSON.parse(saved) as string[]) : [];
    } catch {
      return [];
    }
  });

  const toggleFavorite = (e: React.MouseEvent, facId: string) => {
    e.stopPropagation();
    setFavoriteIds((prev) => {
      const next = prev.includes(facId) ? prev.filter((id) => id !== facId) : [...prev, facId];
      try {
        localStorage.setItem('zipspot_favorites', JSON.stringify(next));
      } catch {
        // ignore
      }
      return next;
    });
  };

  const displayedFacilities = onlyFavorites
    ? facilities.filter((f) => favoriteIds.includes(f.id))
    : facilities;

  const toggleAmenity = (amenity: string) => {
    const current = filterState.amenities;
    if (current.includes(amenity)) {
      onFilterChange({ amenities: current.filter((a) => a !== amenity) });
    } else {
      onFilterChange({ amenities: [...current, amenity] });
    }
  };

  return (
    <section id="discovery" style={{ padding: '40px 24px 60px 24px', maxWidth: '1280px', margin: '0 auto' }}>
      {/* Section Header */}
      <div
        id="map-section"
        style={{
          display: 'flex',
          flexWrap: 'wrap',
          justifyContent: 'space-between',
          alignItems: 'flex-end',
          gap: '16px',
          marginBottom: '20px',
        }}
      >
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px', flexWrap: 'wrap' }}>
            <span className="badge badge-emerald">
              <Sparkles size={12} /> Gujarat Urban Mobility Network
            </span>
            <span style={{ fontSize: '0.85rem', color: '#64748B' }}>
              Showing {displayedFacilities.length} verified parking facilities ({filterState.city || 'All Cities'})
            </span>

            {/* Availability Freshness Indicator & Manual Sync */}
            <div
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
                background: '#F1F5F9',
                padding: '3px 10px',
                borderRadius: '9999px',
                fontSize: '0.75rem',
                color: '#475569',
                fontWeight: 600,
              }}
            >
              <span style={{ width: 7, height: 7, borderRadius: '50%', background: '#10B981' }} />
              <span>Realtime Synced</span>
              {onRefreshAvailability && (
                <button
                  onClick={onRefreshAvailability}
                  disabled={isRefreshingAvailability}
                  title="Refresh live availability from Supabase"
                  style={{
                    border: 'none',
                    background: 'none',
                    color: '#059669',
                    cursor: 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    padding: 0,
                  }}
                >
                  <RefreshCw size={11} className={isRefreshingAvailability ? 'animate-spin' : ''} />
                </button>
              )}
            </div>
          </div>

          <h2 style={{ fontSize: '2.1rem', color: '#0A192F', margin: 0, letterSpacing: '-0.02em', fontWeight: 800 }}>
            {t.discoveryHeading}
          </h2>
        </div>

        {/* View Switcher: Split (Map + Cards), Maximize Map, vs Grid */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <div style={{ background: '#F1F5F9', padding: '4px', borderRadius: '12px', display: 'flex', gap: '4px' }}>
            <button
              onClick={() => {
                onToggleViewMode('split');
                setIsMapExpanded(false);
              }}
              style={{
                padding: '8px 14px',
                borderRadius: '8px',
                fontSize: '0.85rem',
                fontWeight: 600,
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                background: viewMode === 'split' && !isMapExpanded ? '#0F172A' : 'transparent',
                color: viewMode === 'split' && !isMapExpanded ? '#FFFFFF' : '#475569',
                border: 'none',
                cursor: 'pointer',
                transition: 'all 0.2s',
              }}
              title="Split View: Map on Left, Cards on Right"
            >
              <Layout size={16} />
              <span>Map & Cards</span>
            </button>

            <button
              onClick={() => {
                onToggleViewMode('split');
                setIsMapExpanded(true);
              }}
              style={{
                padding: '8px 14px',
                borderRadius: '8px',
                fontSize: '0.85rem',
                fontWeight: 600,
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                background: viewMode === 'split' && isMapExpanded ? '#059669' : 'transparent',
                color: viewMode === 'split' && isMapExpanded ? '#FFFFFF' : '#475569',
                border: 'none',
                cursor: 'pointer',
                transition: 'all 0.2s',
              }}
              title="Expanded Map: Full-Width Panoramic Map View"
            >
              <Maximize2 size={16} />
              <span>Expanded Map</span>
            </button>

            <button
              onClick={() => {
                onToggleViewMode('grid');
                setIsMapExpanded(false);
              }}
              style={{
                padding: '8px 14px',
                borderRadius: '8px',
                fontSize: '0.85rem',
                fontWeight: 600,
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                background: viewMode === 'grid' ? '#0F172A' : 'transparent',
                color: viewMode === 'grid' ? '#FFFFFF' : '#475569',
                border: 'none',
                cursor: 'pointer',
                transition: 'all 0.2s',
              }}
              title="Full Grid: Multi-Column Facility Cards"
            >
              <Grid3X3 size={16} />
              <span>Full Grid</span>
            </button>
          </div>
        </div>
      </div>

      {/* Geolocation Feedback / Error Banner if Permission Denied */}
      {locationError && (
        <div
          style={{
            background: '#FEF2F2',
            border: '1px solid #FCA5A5',
            borderRadius: '16px',
            padding: '12px 18px',
            marginBottom: '20px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            gap: '12px',
            fontSize: '0.86rem',
            color: '#991B1B',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <AlertTriangle size={18} color="#DC2626" style={{ flexShrink: 0 }} />
            <span>{locationError}</span>
          </div>
          {onDismissLocationError && (
            <button
              onClick={onDismissLocationError}
              style={{
                border: 'none',
                background: 'none',
                color: '#991B1B',
                cursor: 'pointer',
                padding: '2px',
              }}
            >
              <X size={16} />
            </button>
          )}
        </div>
      )}

      {/* Filter Toolbar Card */}
      <div
        className="surface-panel"
        style={{
          background: '#FFFFFF',
          borderRadius: '20px',
          padding: '20px',
          boxShadow: '0 4px 16px rgba(15, 23, 42, 0.05)',
          border: '1px solid #E2E8F0',
          marginBottom: '28px',
        }}
      >
        {/* City Filter Pills with Near Me GPS action */}
        <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '8px', marginBottom: '18px', paddingBottom: '14px', borderBottom: '1px solid #F1F5F9' }}>
          <span style={{ fontSize: '0.8rem', fontWeight: 700, color: '#475569', display: 'flex', alignItems: 'center', gap: '6px', marginRight: '6px' }}>
            <MapPin size={15} color="#059669" /> CITIES:
          </span>

          {/* Near Me GPS Trigger Button */}
          {onLocateMe && (
            <button
              type="button"
              onClick={onLocateMe}
              disabled={isLocating}
              style={{
                padding: '6px 14px',
                borderRadius: '16px',
                fontSize: '0.82rem',
                fontWeight: 700,
                background: userLocation ? '#2563EB' : '#EFF6FF',
                color: userLocation ? '#FFFFFF' : '#1D4ED8',
                border: userLocation ? '1px solid #2563EB' : '1px solid #BFDBFE',
                cursor: isLocating ? 'wait' : 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                boxShadow: userLocation ? '0 2px 8px rgba(37, 99, 235, 0.3)' : 'none',
                transition: 'all 0.15s ease',
              }}
              title="Use GPS to detect nearby parking facilities"
            >
              {isLocating ? (
                <Loader2 size={14} className="animate-spin" />
              ) : (
                <Navigation size={14} />
              )}
              <span>{isLocating ? 'Locating...' : userLocation ? '📍 Near Me (Active)' : '📍 Near Me (GPS)'}</span>
            </button>
          )}

          {GUJARAT_CITIES.map((city) => {
            const active = (filterState.city || 'All Cities') === city;
            const count = city === 'All Cities'
              ? MOCK_FACILITIES.length
              : MOCK_FACILITIES.filter((f) => f.city === city).length;

            return (
              <button
                key={city}
                type="button"
                onClick={() => onFilterChange({ city })}
                style={{
                  padding: '6px 14px',
                  borderRadius: '16px',
                  fontSize: '0.82rem',
                  fontWeight: 700,
                  background: active ? '#059669' : '#F8FAFC',
                  color: active ? '#FFFFFF' : '#334155',
                  border: active ? '1px solid #059669' : '1px solid #CBD5E1',
                  cursor: 'pointer',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  transition: 'all 0.15s ease',
                  boxShadow: active ? '0 2px 8px rgba(5, 150, 105, 0.25)' : 'none',
                }}
              >
                <span>{city}</span>
                <span style={{ fontSize: '0.72rem', opacity: 0.85 }}>({count})</span>
              </button>
            );
          })}
        </div>

        {/* Row 1: Search, Area, Vehicle type & Sort */}
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))',
            gap: '12px',
            alignItems: 'center',
          }}
        >
          {/* Text Search */}
          <div style={{ position: 'relative' }}>
            <Search size={16} color="#94A3B8" style={{ position: 'absolute', left: '12px', top: '12px' }} />
            <input
              id="discovery-search"
              name="discovery-search"
              aria-label="Search parking facilities or streets"
              type="text"
              value={filterState.searchQuery}
              onChange={(e) => onFilterChange({ searchQuery: e.target.value })}
              placeholder="Search Sarveshwar Chowk, Kalawad Rd, Kankaria..."
              style={{
                width: '100%',
                padding: '10px 14px 10px 36px',
                borderRadius: '10px',
                border: '1px solid #CBD5E1',
                fontSize: '0.88rem',
                outline: 'none',
              }}
            />
          </div>

          {/* Area Dropdown */}
          <div>
            <select
              id="discovery-area"
              name="discovery-area"
              aria-label="Filter by area"
              value={filterState.area}
              onChange={(e) => onFilterChange({ area: e.target.value })}
              style={{
                width: '100%',
                padding: '10px 12px',
                borderRadius: '10px',
                border: '1px solid #CBD5E1',
                fontSize: '0.88rem',
                background: '#FFFFFF',
                outline: 'none',
              }}
            >
              {POPULAR_AREAS.map((a) => (
                <option key={a} value={a}>
                  {a}
                </option>
              ))}
            </select>
          </div>

          {/* Vehicle Type Filter */}
          <div>
            <select
              id="discovery-vehicle-type"
              name="discovery-vehicle-type"
              aria-label="Filter by vehicle category"
              value={filterState.vehicleType}
              onChange={(e) => onFilterChange({ vehicleType: e.target.value as any })}
              style={{
                width: '100%',
                padding: '10px 12px',
                borderRadius: '10px',
                border: '1px solid #CBD5E1',
                fontSize: '0.88rem',
                background: '#FFFFFF',
                outline: 'none',
              }}
            >
              <option value="all">All Vehicles (Car, SUV, EV, Bike)</option>
              <option value="car">Car & Compacts</option>
              <option value="ev">⚡ EV Fast Charging Bays Only</option>
              <option value="two-wheeler">🏍️ Two-Wheeler Dedicated</option>
            </select>
          </div>

          {/* Sorting */}
          <div>
            <select
              id="discovery-sort"
              name="discovery-sort"
              aria-label="Sort parking facilities"
              value={filterState.sortBy}
              onChange={(e) => onFilterChange({ sortBy: e.target.value as any })}
              style={{
                width: '100%',
                padding: '10px 12px',
                borderRadius: '10px',
                border: '1px solid #CBD5E1',
                fontSize: '0.88rem',
                background: '#FFFFFF',
                outline: 'none',
              }}
            >
              <option value="distance">Sort: Nearest First (Straight-Line)</option>
              <option value="price-asc">Sort: Price (Low to High)</option>
              <option value="price-desc">Sort: Price (High to Low)</option>
              <option value="rating">Sort: Highest Rated</option>
              <option value="availability">Sort: Most Available Spots</option>
            </select>
          </div>
        </div>

        {/* Row 2: Secondary Filters & Toggle */}
        <div
          style={{
            display: 'flex',
            flexWrap: 'wrap',
            justifyContent: 'space-between',
            alignItems: 'center',
            gap: '12px',
            marginTop: '16px',
            paddingTop: '14px',
            borderTop: '1px solid #F1F5F9',
          }}
        >
          {/* Quick Price, Favorites & Availability checkboxes */}
          <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '16px' }}>
            <label htmlFor="discovery-only-available" style={{ display: 'flex', alignItems: 'center', gap: '8px', cursor: 'pointer', fontSize: '0.85rem', fontWeight: 600, color: '#334155' }}>
              <input
                id="discovery-only-available"
                name="discovery-only-available"
                type="checkbox"
                checked={filterState.onlyAvailable}
                onChange={(e) => onFilterChange({ onlyAvailable: e.target.checked })}
                style={{ width: 16, height: 16, accentColor: '#059669' }}
              />
              <span>High Availability Only (&gt;20 Spots)</span>
            </label>

            <label htmlFor="discovery-only-favorites" style={{ display: 'flex', alignItems: 'center', gap: '6px', cursor: 'pointer', fontSize: '0.85rem', fontWeight: 600, color: onlyFavorites ? '#E11D48' : '#334155' }}>
              <input
                id="discovery-only-favorites"
                name="discovery-only-favorites"
                type="checkbox"
                checked={onlyFavorites}
                onChange={(e) => setOnlyFavorites(e.target.checked)}
                style={{ width: 16, height: 16, accentColor: '#E11D48' }}
              />
              <Heart size={14} fill={onlyFavorites ? '#E11D48' : 'none'} color="#E11D48" />
              <span>Saved ({favoriteIds.length})</span>
            </label>

            {/* Max Hourly Rate slider (INR) */}
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '0.85rem' }}>
              <label htmlFor="discovery-max-price" style={{ color: '#64748B' }}>Max Rate:</label>
              <input
                id="discovery-max-price"
                name="discovery-max-price"
                type="range"
                min="15"
                max="60"
                step="5"
                value={filterState.maxPrice}
                onChange={(e) => onFilterChange({ maxPrice: Number(e.target.value) })}
                style={{ width: '100px', accentColor: '#059669' }}
              />
              <strong style={{ color: '#0A192F' }}>₹{filterState.maxPrice.toFixed(0)}/hr</strong>
            </div>
          </div>

          {/* Advanced Amenities toggle & Reset */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <button
              onClick={() => setShowAdvancedFilters(!showAdvancedFilters)}
              style={{
                fontSize: '0.85rem',
                color: '#059669',
                fontWeight: 600,
                display: 'flex',
                alignItems: 'center',
                gap: '4px',
                padding: '6px 10px',
                borderRadius: '8px',
                background: '#ECFDF5',
                border: 'none',
                cursor: 'pointer',
              }}
            >
              <SlidersHorizontal size={14} />
              <span>{showAdvancedFilters ? 'Hide Amenities' : 'Filter Amenities'}</span>
            </button>

            <button
              onClick={onResetFilters}
              style={{
                fontSize: '0.85rem',
                color: '#64748B',
                display: 'flex',
                alignItems: 'center',
                gap: '4px',
                padding: '6px 10px',
                border: 'none',
                background: 'transparent',
                cursor: 'pointer',
              }}
              title="Reset all filters"
            >
              <RotateCcw size={14} />
              <span>Reset</span>
            </button>
          </div>
        </div>

        {/* Expandable Amenities Filter Chips */}
        {showAdvancedFilters && (
          <div
            style={{
              marginTop: '14px',
              paddingTop: '14px',
              borderTop: '1px solid #F1F5F9',
              display: 'flex',
              flexWrap: 'wrap',
              gap: '8px',
            }}
          >
            {AMENITY_FILTERS.map((amenity) => {
              const active = filterState.amenities.includes(amenity);
              return (
                <button
                  key={amenity}
                  onClick={() => toggleAmenity(amenity)}
                  style={{
                    padding: '6px 12px',
                    borderRadius: '20px',
                    fontSize: '0.8rem',
                    fontWeight: 600,
                    display: 'flex',
                    alignItems: 'center',
                    gap: '6px',
                    background: active ? '#059669' : '#F8FAFC',
                    color: active ? '#FFFFFF' : '#475569',
                    border: '1px solid ' + (active ? '#059669' : '#CBD5E1'),
                    cursor: 'pointer',
                    transition: 'all 0.15s ease',
                  }}
                >
                  {active && <Check size={12} strokeWidth={3} />}
                  <span>{amenity}</span>
                </button>
              );
            })}
          </div>
        )}
      </div>

      {/* Facilities Empty State */}
      {displayedFacilities.length === 0 ? (
        <div
          style={{
            background: '#FFFFFF',
            borderRadius: '24px',
            padding: '50px 24px',
            textAlign: 'center',
            border: '1px solid #E2E8F0',
            boxShadow: '0 4px 16px rgba(15, 23, 42, 0.05)',
          }}
        >
          <div
            style={{
              width: 56,
              height: 56,
              borderRadius: '50%',
              background: '#F1F5F9',
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              marginBottom: '14px',
            }}
          >
            <Info size={28} color="#64748B" />
          </div>
          <h3 style={{ fontSize: '1.25rem', color: '#0A192F', marginBottom: '8px' }}>
            No parking facilities match your search criteria in {filterState.city || 'Gujarat'}
          </h3>
          <p style={{ color: '#64748B', maxWidth: '440px', margin: '0 auto 20px auto', fontSize: '0.9rem' }}>
            Try selecting "All Cities", increasing your max price budget, or resetting filters to explore all Gujarat smart parking decks.
          </p>
          <button onClick={() => { setOnlyFavorites(false); onResetFilters(); }} className="btn-primary">
            <RotateCcw size={16} />
            <span>Reset All Filters</span>
          </button>
        </div>
      ) : (
        /* Discovery Layout: Split View (Map + Cards) OR Full Grid */
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: isMapExpanded
              ? '1fr'
              : viewMode === 'split'
              ? 'minmax(460px, 58%) minmax(320px, 42%)'
              : '1fr',
            gap: '24px',
            alignItems: 'start',
          }}
          className={viewMode === 'split' && !isMapExpanded ? 'discovery-split-container' : ''}
        >
          {/* Split / Expanded Mode: Embedded Leaflet Map */}
          {viewMode === 'split' && (
            <div
              className="discovery-map-wrapper"
              style={{
                position: isMapExpanded ? 'relative' : 'sticky',
                top: '90px',
                height: isMapExpanded ? '780px' : '740px',
                borderRadius: '20px',
                overflow: 'hidden',
                border: '1px solid #E2E8F0',
                boxShadow: 'var(--shadow-md)',
                marginBottom: isMapExpanded ? '28px' : '0',
              }}
            >
              <InteractiveMap
                facilities={displayedFacilities}
                selectedFacility={selectedFacility}
                onSelectFacility={onSelectFacility}
                onOpenSlotSelector={onOpenSlotSelector}
                isExpanded={isMapExpanded}
                onToggleExpand={() => setIsMapExpanded((prev) => !prev)}
                userLocation={userLocation}
                onLocateMe={onLocateMe}
                isLocating={isLocating}
                theme={theme}
              />
            </div>
          )}

          {/* Cards Grid */}
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: isMapExpanded
                ? 'repeat(auto-fit, minmax(320px, 1fr))'
                : viewMode === 'split'
                ? '1fr'
                : 'repeat(auto-fit, minmax(340px, 1fr))',
              gap: '20px',
              maxHeight: isMapExpanded || viewMode === 'grid' ? 'none' : '740px',
              overflowY: isMapExpanded || viewMode === 'grid' ? 'visible' : 'auto',
              paddingRight: isMapExpanded || viewMode === 'grid' ? '0' : '6px',
            }}
          >
            {displayedFacilities.map((fac) => (
              <FacilityCard
                key={fac.id}
                facility={fac}
                allFacilities={facilities}
                isSelected={selectedFacility?.id === fac.id}
                isFavorite={favoriteIds.includes(fac.id)}
                showingAlternatives={showingAlternativesForId === fac.id}
                userLocation={userLocation}
                onSelect={onSelectFacility}
                onToggleFavorite={toggleFavorite}
                onToggleAlternatives={(facId) =>
                  setShowingAlternativesForId((prev) => (prev === facId ? null : facId))
                }
                onOpenDetails={onOpenDetails}
                onOpenSlotSelector={onOpenSlotSelector}
              />
            ))}
          </div>
        </div>
      )}

      <style>{`
        @media (max-width: 960px) {
          .discovery-split-container {
            grid-template-columns: 1fr !important;
          }
          .discovery-split-container > div:first-child {
            position: relative !important;
            top: 0 !important;
            height: 540px !important;
            margin-bottom: 20px;
          }
        }
      `}</style>
    </section>
  );
};
