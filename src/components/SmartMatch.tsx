import React, { useMemo } from 'react';
import type { ParkingFacility, VehicleType, SmartMatchResult } from '../types';
import { Sparkles, ArrowRight, CheckCircle2 } from 'lucide-react';

interface SmartMatchProps {
  facilities: ParkingFacility[];
  selectedVehicleType: VehicleType;
  selectedCity?: string;
  maxBudget?: number;
  onSelectFacility: (facility: ParkingFacility) => void;
}

export const SmartMatch: React.FC<SmartMatchProps> = ({
  facilities,
  selectedVehicleType,
  selectedCity,
  maxBudget = 50,
  onSelectFacility,
}) => {
  const topMatch = useMemo<SmartMatchResult | null>(() => {
    if (!facilities || facilities.length === 0) return null;

    let candidates = [...facilities];
    if (selectedCity && selectedCity !== 'All Cities') {
      const cityFiltered = candidates.filter(f => f.city.toLowerCase() === selectedCity.toLowerCase());
      if (cityFiltered.length > 0) candidates = cityFiltered;
    }

    const scored = candidates.map(facility => {
      let score = 70;
      const reasons: string[] = [];
      let badge: SmartMatchResult['badge'] = 'Best Value';

      // 1. Availability check
      if (facility.availableSlots > 30) {
        score += 12;
        reasons.push(`${facility.availableSlots} bays currently open for immediate entry`);
        badge = 'High Availability';
      } else if (facility.availableSlots > 10) {
        score += 6;
        reasons.push(`${facility.availableSlots} open bays`);
      }

      // 2. EV compatibility
      if (selectedVehicleType === 'ev') {
        const hasEv = facility.amenities.some(a => a.toLowerCase().includes('ev'));
        if (hasEv) {
          score += 20;
          reasons.push('Equipped with dedicated 22kW Type-2 AC EV fast charging bays');
          badge = 'EV High Speed';
        } else {
          score -= 15;
        }
      }

      // 3. Price scoring
      if (facility.hourlyRate <= 20) {
        score += 15;
        reasons.push(`Affordable ₹${facility.hourlyRate}/hr official municipal tier`);
        if (selectedVehicleType !== 'ev') badge = 'Best Value';
      } else if (facility.hourlyRate <= maxBudget) {
        score += 8;
        reasons.push(`Competitive rate ₹${facility.hourlyRate}/hr within budget`);
      }

      // 4. Proximity & Security
      if (facility.amenities.some(a => a.toLowerCase().includes('security') || a.toLowerCase().includes('cctv'))) {
        score += 5;
        reasons.push('Guarded with 24/7 on-site physical security & ALPR validation');
      }

      if (facility.verificationStatus === 'verified_municipal') {
        reasons.push('Verified Municipal Corporation civic infrastructure');
      }

      return {
        facility,
        matchScore: Math.min(99, Math.max(65, score)),
        reasons: reasons.slice(0, 3),
        badge
      };
    });

    scored.sort((a, b) => b.matchScore - a.matchScore);
    return scored[0] || null;
  }, [facilities, selectedVehicleType, selectedCity, maxBudget]);

  if (!topMatch) return null;

  const { facility, matchScore, reasons, badge } = topMatch;

  return (
    <div
      style={{
        background: 'linear-gradient(135deg, #121820 0%, #1A2430 100%)',
        borderRadius: '20px',
        padding: '24px 28px',
        color: '#FFFFFF',
        marginBottom: '28px',
        boxShadow: '0 20px 30px -10px rgba(18, 24, 32, 0.4)',
        border: '1px solid rgba(255, 255, 255, 0.1)',
        position: 'relative',
        overflow: 'hidden'
      }}
    >
      {/* Decorative emerald subtle glow */}
      <div 
        style={{
          position: 'absolute',
          top: -40,
          right: -40,
          width: 200,
          height: 200,
          borderRadius: '50%',
          background: 'radial-gradient(circle, rgba(5, 150, 105, 0.25) 0%, transparent 70%)',
          pointerEvents: 'none'
        }}
      />

      <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', justifyContent: 'space-between', gap: '20px' }}>
        <div style={{ flex: '1 1 500px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '8px' }}>
            <span
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
                padding: '4px 12px',
                borderRadius: '9999px',
                background: 'rgba(5, 150, 105, 0.2)',
                border: '1px solid rgba(16, 185, 129, 0.4)',
                color: '#34D399',
                fontSize: '0.8rem',
                fontWeight: 700,
                letterSpacing: '0.04em',
                textTransform: 'uppercase'
              }}
            >
              <Sparkles size={13} />
              ZipSpot Smart Match • {matchScore}% Fit
            </span>

            <span
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                padding: '4px 10px',
                borderRadius: '9999px',
                background: 'rgba(255, 255, 255, 0.1)',
                color: '#E2E8F0',
                fontSize: '0.75rem',
                fontWeight: 600
              }}
            >
              {badge}
            </span>
          </div>

          <h3
            style={{
              fontSize: '1.4rem',
              fontWeight: 800,
              color: '#FFFFFF',
              letterSpacing: '-0.02em',
              marginBottom: '4px'
            }}
          >
            {facility.name}
          </h3>

          <p style={{ color: '#94A3B8', fontSize: '0.9rem', marginBottom: '14px' }}>
            {facility.area}, {facility.city} • <span style={{ color: '#E2E8F0', fontWeight: 600 }}>₹{facility.hourlyRate}/hr</span> • {facility.availableSlots} bays available
          </p>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '6px' }}>
            {reasons.map((reason, idx) => (
              <div key={idx} style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '0.85rem', color: '#CBD5E1' }}>
                <CheckCircle2 size={15} color="#10B981" style={{ flexShrink: 0 }} />
                <span>{reason}</span>
              </div>
            ))}
          </div>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
          <button
            onClick={() => onSelectFacility(facility)}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '10px',
              padding: '12px 24px',
              borderRadius: '12px',
              background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
              color: '#FFFFFF',
              border: 'none',
              fontSize: '0.95rem',
              fontWeight: 700,
              cursor: 'pointer',
              boxShadow: '0 4px 14px rgba(16, 185, 129, 0.4)',
              transition: 'all 0.2s ease'
            }}
            onMouseOver={(e) => (e.currentTarget.style.transform = 'translateY(-2px)')}
            onMouseOut={(e) => (e.currentTarget.style.transform = 'translateY(0)')}
          >
            <span>View & Reserve Bay</span>
            <ArrowRight size={18} />
          </button>
        </div>
      </div>
    </div>
  );
};
