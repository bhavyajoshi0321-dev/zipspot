import React from 'react';
import { Search, LayoutGrid, QrCode, ShieldCheck, ArrowRight, Sparkles } from 'lucide-react';
import { getTranslations, type AppLanguage } from '../i18n/translations';

export const HowItWorks: React.FC<{ language?: AppLanguage }> = ({ language = 'en' }) => {
  const t = getTranslations(language);
  const steps = [
    {
      step: '01',
      title: 'Search & Compare',
      desc: 'Filter by live occupancy, EV superchargers, ceiling clearance, and distance to your destination.',
      icon: <Search size={22} color="#10B981" />,
    },
    {
      step: '02',
      title: 'Select Exact Bay',
      desc: 'Browse our architectural floor plan to choose ground floor, wide bays, or spots adjacent to elevators.',
      icon: <LayoutGrid size={22} color="#10B981" />,
    },
    {
      step: '03',
      title: 'Instant QR Hold',
      desc: 'Receive your unique booking reference and digital QR parking pass instantly with zero prepay lock.',
      icon: <QrCode size={22} color="#10B981" />,
    },
    {
      step: '04',
      title: 'Contactless Arrival',
      desc: 'Drive up, scan your pass at the entrance boom gate or let ALPR recognize your plate for frictionless entry.',
      icon: <ShieldCheck size={22} color="#10B981" />,
    },
  ];

  return (
    <section id="how-it-works" className="dot-matrix-bg" style={{ padding: '70px 24px', backgroundColor: 'var(--bg-subtle)', borderTop: '1px solid var(--border-subtle)', borderBottom: '1px solid var(--border-subtle)' }}>
      <div style={{ maxWidth: '1280px', margin: '0 auto' }}>
        <div style={{ textAlign: 'center', marginBottom: '50px' }}>
          <span className="badge badge-emerald" style={{ marginBottom: '12px' }}>
            <Sparkles size={12} /> EFFORTLESS MOBILITY
          </span>
          <h2 style={{ fontSize: '2.4rem', color: '#0A192F', margin: '6px 0', letterSpacing: '-0.02em', fontWeight: 800 }}>
            {t.howItWorksHeading}
          </h2>
          <p style={{ color: '#64748B', maxWidth: '560px', margin: '0 auto', fontSize: '1.05rem', lineHeight: 1.6 }}>
            {t.howItWorksSub}
          </p>
        </div>

        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))',
            gap: '24px',
            marginBottom: '40px',
          }}
        >
          {steps.map((item) => (
            <div
              key={item.step}
              className="card-hover"
              style={{
                background: '#FFFFFF',
                borderRadius: '24px',
                padding: '30px 24px',
                border: '1px solid #E2E8F0',
                boxShadow: '0 4px 20px rgba(15, 23, 42, 0.05)',
                position: 'relative',
                display: 'flex',
                flexDirection: 'column',
              }}
            >
              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  marginBottom: '20px',
                }}
              >
                <div
                  style={{
                    width: 50,
                    height: 50,
                    borderRadius: '14px',
                    background: '#ECFDF5',
                    border: '1px solid #A7F3D0',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    boxShadow: '0 4px 12px rgba(16, 185, 129, 0.15)',
                  }}
                >
                  {item.icon}
                </div>
                <span
                  style={{
                    fontFamily: 'var(--font-mono)',
                    fontWeight: 800,
                    fontSize: '1.3rem',
                    color: '#94A3B8',
                  }}
                >
                  {item.step}
                </span>
              </div>

              <h3 style={{ fontSize: '1.2rem', color: '#0A192F', marginBottom: '10px', fontWeight: 700 }}>
                {item.title}
              </h3>
              <p style={{ fontSize: '0.92rem', color: '#64748B', lineHeight: 1.6, margin: 0 }}>
                {item.desc}
              </p>
            </div>
          ))}
        </div>

        {/* Feature CTA Strip */}
        <div
          style={{
            background: 'linear-gradient(135deg, #0B132B 0%, #0F172A 100%)',
            borderRadius: '24px',
            padding: '36px 40px',
            color: '#FFFFFF',
            display: 'flex',
            flexWrap: 'wrap',
            justifyContent: 'space-between',
            alignItems: 'center',
            gap: '24px',
            boxShadow: '0 20px 40px -15px rgba(15, 23, 42, 0.3)',
            border: '1px solid rgba(52, 211, 153, 0.2)',
          }}
        >
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px' }}>
              <span className="badge badge-emerald" style={{ background: 'rgba(16, 185, 129, 0.2)', color: '#34D399', border: '1px solid rgba(16, 185, 129, 0.4)' }}>
                Zero Guesswork
              </span>
              <span style={{ fontSize: '0.85rem', color: '#94A3B8' }}>Available in all downtown parking decks</span>
            </div>
            <h3 style={{ fontSize: '1.5rem', color: '#FFFFFF', margin: 0, fontWeight: 800 }}>
              Ready to guarantee your arrival spot?
            </h3>
            <p style={{ color: '#94A3B8', fontSize: '0.95rem', margin: '4px 0 0 0' }}>
              Lock in your bay in 30 seconds. Cancel anytime before arrival with zero penalties.
            </p>
          </div>

          <button
            type="button"
            onClick={() => {
              document.getElementById('discovery')?.scrollIntoView({ behavior: 'smooth' });
            }}
            className="glow-btn"
            style={{ padding: '14px 28px', fontSize: '1rem' }}
          >
            <span>Explore Parking Grid</span>
            <ArrowRight size={18} />
          </button>
        </div>
      </div>
    </section>
  );
};
