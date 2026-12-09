import React, { useEffect, useRef, useState } from 'react';
import L from 'leaflet';
import type { ParkingFacility } from '../types';
import { calculateHaversineDistanceKm, getDirectionsUrl, formatDistance } from '../utils/geolocation';
import { 
  Compass, 
  Zap, 
  CheckCircle2, 
  Maximize2, 
  Minimize2, 
  X, 
  Navigation, 
  ExternalLink,
  Loader2
} from 'lucide-react';

interface InteractiveMapProps {
  facilities: ParkingFacility[];
  selectedFacility: ParkingFacility | null;
  onSelectFacility: (facility: ParkingFacility) => void;
  onOpenSlotSelector: (facility: ParkingFacility) => void;
  isExpanded?: boolean;
  onToggleExpand?: () => void;
  userLocation?: [number, number] | null;
  onLocateMe?: () => void;
  isLocating?: boolean;
  theme?: 'light' | 'dark';
}

export const InteractiveMap: React.FC<InteractiveMapProps> = ({
  facilities,
  selectedFacility,
  onSelectFacility,
  onOpenSlotSelector,
  isExpanded,
  onToggleExpand,
  userLocation,
  onLocateMe,
  isLocating = false,
  theme = 'light',
}) => {
  const mapContainerRef = useRef<HTMLDivElement>(null);
  const mapInstanceRef = useRef<L.Map | null>(null);
  const tileLayerRef = useRef<L.TileLayer | null>(null);
  const markersRef = useRef<{ [key: string]: L.Marker }>({});
  const userMarkerRef = useRef<L.Marker | null>(null);
  const prevFacilitiesKeyRef = useRef<string>('');
  const prevZoomSelectedIdRef = useRef<string | null>(null);
  const [tileStatus, setTileStatus] = useState<'loading' | 'ready' | 'fallback'>('loading');
  const [showOverlayCard, setShowOverlayCard] = useState(true);
  const [prevSelectedId, setPrevSelectedId] = useState<string | null>(selectedFacility?.id ?? null);
  const userLocationRef = useRef<[number, number] | null | undefined>(userLocation);

  useEffect(() => {
    userLocationRef.current = userLocation;
  }, [userLocation]);

  // Only show selected facility in map overlay if it exists in the current filtered facilities
  const visibleSelectedFacility =
    selectedFacility && facilities.some((f) => f.id === selectedFacility.id)
      ? selectedFacility
      : null;

  // Re-open card if user selects a different facility (render-time state sync)
  const currentSelectedId = visibleSelectedFacility?.id ?? null;
  if (currentSelectedId !== prevSelectedId) {
    setPrevSelectedId(currentSelectedId);
    if (selectedFacility) {
      setShowOverlayCard(true);
    }
  }

  // Initialize Map Once
  useEffect(() => {
    if (!mapContainerRef.current) return;

    if (!mapInstanceRef.current) {
      // Default centered on Rajkot, Gujarat (22.3039° N, 70.8022° E)
      const gujaratCenter: [number, number] = [22.3039, 70.8022];
      const map = L.map(mapContainerRef.current, {
        center: gujaratCenter,
        zoom: 13,
        zoomControl: false,
      });

      // Add zoom control at top-right (below top toolbar, clear of bottom overlay card)
      L.control.zoom({ position: 'topright' }).addTo(map);

      // Primary: Official OpenStreetMap tile layer with attribution
      const osmTileLayer = L.tileLayer(
        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        {
          attribution:
            '&copy; <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener noreferrer">OpenStreetMap</a> contributors',
          maxZoom: 19,
          errorTileUrl:
            'https://cartodb-basemaps-a.global.ssl.fastly.net/rastertiles/voyager/{z}/{x}/{y}.png',
        }
      );

      osmTileLayer.on('load', () => setTileStatus('ready'));
      osmTileLayer.on('tileerror', () => setTileStatus('fallback'));

      osmTileLayer.addTo(map);
      tileLayerRef.current = osmTileLayer;
      mapInstanceRef.current = map;
    }

    const map = mapInstanceRef.current;
    if (map) {
      setTimeout(() => map.invalidateSize(), 50);
    }

    // Set up ResizeObserver to ensure tiles render seamlessly when layout toggles
    const resizeObserver = new ResizeObserver(() => {
      if (mapInstanceRef.current) {
        mapInstanceRef.current.invalidateSize();
      }
    });
    if (mapContainerRef.current) {
      resizeObserver.observe(mapContainerRef.current);
    }

    return () => {
      resizeObserver.disconnect();
    };
  }, []);

  // Switch tile layer cleanly between Light (OSM) and Night-Drive (Carto Dark)
  useEffect(() => {
    const map = mapInstanceRef.current;
    if (!map || !tileLayerRef.current) return;
    const url =
      theme === 'dark'
        ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    tileLayerRef.current.setUrl(url);
  }, [theme]);

  // Update Facility Markers
  useEffect(() => {
    const map = mapInstanceRef.current;
    if (!map) return;

    // Remove old facility markers
    Object.values(markersRef.current).forEach((marker) => marker.remove());
    markersRef.current = {};

    // Add markers for all facilities
    facilities.forEach((fac) => {
      const isSelected = visibleSelectedFacility?.id === fac.id;
      const isLowSpots = fac.availableSlots < 20;

      const markerHtml = `
        <div class="marker-pin ${isSelected ? 'active' : ''}" style="
          background: ${isSelected ? '#059669' : '#0F172A'};
          border-color: ${isSelected ? '#a3e635' : isLowSpots ? '#F59E0B' : '#10B981'};
          cursor: pointer;
        ">
          <span style="display:inline-block; width:8px; height:8px; border-radius:50%; background:${isLowSpots ? '#F59E0B' : '#10B981'};"></span>
          <span>₹${fac.hourlyRate.toFixed(0)}/hr</span>
        </div>
      `;

      const icon = L.divIcon({
        className: 'custom-map-marker',
        html: markerHtml,
        iconSize: [88, 34],
        iconAnchor: [44, 17],
      });

      const marker = L.marker(fac.coordinates, { icon }).addTo(map);

      // Informative popup with directions link
      const directionsLink = getDirectionsUrl(fac.coordinates[0], fac.coordinates[1], fac.name);
      const popupContent = `
        <div style="font-family: var(--font-sans); padding: 4px; min-width: 220px;">
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
            <span style="font-size:11px; font-weight:700; color:#059669; text-transform:uppercase;">${fac.city} • ${fac.verificationStatus === 'verified_municipal' ? 'RMC / Municipal' : 'Verified'}</span>
            <span style="font-size:12px; font-weight:800; color:#0F172A;">₹${fac.hourlyRate}/hr</span>
          </div>
          <strong style="font-size:13px; color:#0A192F; display:block; margin-bottom:4px; line-height:1.2;">${fac.name}</strong>
          <p style="font-size:11px; color:#64748B; margin:0 0 6px 0;">${fac.address}</p>
          <div style="display:flex; justify-content:space-between; align-items:center; font-size:11px; color:#059669; font-weight:700; border-top:1px solid #E2E8F0; padding-top:6px; margin-top:4px;">
            <span>● ${fac.availableSlots} Bays Available</span>
            <a href="${directionsLink}" target="_blank" rel="noopener noreferrer" style="color:#2563EB; font-weight:700; text-decoration:none; font-size:11px;">Directions ↗</a>
          </div>
        </div>
      `;

      marker.bindPopup(popupContent, { offset: [0, -10] });

      marker.on('click', () => {
        onSelectFacility(fac);
      });

      markersRef.current[fac.id] = marker;
    });

    // Frame map cleanly: re-fit bounds when filtered facility list changes, or fly to newly selected marker
    const facilitiesKey = facilities.map((f) => f.id).join(',');
    const listChanged = facilitiesKey !== prevFacilitiesKeyRef.current;

    if (listChanged) {
      prevFacilitiesKeyRef.current = facilitiesKey;
      prevZoomSelectedIdRef.current = visibleSelectedFacility?.id ?? null;
      if (facilities.length > 0 && !userLocationRef.current) {
        const bounds = L.latLngBounds(facilities.map((f) => f.coordinates));
        map.fitBounds(bounds, {
          paddingTopLeft: [24, 72],
          paddingBottomRight: [24, 130],
          maxZoom: 14,
        });
      }
    } else if (visibleSelectedFacility && visibleSelectedFacility.id !== prevZoomSelectedIdRef.current) {
      prevZoomSelectedIdRef.current = visibleSelectedFacility.id;
      map.flyTo(visibleSelectedFacility.coordinates, 15, {
        duration: 0.9,
      });
      const selectedMarker = markersRef.current[visibleSelectedFacility.id];
      if (selectedMarker) {
        selectedMarker.openPopup();
      }
    }
  }, [facilities, visibleSelectedFacility, onSelectFacility]);

  // Update User Geolocation Marker
  useEffect(() => {
    const map = mapInstanceRef.current;
    if (!map) return;

    if (userMarkerRef.current) {
      userMarkerRef.current.remove();
      userMarkerRef.current = null;
    }

    if (userLocation) {
      const userHtml = `
        <div style="position:relative; width:20px; height:20px;">
          <div class="user-pulse-outer"></div>
          <div class="user-pulse-inner"></div>
        </div>
      `;

      const userIcon = L.divIcon({
        className: 'user-location-marker',
        html: userHtml,
        iconSize: [20, 20],
        iconAnchor: [10, 10],
      });

      const uMarker = L.marker(userLocation, {
        icon: userIcon,
        zIndexOffset: 1500,
      }).addTo(map);

      uMarker.bindPopup(`
        <div style="font-family: var(--font-sans); padding: 4px; text-align:center;">
          <strong style="color:#2563EB; font-size:12px; display:block; margin-bottom:2px;">📍 Your Live Location</strong>
          <span style="font-size:11px; color:#64748B;">GPS Connected</span>
        </div>
      `);

      userMarkerRef.current = uMarker;

      // Pan to user location when newly obtained
      map.flyTo(userLocation, 14, { duration: 1.2 });
    }
  }, [userLocation]);

  const handleRecenter = () => {
    if (mapInstanceRef.current && facilities.length > 0) {
      const bounds = L.latLngBounds(facilities.map((f) => f.coordinates));
      if (userLocation) {
        bounds.extend(userLocation);
      }
      mapInstanceRef.current.fitBounds(bounds, {
        paddingTopLeft: [24, 72],
        paddingBottomRight: [24, 130],
        maxZoom: 14,
      });
    }
  };

  // Distance from user to selected facility
  const straightLineDistanceToSelected = visibleSelectedFacility && userLocation
    ? calculateHaversineDistanceKm(
        userLocation[0],
        userLocation[1],
        visibleSelectedFacility.coordinates[0],
        visibleSelectedFacility.coordinates[1]
      )
    : null;

  return (
    <div style={{ position: 'relative', width: '100%', height: '100%', minHeight: '440px' }}>
      <div
        ref={mapContainerRef}
        style={{
          width: '100%',
          height: '100%',
          minHeight: '440px',
          borderRadius: '16px',
          overflow: 'hidden',
          boxShadow: '0 4px 20px rgba(15, 23, 42, 0.08)',
          border: '1px solid #E2E8F0',
        }}
      />

      {/* Floating Map Controls Bar */}
      <div
        style={{
          position: 'absolute',
          top: '14px',
          left: '14px',
          right: '14px',
          zIndex: 400,
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          gap: '8px',
          pointerEvents: 'none',
        }}
      >
        <div style={{ display: 'flex', gap: '8px', alignItems: 'center', flexWrap: 'wrap', pointerEvents: 'auto' }}>
          {/* Near Me GPS Button */}
          {onLocateMe && (
            <button
              onClick={onLocateMe}
              disabled={isLocating}
              className={`btn-secondary map-control-pill ${userLocation ? 'is-active' : ''}`}
              style={{
                padding: '7px 12px',
                fontSize: '0.8rem',
                boxShadow: '0 4px 10px rgba(0,0,0,0.1)',
                background: userLocation ? '#EFF6FF' : '#ffffff',
                borderColor: userLocation ? '#BFDBFE' : '#E2E8F0',
                borderRadius: '10px',
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                fontWeight: 700,
                color: userLocation ? '#1D4ED8' : '#0F172A',
              }}
              title="Locate my position in Gujarat using browser GPS"
            >
              {isLocating ? (
                <Loader2 size={15} className="animate-spin" color="#2563EB" />
              ) : (
                <Navigation size={15} color={userLocation ? '#2563EB' : '#059669'} />
              )}
              <span>{isLocating ? 'Locating...' : userLocation ? 'GPS Active' : 'Near Me (GPS)'}</span>
            </button>
          )}

          <button
            onClick={handleRecenter}
            className="btn-secondary map-control-pill"
            style={{
              padding: '7px 12px',
              fontSize: '0.8rem',
              boxShadow: '0 4px 10px rgba(0,0,0,0.1)',
              background: '#ffffff',
              borderRadius: '10px',
            }}
            title="Fit Gujarat facilities on map"
          >
            <Compass size={15} color="#059669" />
            <span>Fit Grid ({facilities.length})</span>
          </button>

          <div
            className="map-control-pill"
            style={{
              background: 'rgba(255, 255, 255, 0.95)',
              backdropFilter: 'blur(8px)',
              padding: '6px 12px',
              borderRadius: '10px',
              fontSize: '0.78rem',
              fontWeight: 600,
              color: '#0F172A',
              border: '1px solid #E2E8F0',
              boxShadow: '0 4px 10px rgba(0,0,0,0.08)',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
            }}
          >
            <span style={{ width: 8, height: 8, borderRadius: '50%', background: tileStatus === 'ready' ? '#10B981' : tileStatus === 'loading' ? '#F59E0B' : '#3B82F6' }} />
            <span>Gujarat • {tileStatus === 'ready' ? 'OSM Live' : tileStatus === 'loading' ? 'Loading Tiles...' : 'CartoDB Backup'}</span>
          </div>
        </div>

        {onToggleExpand && (
          <button
            onClick={onToggleExpand}
            className="btn-secondary map-control-pill"
            style={{
              padding: '7px 12px',
              fontSize: '0.8rem',
              boxShadow: '0 4px 10px rgba(0,0,0,0.1)',
              background: '#ffffff',
              borderRadius: '10px',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              pointerEvents: 'auto',
              fontWeight: 700,
            }}
            title={isExpanded ? 'Restore split view' : 'Maximize map to full width'}
          >
            {isExpanded ? <Minimize2 size={15} color="#0F172A" /> : <Maximize2 size={15} color="#059669" />}
            <span>{isExpanded ? 'Split View' : 'Maximize Map'}</span>
          </button>
        )}
      </div>

      {/* Selected Facility Sleek Dismissible Overlay Card */}
      {visibleSelectedFacility && showOverlayCard && (
        <div
          className="map-overlay-card"
          style={{
            position: 'absolute',
            bottom: '28px',
            left: '14px',
            right: '14px',
            maxWidth: '580px',
            margin: '0 auto',
            zIndex: 400,
            background: 'rgba(255, 255, 255, 0.98)',
            backdropFilter: 'blur(12px)',
            borderRadius: '16px',
            padding: '12px 16px',
            boxShadow: '0 12px 30px rgba(15, 23, 42, 0.16)',
            border: '1.5px solid #10B981',
            display: 'flex',
            flexWrap: 'wrap',
            justifyContent: 'space-between',
            alignItems: 'center',
            gap: '10px',
          }}
        >
          <div style={{ flex: '1 1 220px', minWidth: 0 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '6px', marginBottom: '3px' }}>
              <span className="badge badge-emerald" style={{ padding: '2px 7px', fontSize: '0.72rem' }}>
                <CheckCircle2 size={11} /> {visibleSelectedFacility.city}
              </span>
              <span style={{ fontSize: '0.75rem', color: '#64748B', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                {visibleSelectedFacility.area} • {visibleSelectedFacility.verificationStatus === 'verified_municipal' ? 'RMC Municipal' : 'Verified Commercial'}
              </span>
            </div>
            <h4 style={{ fontSize: '0.96rem', color: '#0A192F', margin: '2px 0', fontWeight: 800, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
              {visibleSelectedFacility.name}
            </h4>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '0.82rem', marginTop: '4px' }}>
              <span style={{ color: '#059669', fontWeight: 700 }}>
                ● {visibleSelectedFacility.availableSlots} bays open
              </span>
              <span style={{ color: '#0F172A', fontWeight: 700 }}>
                ₹{visibleSelectedFacility.hourlyRate.toFixed(0)}/hr
              </span>
              {straightLineDistanceToSelected !== null && (
                <span style={{ color: '#2563EB', fontWeight: 600, fontSize: '0.78rem' }}>
                  ⚡ {formatDistance(straightLineDistanceToSelected)} (straight-line)
                </span>
              )}
            </div>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {/* Direct navigation link */}
            <a
              href={getDirectionsUrl(visibleSelectedFacility.coordinates[0], visibleSelectedFacility.coordinates[1], visibleSelectedFacility.name)}
              target="_blank"
              rel="noopener noreferrer"
              className="btn-secondary"
              style={{
                padding: '7px 12px',
                fontSize: '0.8rem',
                borderRadius: '8px',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px',
                textDecoration: 'none',
              }}
              title="Open directions in Google Maps"
            >
              <ExternalLink size={13} color="#2563EB" />
              <span>Directions</span>
            </a>

            <button
              onClick={() => onOpenSlotSelector(visibleSelectedFacility)}
              className="btn-primary"
              style={{ padding: '7px 14px', fontSize: '0.85rem' }}
            >
              <Zap size={14} />
              <span>Select Bay</span>
            </button>

            <button
              onClick={() => setShowOverlayCard(false)}
              title="Dismiss map card"
              style={{
                background: '#F1F5F9',
                border: 'none',
                borderRadius: '8px',
                width: 30,
                height: 30,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                cursor: 'pointer',
                color: '#64748B',
              }}
            >
              <X size={15} />
            </button>
          </div>
        </div>
      )}
    </div>
  );
};
