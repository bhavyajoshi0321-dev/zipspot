import React, { useState } from 'react';
import type { AppRole } from '../types';
import type { UserSession } from './AuthModal';
import { getTranslations, type AppLanguage } from '../i18n/translations';
import { 
  Menu, 
  X, 
  BookmarkCheck, 
  Compass,
  Car,
  Shield,
  Database,
  LogIn,
  UserPlus,
  LogOut,
  UserCircle,
  Sun,
  Moon
} from 'lucide-react';

interface NavbarProps {
  currentRole: AppRole;
  onRoleChange: (role: AppRole) => void;
  activeBookingsCount: number;
  onOpenMyBookings: () => void;
  onOpenUserDashboard: () => void;
  onOpenAttendantDashboard: () => void;
  onOpenAdminDashboard: () => void;
  onFindParkingClick?: () => void;
  userSession?: UserSession | null;
  onOpenAuthModal?: (mode?: 'login' | 'signup') => void;
  onSignOut?: () => void;
  theme?: 'light' | 'dark';
  onToggleTheme?: () => void;
  language?: AppLanguage;
  onLanguageChange?: (lang: AppLanguage) => void;
}

export const Navbar: React.FC<NavbarProps> = ({
  currentRole,
  onRoleChange,
  activeBookingsCount,
  onOpenMyBookings,
  onOpenUserDashboard,
  onOpenAttendantDashboard,
  onOpenAdminDashboard,
  onFindParkingClick,
  userSession,
  onOpenAuthModal,
  onSignOut,
  theme = 'light',
  onToggleTheme,
  language = 'en',
  onLanguageChange,
}) => {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const t = getTranslations(language);

  const scrollToSection = (id: string) => {
    setMobileMenuOpen(false);
    const element = document.getElementById(id);
    if (element) {
      element.scrollIntoView({ behavior: 'smooth' });
    }
  };

  return (
    <header
      style={{
        position: 'sticky',
        top: 0,
        zIndex: 500,
        width: '100%',
        background: 'rgba(18, 24, 32, 0.94)',
        backdropFilter: 'blur(16px)',
        WebkitBackdropFilter: 'blur(16px)',
        borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
        transition: 'all 0.2s ease',
      }}
    >
      <div
        style={{
          maxWidth: '1280px',
          margin: '0 auto',
          padding: '12px 24px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
        }}
      >
        {/* Brand Logo - ZipSpot */}
        <a
          href="#"
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '12px',
            textDecoration: 'none',
          }}
        >
          <div
            style={{
              width: 38,
              height: 38,
              borderRadius: '10px',
              background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              boxShadow: '0 0 16px rgba(16, 185, 129, 0.4)',
              border: '1px solid rgba(163, 230, 53, 0.4)',
            }}
          >
            <span
              style={{
                fontFamily: 'var(--font-sans)',
                fontWeight: 900,
                fontSize: '1.25rem',
                color: '#FFFFFF',
                lineHeight: 1,
              }}
            >
              Z
            </span>
          </div>

          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <span
                style={{
                  fontSize: '1.35rem',
                  fontWeight: 800,
                  letterSpacing: '-0.03em',
                  color: '#FFFFFF',
                }}
              >
                Zip<span style={{ color: '#10B981' }}>Spot</span>
              </span>
              <span
                style={{
                  fontSize: '0.65rem',
                  fontWeight: 700,
                  background: 'rgba(16, 185, 129, 0.15)',
                  color: '#34D399',
                  padding: '2px 7px',
                  borderRadius: '12px',
                  border: '1px solid rgba(52, 211, 153, 0.3)',
                  letterSpacing: '0.04em',
                }}
              >
                SUPABASE
              </span>
            </div>
            <span
              style={{
                fontSize: '0.7rem',
                color: '#94A3B8',
                letterSpacing: '0.02em',
                fontWeight: 500,
                display: 'block',
              }}
            >
              {t.tagline}
            </span>
          </div>
        </a>

        {/* Role Switcher Pill (User | Attendant | Admin) */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            background: 'rgba(255, 255, 255, 0.08)',
            padding: '3px',
            borderRadius: '12px',
            border: '1px solid rgba(255, 255, 255, 0.12)'
          }}
          className="desktop-nav"
        >
          <button
            onClick={() => onRoleChange('user')}
            style={{
              padding: '6px 14px',
              borderRadius: '9px',
              border: 'none',
              background: currentRole === 'user' ? '#059669' : 'transparent',
              color: currentRole === 'user' ? '#FFFFFF' : '#94A3B8',
              fontSize: '0.8rem',
              fontWeight: 700,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              transition: 'all 0.15s ease'
            }}
          >
            <span>👤</span> {t.roleDriver}
          </button>

          <button
            onClick={() => {
              onRoleChange('attendant');
              onOpenAttendantDashboard();
            }}
            style={{
              padding: '6px 14px',
              borderRadius: '9px',
              border: 'none',
              background: currentRole === 'attendant' ? '#059669' : 'transparent',
              color: currentRole === 'attendant' ? '#FFFFFF' : '#94A3B8',
              fontSize: '0.8rem',
              fontWeight: 700,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              transition: 'all 0.15s ease'
            }}
          >
            <Shield size={14} /> {t.roleAttendant}
          </button>

          <button
            onClick={() => {
              onRoleChange('admin');
              onOpenAdminDashboard();
            }}
            style={{
              padding: '6px 14px',
              borderRadius: '9px',
              border: 'none',
              background: currentRole === 'admin' ? '#059669' : 'transparent',
              color: currentRole === 'admin' ? '#FFFFFF' : '#94A3B8',
              fontSize: '0.8rem',
              fontWeight: 700,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              transition: 'all 0.15s ease'
            }}
          >
            <Database size={14} /> {t.roleAdmin}
          </button>
        </div>

        {/* Desktop Navigation Links & Supabase Auth Actions */}
        <nav
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '14px',
          }}
          className="desktop-nav"
        >
          <button
            onClick={() => {
              if (onFindParkingClick) {
                onFindParkingClick();
              } else {
                scrollToSection('discovery');
              }
            }}
            style={{
              background: 'transparent',
              border: 'none',
              color: '#CBD5E1',
              fontSize: '0.88rem',
              fontWeight: 600,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px'
            }}
          >
            <Compass size={15} color="#10B981" />
            {t.navFindParking}
          </button>

          <button
            onClick={onOpenUserDashboard}
            style={{
              background: 'transparent',
              border: 'none',
              color: '#CBD5E1',
              fontSize: '0.88rem',
              fontWeight: 600,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px'
            }}
          >
            <Car size={15} color="#10B981" />
            {t.navMyVehicles}
          </button>

          {/* Language Switcher (EN | GU | HI) */}
          {onLanguageChange && (
            <div
              role="group"
              aria-label="Language switcher"
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                background: 'rgba(255, 255, 255, 0.08)',
                borderRadius: '10px',
                padding: '2px',
                border: '1px solid rgba(255, 255, 255, 0.12)',
              }}
            >
              {([
                { code: 'en', label: 'EN' },
                { code: 'gu', label: 'ગુજ' },
                { code: 'hi', label: 'हिं' },
              ] as const).map((item) => {
                const active = language === item.code;
                return (
                  <button
                    key={item.code}
                    type="button"
                    onClick={() => onLanguageChange(item.code)}
                    style={{
                      padding: '4px 7px',
                      borderRadius: '7px',
                      border: 'none',
                      fontSize: '0.72rem',
                      fontWeight: 700,
                      cursor: 'pointer',
                      background: active ? '#059669' : 'transparent',
                      color: active ? '#FFFFFF' : '#CBD5E1',
                    }}
                  >
                    {item.label}
                  </button>
                );
              })}
            </div>
          )}

          {/* Theme Toggle (Light / Night-Drive) */}
          {onToggleTheme && (
            <button
              type="button"
              onClick={onToggleTheme}
              aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to Night-Drive dark mode'}
              title={theme === 'dark' ? 'Light Mode' : 'Night-Drive Dark Mode'}
              style={{
                width: 36,
                height: 36,
                borderRadius: '10px',
                border: '1px solid rgba(255, 255, 255, 0.14)',
                background: theme === 'dark' ? 'rgba(16, 185, 129, 0.2)' : 'rgba(255, 255, 255, 0.08)',
                color: theme === 'dark' ? '#A3E635' : '#E2E8F0',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                cursor: 'pointer',
              }}
            >
              {theme === 'dark' ? <Sun size={16} /> : <Moon size={16} />}
            </button>
          )}

          {/* Active Bookings / Passes Button */}
          <button
            onClick={onOpenMyBookings}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              padding: '7px 14px',
              borderRadius: '10px',
              border: '1px solid rgba(255, 255, 255, 0.15)',
              background: 'rgba(255, 255, 255, 0.08)',
              color: '#FFFFFF',
              fontSize: '0.85rem',
              fontWeight: 700,
              cursor: 'pointer'
            }}
          >
            <BookmarkCheck size={15} color="#34D399" />
            <span>{t.navGatePasses}</span>
            {activeBookingsCount > 0 && (
              <span
                style={{
                  background: '#10B981',
                  color: '#FFFFFF',
                  fontSize: '0.72rem',
                  fontWeight: 800,
                  padding: '1px 6px',
                  borderRadius: '10px',
                }}
              >
                {activeBookingsCount}
              </span>
            )}
          </button>

          {/* User Auth Status / Actions */}
          {userSession ? (
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  padding: '6px 12px',
                  borderRadius: '10px',
                  background: 'rgba(16, 185, 129, 0.15)',
                  border: '1px solid rgba(52, 211, 153, 0.3)',
                  color: '#FFFFFF',
                  fontSize: '0.82rem',
                }}
              >
                <UserCircle size={15} color="#34D399" />
                <span style={{ fontWeight: 700 }}>
                  {userSession.fullName || userSession.email.split('@')[0]}
                </span>
                <span style={{ fontSize: '0.68rem', background: '#059669', padding: '1px 5px', borderRadius: '4px', textTransform: 'uppercase' }}>
                  {userSession.role}
                </span>
              </div>

              {onSignOut && (
                <button
                  onClick={onSignOut}
                  title="Sign out of ZipSpot session"
                  style={{
                    padding: '7px 10px',
                    borderRadius: '8px',
                    border: '1px solid rgba(255, 255, 255, 0.15)',
                    background: 'rgba(239, 68, 68, 0.15)',
                    color: '#F87171',
                    fontSize: '0.8rem',
                    fontWeight: 700,
                    cursor: 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '4px',
                  }}
                >
                  <LogOut size={13} />
                  <span>Logout</span>
                </button>
              )}
            </div>
          ) : (
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              {onOpenAuthModal && (
                <>
                  <button
                    onClick={() => onOpenAuthModal('login')}
                    style={{
                      background: 'transparent',
                      border: '1px solid rgba(255, 255, 255, 0.2)',
                      padding: '7px 13px',
                      borderRadius: '10px',
                      color: '#FFFFFF',
                      fontSize: '0.85rem',
                      fontWeight: 700,
                      cursor: 'pointer',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '5px',
                    }}
                  >
                    <LogIn size={14} color="#34D399" />
                    <span>Sign In</span>
                  </button>

                  <button
                    onClick={() => onOpenAuthModal('signup')}
                    style={{
                      background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
                      border: 'none',
                      padding: '7px 14px',
                      borderRadius: '10px',
                      color: '#FFFFFF',
                      fontSize: '0.85rem',
                      fontWeight: 700,
                      cursor: 'pointer',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '5px',
                      boxShadow: '0 2px 8px rgba(16, 185, 129, 0.35)',
                    }}
                  >
                    <UserPlus size={14} />
                    <span>Register</span>
                  </button>
                </>
              )}
            </div>
          )}
        </nav>

        {/* Mobile Hamburger Toggle */}
        <button
          onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
          style={{
            background: 'transparent',
            border: 'none',
            color: '#FFFFFF',
            cursor: 'pointer',
            padding: '8px',
            display: 'none',
          }}
          className="mobile-toggle"
          aria-label="Toggle menu"
        >
          {mobileMenuOpen ? <X size={24} /> : <Menu size={24} />}
        </button>
      </div>

      {/* Mobile Drawer Menu */}
      {mobileMenuOpen && (
        <div
          style={{
            background: 'rgba(18, 24, 32, 0.98)',
            borderTop: '1px solid rgba(255, 255, 255, 0.08)',
            padding: '20px 24px',
            display: 'flex',
            flexDirection: 'column',
            gap: '14px',
          }}
        >
          {/* User Session Info in Mobile */}
          {userSession ? (
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '10px 14px', background: 'rgba(16, 185, 129, 0.1)', borderRadius: '10px', border: '1px solid rgba(52, 211, 153, 0.3)' }}>
              <div>
                <strong style={{ color: '#FFFFFF', fontSize: '0.9rem', display: 'block' }}>
                  {userSession.fullName || userSession.email}
                </strong>
                <span style={{ fontSize: '0.75rem', color: '#34D399', textTransform: 'uppercase', fontWeight: 700 }}>
                  Role: {userSession.role}
                </span>
              </div>
              {onSignOut && (
                <button
                  onClick={() => { onSignOut(); setMobileMenuOpen(false); }}
                  style={{ background: '#EF4444', color: '#FFF', border: 'none', padding: '6px 12px', borderRadius: '6px', fontSize: '0.8rem', fontWeight: 700, cursor: 'pointer' }}
                >
                  Logout
                </button>
              )}
            </div>
          ) : (
            onOpenAuthModal && (
              <div style={{ display: 'flex', gap: '8px' }}>
                <button
                  onClick={() => { onOpenAuthModal('login'); setMobileMenuOpen(false); }}
                  style={{ flex: 1, padding: '10px', borderRadius: '8px', background: '#1E293B', color: '#FFF', border: '1px solid #334155', fontWeight: 700 }}
                >
                  Sign In
                </button>
                <button
                  onClick={() => { onOpenAuthModal('signup'); setMobileMenuOpen(false); }}
                  style={{ flex: 1, padding: '10px', borderRadius: '8px', background: '#059669', color: '#FFF', border: 'none', fontWeight: 700 }}
                >
                  Register
                </button>
              </div>
            )
          )}

          <div style={{ display: 'flex', gap: '8px', margin: '4px 0' }}>
            <button
              onClick={() => { onRoleChange('user'); setMobileMenuOpen(false); }}
              style={{ flex: 1, padding: '8px', borderRadius: '8px', background: currentRole === 'user' ? '#059669' : '#1E293B', color: '#FFF', border: 'none', fontWeight: 700 }}
            >
              Driver
            </button>
            <button
              onClick={() => { onRoleChange('attendant'); onOpenAttendantDashboard(); setMobileMenuOpen(false); }}
              style={{ flex: 1, padding: '8px', borderRadius: '8px', background: currentRole === 'attendant' ? '#059669' : '#1E293B', color: '#FFF', border: 'none', fontWeight: 700 }}
            >
              Attendant
            </button>
            <button
              onClick={() => { onRoleChange('admin'); onOpenAdminDashboard(); setMobileMenuOpen(false); }}
              style={{ flex: 1, padding: '8px', borderRadius: '8px', background: currentRole === 'admin' ? '#059669' : '#1E293B', color: '#FFF', border: 'none', fontWeight: 700 }}
            >
              Admin
            </button>
          </div>

          <button
            onClick={() => { scrollToSection('discovery'); setMobileMenuOpen(false); }}
            style={{ textAlign: 'left', background: 'transparent', border: 'none', color: '#FFFFFF', padding: '10px 0', fontSize: '1rem', fontWeight: 600 }}
          >
            Find Parking
          </button>
          <button
            onClick={() => { onOpenUserDashboard(); setMobileMenuOpen(false); }}
            style={{ textAlign: 'left', background: 'transparent', border: 'none', color: '#FFFFFF', padding: '10px 0', fontSize: '1rem', fontWeight: 600 }}
          >
            My Vehicles
          </button>
          <button
            onClick={() => { onOpenMyBookings(); setMobileMenuOpen(false); }}
            style={{ textAlign: 'left', background: 'transparent', border: 'none', color: '#10B981', padding: '10px 0', fontSize: '1rem', fontWeight: 700 }}
          >
            Active Passes ({activeBookingsCount})
          </button>
        </div>
      )}
    </header>
  );
};
