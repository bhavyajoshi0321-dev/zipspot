import React, { useState } from 'react';
import type { VehicleType, SearchParams, ParkingFacility } from '../types';
import { MOCK_FACILITIES } from '../data/mockData';
import { ImageWithFallback } from './ImageWithFallback';
import { getTranslations, type AppLanguage } from '../i18n/translations';
import { 
  Search, 
  MapPin, 
  Calendar, 
  Clock, 
  Car, 
  Zap, 
  ShieldCheck, 
  ArrowRight,
  TrendingUp,
  Radio,
  Navigation,
  Star,
  CheckCircle2
} from 'lucide-react';

interface HeroSectionProps {
  searchParams: SearchParams;
  onSearchParamsChange: (params: Partial<SearchParams>) => void;
  onExecuteSearch: () => void;
  onSelectFacility?: (fac: ParkingFacility) => void;
  onLocateMe?: () => void;
  isLocating?: boolean;
  language?: AppLanguage;
}

export const HeroSection: React.FC<HeroSectionProps> = ({
  searchParams,
  onSearchParamsChange,
  onExecuteSearch,
  onSelectFacility,
  onLocateMe,
  isLocating = false,
  language = 'en',
}) => {
  const [activePreviewIndex, setActivePreviewIndex] = useState(0);
  const t = getTranslations(language);

  const previewFacilities = [
    MOCK_FACILITIES[0], // Grand Bay Deck
    MOCK_FACILITIES[1], // Central Metro Hub
    MOCK_FACILITIES[2], // CyberPark Tech Hub
  ];

  const currentPreview = previewFacilities[activePreviewIndex] || MOCK_FACILITIES[0];

  const quickHotspots = [
    'Sarveshwar Chowk',
    'Trikon Baug',
    'Kalawad Road',
    '150ft Ring Road',
    'Kankaria Lake',
    'C.G. Road',
  ];

  // Calculate duration
  const getDurationString = () => {
    const [sH, sM] = searchParams.startTime.split(':').map(Number);
    const [eH, eM] = searchParams.endTime.split(':').map(Number);
    const diff = (eH * 60 + eM) - (sH * 60 + sM);
    if (diff <= 0) return 'Invalid time range';
    const hrs = Math.floor(diff / 60);
    const mins = diff % 60;
    return `${hrs}h ${mins > 0 ? mins + 'm' : ''}`;
  };

  const handleSelectHotspot = (spot: string) => {
    onSearchParamsChange({ location: spot });
  };

  const handlePreviewNodeClick = (index: number) => {
    setActivePreviewIndex(index);
    const fac = previewFacilities[index];
    if (fac && onSelectFacility) {
      onSelectFacility(fac);
    }
  };

  return (
    <section
      className="hero-grid-bg"
      style={{
        padding: '60px 24px 80px 24px',
        color: '#FFFFFF',
        position: 'relative',
        borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
      }}
    >
      {/* Ambient background glow orbs */}
      <div
        className="hero-orb-drift"
        style={{
          position: 'absolute',
          top: '-10%',
          left: '25%',
          width: '500px',
          height: '500px',
          background: 'radial-gradient(circle, rgba(16, 185, 129, 0.16) 0%, transparent 70%)',
          filter: 'blur(60px)',
          pointerEvents: 'none',
        }}
      />
      <div
        className="hero-orb-drift"
        style={{
          position: 'absolute',
          top: '30%',
          right: '5%',
          width: '450px',
          height: '450px',
          background: 'radial-gradient(circle, rgba(56, 189, 248, 0.13) 0%, transparent 70%)',
          filter: 'blur(70px)',
          pointerEvents: 'none',
          animationDelay: '-5s',
        }}
      />

      <div
        style={{
          maxWidth: '1280px',
          margin: '0 auto',
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))',
          gap: '48px',
          alignItems: 'center',
          position: 'relative',
          zIndex: 2,
        }}
      >
        {/* LEFT COLUMN: HEADLINE, COPY & INTEGRATED SEARCH PANEL */}
        <div>
          {/* Telemetry Status Pill */}
          <div
            className="hero-reveal-1"
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              padding: '6px 14px',
              borderRadius: '24px',
              background: 'rgba(16, 185, 129, 0.12)',
              border: '1px solid rgba(52, 211, 153, 0.3)',
              marginBottom: '20px',
              backdropFilter: 'blur(8px)',
            }}
          >
            <span
              style={{
                width: 8,
                height: 8,
                borderRadius: '50%',
                background: '#10B981',
                boxShadow: '0 0 10px #10B981',
              }}
              className="beacon-pulse"
            />
            <span style={{ fontSize: '0.8rem', fontWeight: 700, color: '#34D399', letterSpacing: '0.04em' }}>
              ZIPSPOT MOBILITY GRID • SUPABASE POSTGRESQL VERIFIED
            </span>
          </div>

          {/* Main Headline */}
          <h1
            className="hero-reveal-1"
            style={{
              fontSize: 'clamp(2.5rem, 5vw, 3.8rem)',
              fontWeight: 800,
              lineHeight: 1.1,
              letterSpacing: '-0.03em',
              color: '#FFFFFF',
              marginBottom: '18px',
            }}
          >
            {t.heroTitleStart}{' '}
            <span className="text-shimmer">
              {t.heroTitleAccent}
            </span>
          </h1>

          {/* Supporting Copy */}
          <p
            className="hero-reveal-2"
            style={{
              fontSize: '1.15rem',
              color: '#94A3B8',
              lineHeight: 1.6,
              marginBottom: '32px',
              maxWidth: '560px',
            }}
          >
            {t.heroSubtitle}
          </p>

          {/* Integrated Search Card */}
          <div
            className="hero-search-box hero-reveal-3"
            style={{
              padding: '24px 26px',
            }}
          >
            {/* Quick Hotspot Chips */}
            <div style={{ marginBottom: '18px' }}>
              <div style={{ fontSize: '0.75rem', fontWeight: 700, color: '#64748B', marginBottom: '8px', letterSpacing: '0.05em' }}>
                POPULAR HOTSPOTS:
              </div>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                {quickHotspots.map((spot) => {
                  const isActive = searchParams.location === spot;
                  return (
                    <button
                      key={spot}
                      type="button"
                      onClick={() => handleSelectHotspot(spot)}
                      style={{
                        padding: '6px 12px',
                        borderRadius: '14px',
                        fontSize: '0.8rem',
                        fontWeight: 600,
                        background: isActive ? '#10B981' : 'rgba(255, 255, 255, 0.06)',
                        color: isActive ? '#0A192F' : '#CBD5E1',
                        border: isActive ? '1px solid #34D399' : '1px solid rgba(255, 255, 255, 0.1)',
                        cursor: 'pointer',
                        transition: 'all 0.2s ease',
                      }}
                    >
                      {spot}
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Inputs Container */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr', gap: '14px', marginBottom: '20px' }}>
              {/* Destination Input */}
              <div>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
                  <label htmlFor="hero-destination" style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.8rem', fontWeight: 700, color: '#E2E8F0', margin: 0 }}>
                    <MapPin size={15} color="#10B981" />
                    <span>{t.heroDestinationLabel}</span>
                  </label>
                  {onLocateMe && (
                    <button
                      type="button"
                      onClick={onLocateMe}
                      disabled={isLocating}
                      style={{
                        background: 'rgba(16, 185, 129, 0.15)',
                        border: '1px solid rgba(52, 211, 153, 0.3)',
                        borderRadius: '6px',
                        padding: '2px 8px',
                        fontSize: '0.72rem',
                        fontWeight: 700,
                        color: '#34D399',
                        display: 'flex',
                        alignItems: 'center',
                        gap: '4px',
                        cursor: isLocating ? 'wait' : 'pointer',
                      }}
                      title="Auto-detect current GPS location in Gujarat"
                    >
                      <Navigation size={11} />
                      <span>{isLocating ? 'Locating...' : 'Use My GPS'}</span>
                    </button>
                  )}
                </div>
                <div style={{ position: 'relative' }}>
                  <input
                    id="hero-destination"
                    name="hero-destination"
                    type="text"
                    value={searchParams.location}
                    onChange={(e) => onSearchParamsChange({ location: e.target.value })}
                    placeholder="Search district, venue, or street address..."
                    style={{
                      width: '100%',
                      padding: '12px 14px 12px 40px',
                      borderRadius: '12px',
                      border: '1px solid rgba(255, 255, 255, 0.15)',
                      background: 'rgba(5, 11, 20, 0.75)',
                      color: '#FFFFFF',
                      fontSize: '0.95rem',
                      outline: 'none',
                      transition: 'border-color 0.2s, box-shadow 0.2s',
                    }}
                    onFocus={(e) => {
                      e.target.style.borderColor = '#10B981';
                      e.target.style.boxShadow = '0 0 15px rgba(16, 185, 129, 0.3)';
                    }}
                    onBlur={(e) => {
                      e.target.style.borderColor = 'rgba(255, 255, 255, 0.15)';
                      e.target.style.boxShadow = 'none';
                    }}
                  />
                  <Search size={18} color="#94A3B8" style={{ position: 'absolute', left: '14px', top: '13px' }} />
                </div>
              </div>

              {/* Vehicle Type & Date */}
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(140px, 1fr))', gap: '12px' }}>
                <div>
                  <label htmlFor="hero-vehicle-type" style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.8rem', fontWeight: 700, color: '#E2E8F0', marginBottom: '6px' }}>
                    <Car size={15} color="#10B981" />
                    <span>Vehicle Category</span>
                  </label>
                  <select
                    id="hero-vehicle-type"
                    name="hero-vehicle-type"
                    value={searchParams.vehicleType}
                    onChange={(e) => onSearchParamsChange({ vehicleType: e.target.value as VehicleType })}
                    style={{
                      width: '100%',
                      padding: '11px 12px',
                      borderRadius: '12px',
                      border: '1px solid rgba(255, 255, 255, 0.15)',
                      background: '#0B132B',
                      color: '#FFFFFF',
                      fontSize: '0.9rem',
                      outline: 'none',
                    }}
                  >
                    <option value="car">Standard Sedan / Hatch</option>
                    <option value="suv">SUV / Premium Crossover</option>
                    <option value="ev">⚡ EV (Fast Charger)</option>
                    <option value="two-wheeler">🏍️ Two-Wheeler / Moto</option>
                  </select>
                </div>

                <div>
                  <label htmlFor="hero-booking-date" style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.8rem', fontWeight: 700, color: '#E2E8F0', marginBottom: '6px' }}>
                    <Calendar size={15} color="#10B981" />
                    <span>Booking Date</span>
                  </label>
                  <input
                    id="hero-booking-date"
                    name="hero-booking-date"
                    type="date"
                    value={searchParams.date}
                    onChange={(e) => onSearchParamsChange({ date: e.target.value })}
                    style={{
                      width: '100%',
                      padding: '10px 12px',
                      borderRadius: '12px',
                      border: '1px solid rgba(255, 255, 255, 0.15)',
                      background: '#0B132B',
                      color: '#FFFFFF',
                      fontSize: '0.9rem',
                      outline: 'none',
                    }}
                  />
                </div>
              </div>

              {/* Entry & Exit Time */}
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px' }}>
                <div>
                  <label htmlFor="hero-arrival-time" style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.8rem', fontWeight: 700, color: '#E2E8F0', marginBottom: '6px' }}>
                    <Clock size={15} color="#10B981" />
                    <span>Arrival Window</span>
                  </label>
                  <input
                    id="hero-arrival-time"
                    name="hero-arrival-time"
                    type="time"
                    value={searchParams.startTime}
                    onChange={(e) => onSearchParamsChange({ startTime: e.target.value })}
                    style={{
                      width: '100%',
                      padding: '10px 12px',
                      borderRadius: '12px',
                      border: '1px solid rgba(255, 255, 255, 0.15)',
                      background: '#0B132B',
                      color: '#FFFFFF',
                      fontSize: '0.9rem',
                    }}
                  />
                </div>

                <div>
                  <label htmlFor="hero-departure-time" style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.8rem', fontWeight: 700, color: '#E2E8F0', marginBottom: '6px' }}>
                    <Clock size={15} color="#10B981" />
                    <span>Departure Time</span>
                  </label>
                  <input
                    id="hero-departure-time"
                    name="hero-departure-time"
                    type="time"
                    value={searchParams.endTime}
                    onChange={(e) => onSearchParamsChange({ endTime: e.target.value })}
                    style={{
                      width: '100%',
                      padding: '10px 12px',
                      borderRadius: '12px',
                      border: '1px solid rgba(255, 255, 255, 0.15)',
                      background: '#0B132B',
                      color: '#FFFFFF',
                      fontSize: '0.9rem',
                    }}
                  />
                </div>
              </div>
            </div>

            {/* Action Bar with Duration and 21st-inspired Glow Button */}
            <div style={{ display: 'flex', flexWrap: 'wrap', justifyContent: 'space-between', alignItems: 'center', gap: '14px' }}>
              <div style={{ fontSize: '0.85rem', color: '#94A3B8' }}>
                Session Window:{' '}
                <strong style={{ color: '#34D399', fontFamily: 'var(--font-mono)' }}>
                  {getDurationString()}
                </strong>
              </div>

              <button
                type="button"
                onClick={onExecuteSearch}
                className="glow-btn"
                style={{ flexGrow: 1, minWidth: '200px' }}
              >
                <span>{t.heroCta}</span>
                <ArrowRight size={18} />
              </button>
            </div>
          </div>
        </div>

        {/* RIGHT COLUMN: ANIMATED RADAR MAP COMPOSITION WITH REAL-TIME PREVIEW */}
        <div className="hero-reveal-3">
          <div
            className="tech-glass-dark"
            style={{
              borderRadius: '28px',
              padding: '24px',
              position: 'relative',
              overflow: 'hidden',
              border: '1px solid rgba(52, 211, 153, 0.25)',
              boxShadow: '0 25px 60px -15px rgba(0, 0, 0, 0.6), 0 0 35px rgba(16, 185, 129, 0.12)',
            }}
          >
            {/* Top Telemetry Header */}
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                marginBottom: '16px',
                borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
                paddingBottom: '12px',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Radio size={16} color="#10B981" />
                <span style={{ fontSize: '0.75rem', fontWeight: 700, color: '#34D399', letterSpacing: '0.06em' }}>
                  MOBILITY RADAR • GUJARAT METRO CORRIDOR
                </span>
              </div>
              <span
                style={{
                  fontSize: '0.7rem',
                  color: '#94A3B8',
                  background: 'rgba(255, 255, 255, 0.06)',
                  padding: '3px 8px',
                  borderRadius: '10px',
                }}
              >
                Simulated Demo Feed
              </span>
            </div>

            {/* ANIMATED RADAR & ROUTE FLOW CANVAS */}
            <div
              style={{
                position: 'relative',
                height: '240px',
                background: '#040914',
                borderRadius: '18px',
                border: '1px solid rgba(255, 255, 255, 0.06)',
                overflow: 'hidden',
                marginBottom: '18px',
              }}
            >
              {/* Radial Radar Rings */}
              <div
                style={{
                  position: 'absolute',
                  top: '50%',
                  left: '50%',
                  transform: 'translate(-50%, -50%)',
                  width: '280px',
                  height: '280px',
                  borderRadius: '50%',
                  border: '1px dashed rgba(52, 211, 153, 0.15)',
                  pointerEvents: 'none',
                }}
              />
              <div
                style={{
                  position: 'absolute',
                  top: '50%',
                  left: '50%',
                  transform: 'translate(-50%, -50%)',
                  width: '160px',
                  height: '160px',
                  borderRadius: '50%',
                  border: '1px solid rgba(56, 189, 248, 0.12)',
                  pointerEvents: 'none',
                }}
              />

              {/* Radar Rotating Sweep Beam */}
              <div
                className="radar-sweep-cone"
                style={{
                  position: 'absolute',
                  top: '50%',
                  left: '50%',
                  width: '240px',
                  height: '240px',
                  marginTop: '-120px',
                  marginLeft: '-120px',
                  borderRadius: '50%',
                  background: 'conic-gradient(from 0deg, transparent 0deg, rgba(16, 185, 129, 0.22) 60deg, transparent 65deg)',
                  pointerEvents: 'none',
                }}
              />

              {/* SVG Animated Route Lines */}
              <svg
                width="100%"
                height="100%"
                style={{ position: 'absolute', top: 0, left: 0, pointerEvents: 'none' }}
              >
                <defs>
                  <linearGradient id="routeGrad1" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" stopColor="#38BDF8" stopOpacity="0.8" />
                    <stop offset="100%" stopColor="#10B981" stopOpacity="1" />
                  </linearGradient>
                  <linearGradient id="routeGrad2" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" stopColor="#10B981" stopOpacity="0.8" />
                    <stop offset="100%" stopColor="#A3E635" stopOpacity="1" />
                  </linearGradient>
                </defs>

                {/* Path 1: Origin to Hub 1 */}
                <path
                  d="M 50 120 Q 140 40 220 50"
                  fill="none"
                  stroke="rgba(255,255,255,0.08)"
                  strokeWidth="3"
                />
                <path
                  d="M 50 120 Q 140 40 220 50"
                  fill="none"
                  stroke="url(#routeGrad1)"
                  strokeWidth="3"
                  className="route-stream-active"
                />

                {/* Path 2: Origin to Hub 2 */}
                <path
                  d="M 50 120 Q 180 140 330 110"
                  fill="none"
                  stroke="rgba(255,255,255,0.08)"
                  strokeWidth="3"
                />
                <path
                  d="M 50 120 Q 180 140 330 110"
                  fill="none"
                  stroke="url(#routeGrad2)"
                  strokeWidth="3"
                  className="route-stream-fast"
                />

                {/* Path 3: Origin to Hub 3 */}
                <path
                  d="M 50 120 Q 120 200 240 190"
                  fill="none"
                  stroke="rgba(255,255,255,0.08)"
                  strokeWidth="3"
                />
                <path
                  d="M 50 120 Q 120 200 240 190"
                  fill="none"
                  stroke="url(#routeGrad1)"
                  strokeWidth="3"
                  className="route-stream-active"
                />
              </svg>

              {/* Origin Marker (Driver Position) */}
              <div
                style={{
                  position: 'absolute',
                  top: '120px',
                  left: '50px',
                  transform: 'translate(-50%, -50%)',
                  textAlign: 'center',
                }}
              >
                <div
                  style={{
                    width: 28,
                    height: 28,
                    borderRadius: '50%',
                    background: '#38BDF8',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    boxShadow: '0 0 16px #38BDF8',
                    border: '2px solid #FFFFFF',
                  }}
                >
                  <Navigation size={14} color="#0A192F" />
                </div>
                <span style={{ fontSize: '0.65rem', color: '#38BDF8', fontWeight: 700, marginTop: '2px', display: 'block' }}>
                  YOUR CAR
                </span>
              </div>

              {/* Hub Marker 1: Sarveshwar Chowk */}
              <button
                type="button"
                onClick={() => handlePreviewNodeClick(0)}
                style={{
                  position: 'absolute',
                  top: '50px',
                  left: '220px',
                  transform: 'translate(-50%, -50%)',
                  background: activePreviewIndex === 0 ? '#10B981' : '#0B132B',
                  border: activePreviewIndex === 0 ? '2px solid #A3E635' : '1px solid #10B981',
                  borderRadius: '14px',
                  padding: '4px 10px',
                  color: '#FFFFFF',
                  fontSize: '0.75rem',
                  fontWeight: 700,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  cursor: 'pointer',
                  boxShadow: activePreviewIndex === 0 ? '0 0 20px #10B981' : '0 4px 10px rgba(0,0,0,0.4)',
                  transition: 'all 0.2s ease',
                }}
              >
                <span style={{ width: 6, height: 6, borderRadius: '50%', background: '#34D399' }} className="beacon-pulse" />
                <span>₹20/h • 42 Free</span>
              </button>

              {/* Hub Marker 2: Trikon Baug */}
              <button
                type="button"
                onClick={() => handlePreviewNodeClick(1)}
                style={{
                  position: 'absolute',
                  top: '110px',
                  left: '330px',
                  transform: 'translate(-50%, -50%)',
                  background: activePreviewIndex === 1 ? '#10B981' : '#0B132B',
                  border: activePreviewIndex === 1 ? '2px solid #A3E635' : '1px solid #10B981',
                  borderRadius: '14px',
                  padding: '4px 10px',
                  color: '#FFFFFF',
                  fontSize: '0.75rem',
                  fontWeight: 700,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  cursor: 'pointer',
                  boxShadow: activePreviewIndex === 1 ? '0 0 20px #10B981' : '0 4px 10px rgba(0,0,0,0.4)',
                  transition: 'all 0.2s ease',
                }}
              >
                <span style={{ width: 6, height: 6, borderRadius: '50%', background: '#34D399' }} className="beacon-pulse" />
                <span>₹20/h • 38 Free</span>
              </button>

              {/* Hub Marker 3: Crystal Mall */}
              <button
                type="button"
                onClick={() => handlePreviewNodeClick(2)}
                style={{
                  position: 'absolute',
                  top: '190px',
                  left: '240px',
                  transform: 'translate(-50%, -50%)',
                  background: activePreviewIndex === 2 ? '#10B981' : '#0B132B',
                  border: activePreviewIndex === 2 ? '2px solid #A3E635' : '1px solid #10B981',
                  borderRadius: '14px',
                  padding: '4px 10px',
                  color: '#FFFFFF',
                  fontSize: '0.75rem',
                  fontWeight: 700,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  cursor: 'pointer',
                  boxShadow: activePreviewIndex === 2 ? '0 0 20px #10B981' : '0 4px 10px rgba(0,0,0,0.4)',
                  transition: 'all 0.2s ease',
                }}
              >
                <span style={{ width: 6, height: 6, borderRadius: '50%', background: '#34D399' }} className="beacon-pulse" />
                <span>₹30/h • 64 Free</span>
              </button>
            </div>

            {/* FLOATING ACTIVE FACILITY PREVIEW CARD */}
            <div
              className="float-levitate"
              style={{
                background: '#0B132B',
                borderRadius: '18px',
                padding: '14px 16px',
                border: '1.5px solid #10B981',
                boxShadow: '0 12px 30px rgba(0, 0, 0, 0.5), 0 0 20px rgba(16, 185, 129, 0.2)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '14px',
                marginBottom: '18px',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                <div
                  style={{
                    width: '64px',
                    height: '64px',
                    borderRadius: '12px',
                    overflow: 'hidden',
                    flexShrink: 0,
                  }}
                >
                  <ImageWithFallback
                    src={currentPreview.imageUrl}
                    fallbackSrc={currentPreview.fallbackImageUrl}
                    alt={currentPreview.name}
                    aspectRatio="1/1"
                  />
                </div>

                <div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '2px' }}>
                    <span className="badge badge-emerald" style={{ fontSize: '0.7rem', padding: '2px 8px' }}>
                      <CheckCircle2 size={11} /> {currentPreview.city}
                    </span>
                    <span style={{ fontSize: '0.75rem', color: '#94A3B8' }}>
                      {currentPreview.area}
                    </span>
                  </div>
                  <h4 style={{ fontSize: '1rem', color: '#FFFFFF', margin: 0 }}>
                    {currentPreview.name}
                  </h4>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '12px', marginTop: '4px', fontSize: '0.8rem' }}>
                    <span style={{ color: '#34D399', fontWeight: 700 }}>
                      {currentPreview.availableSlots} bays open (Demo)
                    </span>
                    <span style={{ color: '#CBD5E1' }}>
                      ₹{currentPreview.hourlyRate.toFixed(0)}/hr
                    </span>
                    <span style={{ display: 'flex', alignItems: 'center', gap: '3px', color: '#FBBF24' }}>
                      <Star size={12} fill="#FBBF24" /> {currentPreview.rating}
                    </span>
                  </div>
                </div>
              </div>

              <button
                type="button"
                onClick={() => {
                  if (onSelectFacility) {
                    onSelectFacility(currentPreview);
                  }
                  document.getElementById('discovery')?.scrollIntoView({ behavior: 'smooth' });
                }}
                className="btn-primary"
                style={{ padding: '8px 14px', fontSize: '0.85rem', flexShrink: 0 }}
              >
                <span>Reserve</span>
                <ArrowRight size={15} />
              </button>
            </div>

            {/* 4 MOBILITY VALUE PILLARS */}
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: '8px' }}>
              <div style={{ textAlign: 'center', background: 'rgba(255, 255, 255, 0.04)', padding: '10px 6px', borderRadius: '12px' }}>
                <ShieldCheck size={18} color="#10B981" style={{ margin: '0 auto 4px auto', display: 'block' }} />
                <div style={{ fontSize: '0.75rem', fontWeight: 700 }}>Guaranteed</div>
                <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>No circling</div>
              </div>

              <div style={{ textAlign: 'center', background: 'rgba(255, 255, 255, 0.04)', padding: '10px 6px', borderRadius: '12px' }}>
                <Zap size={18} color="#A3E635" style={{ margin: '0 auto 4px auto', display: 'block' }} />
                <div style={{ fontSize: '0.75rem', fontWeight: 700 }}>ALPR Gate</div>
                <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>Auto boom</div>
              </div>

              <div style={{ textAlign: 'center', background: 'rgba(255, 255, 255, 0.04)', padding: '10px 6px', borderRadius: '12px' }}>
                <Clock size={18} color="#38BDF8" style={{ margin: '0 auto 4px auto', display: 'block' }} />
                <div style={{ fontSize: '0.75rem', fontWeight: 700 }}>15m Grace</div>
                <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>Flexible hold</div>
              </div>

              <div style={{ textAlign: 'center', background: 'rgba(255, 255, 255, 0.04)', padding: '10px 6px', borderRadius: '12px' }}>
                <TrendingUp size={18} color="#FBBF24" style={{ margin: '0 auto 4px auto', display: 'block' }} />
                <div style={{ fontSize: '0.75rem', fontWeight: 700 }}>₹0 Surge</div>
                <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>Fixed price</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
};
