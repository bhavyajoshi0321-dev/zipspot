import React from 'react';
import type { ParkingFacility } from '../types';
import { ImageWithFallback } from './ImageWithFallback';
import { getDirectionsUrl } from '../utils/geolocation';
import { 
  X, 
  MapPin, 
  Star, 
  ShieldCheck, 
  ArrowRight, 
  Check,
  Zap,
  ExternalLink
} from 'lucide-react';

interface FacilityDetailModalProps {
  facility: ParkingFacility;
  onClose: () => void;
  onOpenSlotSelector: (facility: ParkingFacility) => void;
}

export const FacilityDetailModal: React.FC<FacilityDetailModalProps> = ({
  facility,
  onClose,
  onOpenSlotSelector,
}) => {
  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div
        className="modal-content"
        onClick={(e) => e.stopPropagation()}
        style={{
          background: '#ffffff',
          borderRadius: '24px',
          width: '100%',
          maxWidth: '680px',
          maxHeight: '90vh',
          overflowY: 'auto',
          boxShadow: '0 25px 50px -12px rgba(15, 23, 42, 0.25)',
          border: '1px solid #E2E8F0',
        }}
      >
        {/* Cover Photo with Badges */}
        <div style={{ position: 'relative', height: '220px', width: '100%', overflow: 'hidden' }}>
          <ImageWithFallback
            src={facility.imageUrl}
            fallbackSrc={facility.fallbackImageUrl}
            alt={facility.name}
            aspectRatio="16/7"
            style={{ width: '100%', height: '100%' }}
          />
          <div
            style={{
              position: 'absolute',
              inset: 0,
              background: 'linear-gradient(to top, rgba(15, 23, 42, 0.85) 0%, rgba(15, 23, 42, 0.1) 60%)',
            }}
          />

          {/* Close button */}
          <button
            onClick={onClose}
            style={{
              position: 'absolute',
              top: '16px',
              right: '16px',
              width: 36,
              height: 36,
              borderRadius: '50%',
              background: 'rgba(255, 255, 255, 0.9)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: '#0F172A',
            }}
          >
            <X size={18} />
          </button>

          {/* Top Floating Badge */}
          <div style={{ position: 'absolute', top: '16px', left: '16px', display: 'flex', gap: '8px' }}>
            <span className="badge badge-emerald" style={{ background: '#059669', color: '#FFFFFF', border: 'none' }}>
              ● {facility.availableSlots} Live Spots Open
            </span>
            <span className="badge badge-slate" style={{ background: 'rgba(15, 23, 42, 0.75)', color: '#FFFFFF', border: 'none' }}>
              {facility.distanceKm} km from you
            </span>
          </div>

          {/* Bottom Title on Image */}
          <div style={{ position: 'absolute', bottom: '16px', left: '20px', right: '20px', color: '#FFFFFF' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '4px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '4px', color: '#FBBF24', fontSize: '0.85rem', fontWeight: 700 }}>
                <Star size={16} fill="#FBBF24" />
                <span>{facility.rating}</span>
              </div>
              <span style={{ fontSize: '0.8rem', color: '#E2E8F0' }}>({facility.reviewCount} verified drivers)</span>
            </div>
            <h2 style={{ fontSize: '1.4rem', color: '#FFFFFF', margin: 0 }}>
              {facility.name}
            </h2>
          </div>
        </div>

        {/* Content Body */}
        <div style={{ padding: '24px' }}>
          {/* City & Verification Header */}
          <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '8px', marginBottom: '12px' }}>
            <span
              style={{
                background: '#F1F5F9',
                color: '#334155',
                padding: '3px 10px',
                borderRadius: '6px',
                fontSize: '0.75rem',
                fontWeight: 700,
                textTransform: 'uppercase',
              }}
            >
              📍 {facility.city}, Gujarat
            </span>
            <span
              style={{
                background: facility.verificationStatus === 'verified_municipal' ? '#ECFDF5' : '#EFF6FF',
                color: facility.verificationStatus === 'verified_municipal' ? '#065F46' : '#1E40AF',
                border: `1px solid ${facility.verificationStatus === 'verified_municipal' ? '#A7F3D0' : '#BFDBFE'}`,
                padding: '3px 10px',
                borderRadius: '6px',
                fontSize: '0.75rem',
                fontWeight: 700,
              }}
            >
              {facility.verificationStatus === 'verified_municipal'
                ? '🏛️ Verified Municipal Facility'
                : '🏢 Verified Commercial Facility'}
            </span>
          </div>

          {/* Address & Tagline */}
          <div style={{ display: 'flex', alignItems: 'flex-start', gap: '8px', color: '#475569', fontSize: '0.9rem', marginBottom: '14px' }}>
            <MapPin size={18} color="#059669" style={{ flexShrink: 0, marginTop: '2px' }} />
            <span>{facility.address}</span>
          </div>

          {facility.source && (
            <div style={{ fontSize: '0.75rem', color: '#64748B', background: '#F8FAFC', padding: '6px 12px', borderRadius: '8px', marginBottom: '14px', border: '1px solid #E2E8F0' }}>
              <strong>Public Source:</strong> {facility.source}
            </div>
          )}

          <p style={{ fontSize: '0.95rem', color: '#334155', lineHeight: 1.6, marginBottom: '20px' }}>
            {facility.tagline}
          </p>

          {/* Simulated Demo Notice */}
          <div style={{ background: '#FFFBEB', border: '1px solid #FDE68A', padding: '10px 14px', borderRadius: '10px', fontSize: '0.8rem', color: '#92400E', marginBottom: '20px' }}>
            <strong>Transparency Notice:</strong> Facility name, civic address, and GPS coordinates are verified real-world records. Real-time slot availability counts are simulated for prototype demonstration.
          </div>

          {/* Facility Specifications Grid */}
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(auto-fit, minmax(130px, 1fr))',
              gap: '12px',
              background: '#F8FAFC',
              padding: '16px',
              borderRadius: '16px',
              border: '1px solid #E2E8F0',
              marginBottom: '24px',
            }}
          >
            <div>
              <span style={{ fontSize: '0.75rem', color: '#64748B', display: 'block' }}>HOURLY RATE</span>
              <strong style={{ fontSize: '1.2rem', color: '#0A192F' }}>₹{facility.hourlyRate.toFixed(0)}</strong>
              <span style={{ fontSize: '0.75rem', color: '#64748B' }}> / hr</span>
            </div>
            <div>
              <span style={{ fontSize: '0.75rem', color: '#64748B', display: 'block' }}>MAX CLEARANCE</span>
              <strong style={{ fontSize: '1.1rem', color: '#0A192F' }}>{facility.heightLimitMeters}m</strong>
              <span style={{ fontSize: '0.75rem', color: facility.heightLimitMeters >= 2.2 ? '#059669' : '#D97706', fontWeight: 600 }}>
                {facility.heightLimitMeters >= 2.2 ? ' (SUV Safe)' : ' (Sedan / Hatch)'}
              </span>
            </div>
            <div>
              <span style={{ fontSize: '0.75rem', color: '#64748B', display: 'block' }}>TOTAL CAPACITY</span>
              <strong style={{ fontSize: '1.1rem', color: '#0A192F' }}>{facility.totalSlots} Bays</strong>
              <span style={{ fontSize: '0.75rem', color: '#64748B' }}> ({facility.floors.length} {facility.floors.length === 1 ? 'Floor' : 'Floors'})</span>
            </div>
            <div>
              <span style={{ fontSize: '0.75rem', color: '#64748B', display: 'block' }}>ENTRY TECH</span>
              <strong style={{ fontSize: '1.1rem', color: '#059669' }}>FASTag / QR</strong>
              <span style={{ fontSize: '0.75rem', color: '#64748B' }}> Contactless</span>
            </div>
            {facility.vehicleTypes.includes('ev') && (
              <div>
                <span style={{ fontSize: '0.75rem', color: '#64748B', display: 'block' }}>EV CHARGING</span>
                <strong style={{ fontSize: '1.05rem', color: '#059669', display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
                  <Zap size={14} /> 22kW AC / CCS2
                </strong>
                <span style={{ fontSize: '0.75rem', color: '#64748B', display: 'block' }}>Dedicated EV Bays</span>
              </div>
            )}
          </div>

          {/* Pricing Rules & Policies */}
          <div style={{ marginBottom: '24px' }}>
            <h4 style={{ fontSize: '1rem', color: '#0A192F', marginBottom: '10px' }}>
              Pricing Rules & Guarantees
            </h4>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', fontSize: '0.85rem', color: '#475569' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Check size={16} color="#059669" />
                <span><strong>No Surge Pricing:</strong> Transparent flat rates locked upon reservation.</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Check size={16} color="#059669" />
                <span><strong>15-Minute Grace Period:</strong> Free cancellation up to 15 mins before arrival time.</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Check size={16} color="#059669" />
                <span><strong>Guaranteed Spot:</strong> Your bay is reserved physically with automated status locking.</span>
              </div>
            </div>
          </div>

          {/* Amenities Badges */}
          <div style={{ marginBottom: '28px' }}>
            <h4 style={{ fontSize: '1rem', color: '#0A192F', marginBottom: '10px' }}>
              Facility Amenities & Services
            </h4>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
              {facility.amenities.map((amenity) => (
                <span
                  key={amenity}
                  style={{
                    padding: '8px 14px',
                    borderRadius: '10px',
                    background: '#ECFDF5',
                    border: '1px solid #A7F3D0',
                    color: '#065F46',
                    fontSize: '0.85rem',
                    fontWeight: 600,
                    display: 'flex',
                    alignItems: 'center',
                    gap: '6px',
                  }}
                >
                  <ShieldCheck size={14} color="#059669" />
                  <span>{amenity}</span>
                </span>
              ))}
            </div>
          </div>

          {/* Footer CTA */}
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', borderTop: '1px solid #E2E8F0', paddingTop: '20px' }}>
            <a
              href={getDirectionsUrl(facility.coordinates[0], facility.coordinates[1], facility.name)}
              target="_blank"
              rel="noopener noreferrer"
              className="btn-secondary"
              style={{ padding: '10px 16px', fontSize: '0.88rem' }}
            >
              <ExternalLink size={16} />
              <span>Google Maps Directions</span>
            </a>

            <div style={{ display: 'flex', gap: '10px' }}>
              <button onClick={onClose} className="btn-secondary" style={{ padding: '10px 20px' }}>
                Close
              </button>
              <button
                onClick={() => {
                  onClose();
                  onOpenSlotSelector(facility);
                }}
                className="btn-primary"
                style={{ padding: '10px 24px' }}
              >
                <span>Choose Parking Slot</span>
                <ArrowRight size={18} />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
