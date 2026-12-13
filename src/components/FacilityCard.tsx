import React from 'react';
import type { ParkingFacility } from '../types';
import { ImageWithFallback } from './ImageWithFallback';
import {
  calculateHaversineDistanceKm,
  formatDistance,
  getDirectionsUrl,
  findNearbyAlternatives,
} from '../utils/geolocation';
import {
  MapPin,
  Star,
  ArrowRight,
  ExternalLink,
  Layers,
  Heart,
} from 'lucide-react';

interface FacilityCardProps {
  facility: ParkingFacility;
  allFacilities: ParkingFacility[];
  isSelected: boolean;
  isFavorite: boolean;
  showingAlternatives: boolean;
  userLocation?: [number, number] | null;
  onSelect: (fac: ParkingFacility) => void;
  onToggleFavorite: (e: React.MouseEvent, facId: string) => void;
  onToggleAlternatives: (facId: string) => void;
  onOpenDetails: (fac: ParkingFacility) => void;
  onOpenSlotSelector: (fac: ParkingFacility) => void;
}

/**
 * Renders an individual Gujarat parking facility card with live availability badge,
 * favorite toggle, Haversine distance, amenities, nearby alternatives comparison,
 * and quick bay reservation trigger.
 */
export const FacilityCard: React.FC<FacilityCardProps> = ({
  facility: fac,
  allFacilities,
  isSelected,
  isFavorite,
  showingAlternatives,
  userLocation,
  onSelect,
  onToggleFavorite,
  onToggleAlternatives,
  onOpenDetails,
  onOpenSlotSelector,
}) => {
  const isLowSpots = fac.availableSlots < 10;

  // Calculate genuine distance if userLocation is available
  const dynamicDistKm = userLocation
    ? calculateHaversineDistanceKm(
        userLocation[0],
        userLocation[1],
        fac.coordinates[0],
        fac.coordinates[1]
      )
    : fac.distanceKm;

  const alternatives = showingAlternatives
    ? findNearbyAlternatives(allFacilities, fac.id, 2)
    : [];

  return (
    <div
      data-testid={`facility-card-${fac.id}`}
      onClick={() => onSelect(fac)}
      className="card-hover"
      style={{
        background: '#FFFFFF',
        borderRadius: '20px',
        overflow: 'hidden',
        border: isSelected ? '2px solid #059669' : '1px solid #E2E8F0',
        boxShadow: isSelected ? '0 12px 30px rgba(5, 150, 105, 0.15)' : 'var(--shadow-sm)',
        display: 'flex',
        flexDirection: 'column',
        cursor: 'pointer',
      }}
    >
      {/* Card Top Image & Badges */}
      <div style={{ position: 'relative', height: '170px', width: '100%' }}>
        <ImageWithFallback
          src={fac.imageUrl}
          fallbackSrc={fac.fallbackImageUrl}
          alt={fac.name}
          aspectRatio="16/9"
          style={{ width: '100%', height: '100%' }}
        />
        <div
          style={{
            position: 'absolute',
            inset: 0,
            background: 'linear-gradient(to top, rgba(15, 23, 42, 0.75) 0%, rgba(15, 23, 42, 0) 60%)',
          }}
        />

        {/* Top Floating Badges */}
        <div style={{ position: 'absolute', top: '12px', left: '12px', display: 'flex', gap: '6px', flexWrap: 'wrap' }}>
          <span className={`badge ${isLowSpots ? 'badge-amber' : 'badge-emerald'}`} style={{ color: '#FFFFFF', border: 'none' }}>
            ● {fac.availableSlots} Open (Demo)
          </span>
          <span className="badge badge-slate" style={{ background: 'rgba(15, 23, 42, 0.85)', color: '#FFFFFF', border: 'none' }}>
            {fac.city}
          </span>
        </div>

        {/* Save / Favorite Hub Button */}
        <button
          type="button"
          onClick={(e) => onToggleFavorite(e, fac.id)}
          aria-label={isFavorite ? `Remove ${fac.name} from saved hubs` : `Save ${fac.name} to favorites`}
          title={isFavorite ? 'Saved Hub' : 'Save Hub'}
          style={{
            position: 'absolute',
            top: '10px',
            right: '10px',
            width: 34,
            height: 34,
            borderRadius: '50%',
            background: 'rgba(15, 23, 42, 0.72)',
            backdropFilter: 'blur(6px)',
            border: '1px solid rgba(255, 255, 255, 0.2)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: 'pointer',
          }}
        >
          <Heart
            size={16}
            color={isFavorite ? '#FB7185' : '#FFFFFF'}
            fill={isFavorite ? '#FB7185' : 'none'}
          />
        </button>

        {/* Price Tag Badge */}
        <div
          style={{
            position: 'absolute',
            bottom: '12px',
            right: '12px',
            background: '#FFFFFF',
            borderRadius: '10px',
            padding: '4px 10px',
            boxShadow: '0 2px 8px rgba(0,0,0,0.2)',
            fontWeight: 800,
            fontSize: '0.95rem',
            color: '#0A192F',
          }}
        >
          ₹{fac.hourlyRate.toFixed(0)}<span style={{ fontSize: '0.75rem', fontWeight: 600, color: '#64748B' }}>/hr</span>
        </div>
      </div>

      {/* Card Body */}
      <div style={{ padding: '18px 20px', flexGrow: 1, display: 'flex', flexDirection: 'column' }}>
        {/* Rating, Verification & Area */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontSize: '0.8rem', fontWeight: 700, color: '#059669' }}>
              {fac.area}
            </span>
            <span
              style={{
                fontSize: '0.7rem',
                fontWeight: 700,
                padding: '2px 6px',
                borderRadius: '6px',
                background: fac.verificationStatus === 'verified_municipal' ? '#ECFDF5' : '#EFF6FF',
                color: fac.verificationStatus === 'verified_municipal' ? '#047857' : '#1D4ED8',
                border: '1px solid ' + (fac.verificationStatus === 'verified_municipal' ? '#A7F3D0' : '#BFDBFE'),
              }}
            >
              {fac.verificationStatus === 'verified_municipal' ? 'RMC/AMC Municipal' : 'Commercial'}
            </span>
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '4px', fontSize: '0.85rem', fontWeight: 700, color: '#0F172A' }}>
            <Star size={14} fill="#FBBF24" color="#FBBF24" />
            <span>{fac.rating}</span>
            <span style={{ fontSize: '0.75rem', color: '#64748B', fontWeight: 500 }}>({fac.reviewCount})</span>
          </div>
        </div>

        {/* Facility Name */}
        <h3 style={{ fontSize: '1.15rem', color: '#0A192F', margin: '0 0 6px 0', lineHeight: 1.25 }}>
          {fac.name}
        </h3>

        {/* Address & Straight-line Distance Disclosure */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '4px', color: '#64748B', fontSize: '0.8rem', marginBottom: '6px' }}>
          <MapPin size={13} color="#059669" style={{ flexShrink: 0 }} />
          <span style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
            {fac.address}
          </span>
        </div>

        {/* Clear straight-line distance disclosure */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', fontSize: '0.75rem', color: '#475569', marginBottom: '8px', background: '#F8FAFC', padding: '5px 8px', borderRadius: '6px' }}>
          <span>
            📍 <strong>{formatDistance(dynamicDistKm)}</strong> {userLocation ? '(straight-line from GPS)' : '(est. city radius)'}
          </span>
          <a
            href={getDirectionsUrl(fac.coordinates[0], fac.coordinates[1], fac.name)}
            target="_blank"
            rel="noopener noreferrer"
            onClick={(e) => e.stopPropagation()}
            style={{ color: '#2563EB', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: '3px' }}
          >
            Directions <ExternalLink size={11} />
          </a>
        </div>

        {/* Source citation */}
        <div style={{ fontSize: '0.72rem', color: '#94A3B8', marginBottom: '12px' }}>
          Source: {fac.source}
        </div>

        {/* Amenities Highlights (limit 3) */}
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px', marginBottom: '14px' }}>
          {fac.amenities.slice(0, 3).map((amenity) => (
            <span
              key={amenity}
              style={{
                fontSize: '0.75rem',
                padding: '3px 8px',
                borderRadius: '6px',
                background: '#F1F5F9',
                color: '#475569',
                fontWeight: 500,
              }}
            >
              {amenity}
            </span>
          ))}
          {fac.amenities.length > 3 && (
            <span style={{ fontSize: '0.75rem', color: '#94A3B8', padding: '3px 4px' }}>
              +{fac.amenities.length - 3} more
            </span>
          )}
        </div>

        {/* Nearby Alternatives Toggle (if low spots or user requested) */}
        <div style={{ marginBottom: '10px' }}>
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              onToggleAlternatives(fac.id);
            }}
            style={{
              border: 'none',
              background: 'none',
              color: '#059669',
              fontSize: '0.78rem',
              fontWeight: 700,
              cursor: 'pointer',
              padding: 0,
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
            }}
          >
            <Layers size={13} />
            <span>{showingAlternatives ? 'Hide Nearby Alternatives' : 'Compare Nearby Alternatives'}</span>
          </button>

          {showingAlternatives && alternatives.length > 0 && (
            <div
              style={{
                marginTop: '8px',
                background: '#F0FDF4',
                border: '1px solid #BBF7D0',
                borderRadius: '10px',
                padding: '10px',
                fontSize: '0.78rem',
              }}
            >
              <span style={{ fontWeight: 700, color: '#166534', display: 'block', marginBottom: '4px' }}>
                Nearby Gujarat Alternatives:
              </span>
              {alternatives.map((alt) => (
                <div
                  key={alt.id}
                  onClick={(e) => {
                    e.stopPropagation();
                    onSelect(alt);
                  }}
                  style={{
                    display: 'flex',
                    justifyContent: 'space-between',
                    alignItems: 'center',
                    padding: '4px 0',
                    borderBottom: '1px dashed #DCFCE7',
                    cursor: 'pointer',
                  }}
                >
                  <span style={{ color: '#0F172A', fontWeight: 600 }}>{alt.name}</span>
                  <span style={{ color: '#059669', fontWeight: 700 }}>
                    ₹{alt.hourlyRate}/hr • {alt.availableSlots} spots ({formatDistance(alt.alternativeDistanceKm)})
                  </span>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Card Actions Footer */}
        <div style={{ marginTop: 'auto', display: 'flex', gap: '8px', borderTop: '1px solid #F1F5F9', paddingTop: '14px' }}>
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              onOpenDetails(fac);
            }}
            className="btn-secondary"
            style={{ padding: '8px 14px', fontSize: '0.85rem', flexGrow: 1 }}
          >
            Facility Info
          </button>

          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              onOpenSlotSelector(fac);
            }}
            className="btn-primary"
            style={{ padding: '8px 16px', fontSize: '0.85rem', flexGrow: 1 }}
          >
            <span>Select Bay</span>
            <ArrowRight size={15} />
          </button>
        </div>
      </div>
    </div>
  );
};
