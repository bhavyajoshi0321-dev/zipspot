import React from 'react';
import { ArrowRight, ShieldCheck, Sparkles } from 'lucide-react';

interface FooterProps {
  onFindParkingClick: () => void;
}

export const Footer: React.FC<FooterProps> = ({ onFindParkingClick }) => {
  return (
    <footer style={{ background: '#030712', color: '#FFFFFF', paddingTop: '60px', borderTop: '1px solid rgba(255, 255, 255, 0.08)' }}>
      {/* Top Pre-Footer Call to Action Banner */}
      <div style={{ maxWidth: '1280px', margin: '0 auto', padding: '0 24px 60px 24px' }}>
        <div
          style={{
            background: 'linear-gradient(135deg, #0B132B 0%, #064E3B 100%)',
            borderRadius: '24px',
            padding: '40px 36px',
            border: '1px solid rgba(16, 185, 129, 0.3)',
            display: 'flex',
            flexWrap: 'wrap',
            justifyContent: 'space-between',
            alignItems: 'center',
            gap: '24px',
            boxShadow: '0 20px 40px rgba(0, 0, 0, 0.4)',
          }}
        >
          <div>
            <span className="badge badge-emerald" style={{ background: 'rgba(16, 185, 129, 0.25)', color: '#34D399', border: 'none', marginBottom: '10px' }}>
              <Sparkles size={12} /> ZERO SURCHARGES
            </span>
            <h3 style={{ fontSize: 'clamp(1.5rem, 3vw, 2.2rem)', color: '#FFFFFF', margin: '8px 0', fontWeight: 800 }}>
              Never circle for parking again.
            </h3>
            <p style={{ color: '#CBD5E1', margin: 0, fontSize: '1rem', maxWidth: '520px' }}>
              Experience the future of seamless urban mobility with guaranteed bay reservations and contactless entry.
            </p>
          </div>

          <button
            onClick={onFindParkingClick}
            className="glow-btn"
            style={{
              padding: '14px 30px',
              fontSize: '1rem',
            }}
          >
            <span>Explore Live Spots</span>
            <ArrowRight size={18} />
          </button>
        </div>
      </div>

      {/* Main Footer Links */}
      <div
        style={{
          maxWidth: '1280px',
          margin: '0 auto',
          padding: '0 24px 40px 24px',
          borderBottom: '1px solid rgba(255, 255, 255, 0.1)',
        }}
      >
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))',
            gap: '36px',
          }}
        >
          {/* Brand Col */}
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '12px' }}>
              <div
                style={{
                  width: 32,
                  height: 32,
                  borderRadius: '10px',
                  background: '#10B981',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontWeight: 900,
                  color: '#0A192F',
                }}
              >
                Z
              </div>
              <span style={{ fontSize: '1.3rem', fontWeight: 800, color: '#FFFFFF' }}>
                Zip<span style={{ color: '#10B981' }}>Spot</span>
              </span>
            </div>
            <p style={{ color: '#94A3B8', fontSize: '0.85rem', lineHeight: 1.6, marginBottom: '16px' }}>
              Find your spot. Get moving. Smart parking reservation and automated barrier management across Gujarat cities.
            </p>
            <div
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '8px',
                padding: '6px 12px',
                borderRadius: '16px',
                background: 'rgba(16, 185, 129, 0.1)',
                border: '1px solid rgba(16, 185, 129, 0.25)',
                fontSize: '0.75rem',
                color: '#34D399',
              }}
            >
              <span style={{ width: 6, height: 6, borderRadius: '50%', background: '#34D399' }} />
              <span>All 12 Gujarat Mobility Hubs Operational</span>
            </div>
          </div>

          {/* Quick Links */}
          <div>
            <h4 style={{ fontSize: '0.95rem', color: '#FFFFFF', marginBottom: '16px', fontWeight: 700 }}>
              Discover
            </h4>
            <ul style={{ listStyle: 'none', padding: 0, margin: 0, display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.85rem', color: '#94A3B8' }}>
              <li><a href="#discovery" style={{ transition: 'color 0.2s' }}>Sarveshwar Chowk, Rajkot</a></li>
              <li><a href="#discovery" style={{ transition: 'color 0.2s' }}>C.G. Road Multi-Level, Ahmedabad</a></li>
              <li><a href="#discovery" style={{ transition: 'color 0.2s' }}>Ghod Dod Road Hub, Surat</a></li>
              <li><a href="#discovery" style={{ transition: 'color 0.2s' }}>Sayaji Baug &amp; Infocity Hubs</a></li>
            </ul>
          </div>

          {/* Technology & Safety */}
          <div>
            <h4 style={{ fontSize: '0.95rem', color: '#FFFFFF', marginBottom: '16px', fontWeight: 700 }}>
              Architecture
            </h4>
            <ul style={{ listStyle: 'none', padding: 0, margin: 0, display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.85rem', color: '#94A3B8' }}>
              <li><span style={{ color: '#94A3B8' }}>ALPR Plate Recognition</span></li>
              <li><span style={{ color: '#94A3B8' }}>Top-Down Architectural Grid</span></li>
              <li><span style={{ color: '#94A3B8' }}>Offline Vector QR Passes</span></li>
              <li><span style={{ color: '#94A3B8' }}>Collision Conflict Prevention</span></li>
            </ul>
          </div>

          {/* Standards */}
          <div>
            <h4 style={{ fontSize: '0.95rem', color: '#FFFFFF', marginBottom: '16px', fontWeight: 700 }}>
              Assurance
            </h4>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.85rem', color: '#94A3B8' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <ShieldCheck size={16} color="#10B981" />
                <span>Zero Prepayment Risk</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <ShieldCheck size={16} color="#10B981" />
                <span>24/7 Monitored Facilities</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <ShieldCheck size={16} color="#10B981" />
                <span>15-Minute Grace Window</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Sub-footer copyright */}
      <div
        style={{
          maxWidth: '1280px',
          margin: '0 auto',
          padding: '24px',
          display: 'flex',
          flexWrap: 'wrap',
          justifyContent: 'space-between',
          alignItems: 'center',
          gap: '12px',
          fontSize: '0.8rem',
          color: '#64748B',
        }}
      >
        <div>
          © 2026 ZipSpot. Smart Parking Reservation System. Developed for TECHNOPLANET 2026 Code2Web.
        </div>
        <div style={{ display: 'flex', gap: '16px' }}>
          <span>Demo Environment (No Real Payment Charged)</span>
          <span>•</span>
          <span>WCAG 2.1 AA Compliant</span>
        </div>
      </div>
    </footer>
  );
};
