import React, { useState, useEffect } from 'react';
import type { Booking } from '../types';
import { cancelBooking, extendBooking, getStoredBookings } from '../utils/storage';
import { MOCK_FACILITIES } from '../data/mockData';
import { getDirectionsUrl } from '../utils/geolocation';
import { QRCodeDisplay } from './QRCodeDisplay';
import { 
  X, 
  Car, 
  Trash2, 
  ExternalLink, 
  FileText,
  Clock,
  Download,
  Navigation
} from 'lucide-react';

interface MyBookingsModalProps {
  onClose: () => void;
  onRefreshBookings?: () => void;
}

export const MyBookingsModal: React.FC<MyBookingsModalProps> = ({ onClose, onRefreshBookings }) => {
  const [bookings, setBookings] = useState<Booking[]>(() => getStoredBookings());
  const [selectedPass, setSelectedPass] = useState<Booking | null>(null);
  const [filter, setFilter] = useState<'all' | 'active' | 'cancelled'>('all');
  const [cancelPromptId, setCancelPromptId] = useState<string | null>(null);
  const [extendFeedback, setExtendFeedback] = useState<{ id: string; ok: boolean; msg: string } | null>(null);
  const [nowMs, setNowMs] = useState<number>(() => Date.now());

  useEffect(() => {
    const timer = window.setInterval(() => setNowMs(Date.now()), 60_000);
    return () => window.clearInterval(timer);
  }, []);

  const getCountdownLabel = (b: Booking): string | null => {
    if (b.status !== 'active') return null;
    const now = new Date(nowMs);
    const todayIso = now.toISOString().split('T')[0];
    if (b.date > todayIso) return `Scheduled ${b.date}`;
    if (b.date < todayIso) return 'Past window';
    const [eH, eM] = b.endTime.split(':').map(Number);
    const endMins = eH * 60 + eM;
    const nowMins = now.getHours() * 60 + now.getMinutes();
    const diff = endMins - nowMins;
    if (diff <= 0) return 'Window ended';
    const hrs = Math.floor(diff / 60);
    const mins = diff % 60;
    return hrs > 0 ? `${hrs}h ${mins}m left` : `${mins}m left`;
  };

  const handleExtendBooking = (bookingId: string) => {
    const res = extendBooking(bookingId, 1);
    if (res.success && res.booking) {
      setBookings(getStoredBookings());
      if (selectedPass?.id === bookingId) {
        setSelectedPass(res.booking);
      }
      setExtendFeedback({
        id: bookingId,
        ok: true,
        msg: `Extended to ${res.booking.endTime} (+₹${res.booking.hourlyRate.toFixed(0)})`,
      });
      if (onRefreshBookings) onRefreshBookings();
    } else {
      setExtendFeedback({
        id: bookingId,
        ok: false,
        msg: res.error || 'Cannot extend booking.',
      });
    }
    setTimeout(() => setExtendFeedback(null), 3500);
  };

  const filteredBookings = bookings.filter((b) => {
    if (filter === 'active') return b.status === 'active';
    if (filter === 'cancelled') return b.status === 'cancelled';
    return true;
  });

  const handleCancelBooking = (bookingId: string) => {
    cancelBooking(bookingId);
    const updated = getStoredBookings();
    setBookings(updated);
    setCancelPromptId(null);
    if (selectedPass?.id === bookingId) {
      setSelectedPass(null);
    }
    if (onRefreshBookings) onRefreshBookings();
  };

  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div
        className="modal-content"
        onClick={(e) => e.stopPropagation()}
        style={{
          background: '#ffffff',
          borderRadius: '24px',
          width: '100%',
          maxWidth: selectedPass ? '520px' : '720px',
          maxHeight: '90vh',
          overflowY: 'auto',
          boxShadow: '0 25px 50px -12px rgba(15, 23, 42, 0.25)',
          border: '1px solid #E2E8F0',
        }}
      >
        {/* Header */}
        <div
          style={{
            padding: '20px 24px',
            borderBottom: '1px solid #E2E8F0',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            background: 'linear-gradient(180deg, #F8FAFC 0%, #FFFFFF 100%)',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <div
              style={{
                width: 38,
                height: 38,
                borderRadius: '10px',
                background: '#ECFDF5',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <FileText size={20} color="#059669" />
            </div>
            <div>
              <h3 style={{ fontSize: '1.25rem', color: '#0A192F', margin: 0 }}>
                {selectedPass ? 'Digital Parking Pass' : 'My Reservations'}
              </h3>
              <p style={{ fontSize: '0.8rem', color: '#64748B', margin: 0 }}>
                {selectedPass ? `Booking ${selectedPass.bookingReference}` : `${bookings.length} reservations recorded in localStorage`}
              </p>
            </div>
          </div>

          <button
            onClick={() => {
              if (selectedPass) setSelectedPass(null);
              else onClose();
            }}
            style={{
              padding: '6px',
              borderRadius: '8px',
              color: '#64748B',
              border: '1px solid #E2E8F0',
            }}
          >
            <X size={18} />
          </button>
        </div>

        {/* View 1: Detailed Pass view */}
        {selectedPass ? (
          <div style={{ padding: '24px' }}>
            <div
              style={{
                border: '2px dashed #059669',
                borderRadius: '18px',
                padding: '24px',
                background: '#FFFFFF',
                boxShadow: '0 8px 24px rgba(16, 185, 129, 0.1)',
                marginBottom: '20px',
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px', borderBottom: '1px solid #E2E8F0', paddingBottom: '12px' }}>
                <span style={{ fontWeight: 800, color: '#0A192F', fontSize: '1.1rem' }}>ZIPSPOT ENTRY PASS</span>
                <span className={`badge ${selectedPass.status === 'active' ? 'badge-emerald' : 'badge-slate'}`}>
                  {selectedPass.status.toUpperCase()}
                </span>
              </div>

              <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', margin: '16px 0' }}>
                <QRCodeDisplay value={selectedPass.qrPayload} size={160} />
                <span style={{ fontSize: '0.8rem', fontFamily: 'var(--font-mono)', fontWeight: 700, color: '#059669', marginTop: '10px' }}>
                  REF: {selectedPass.bookingReference}
                </span>
              </div>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', background: '#F8FAFC', padding: '14px', borderRadius: '12px', fontSize: '0.85rem' }}>
                <div>
                  <span style={{ color: '#64748B', fontSize: '0.75rem', display: 'block' }}>FACILITY</span>
                  <strong style={{ color: '#0A192F' }}>{selectedPass.facilityName}</strong>
                </div>
                <div>
                  <span style={{ color: '#64748B', fontSize: '0.75rem', display: 'block' }}>RESERVED BAY</span>
                  <strong style={{ color: '#059669', fontFamily: 'var(--font-mono)' }}>BAY {selectedPass.slotId} (L{selectedPass.floor})</strong>
                </div>
                <div>
                  <span style={{ color: '#64748B', fontSize: '0.75rem', display: 'block' }}>VEHICLE PLATE</span>
                  <strong style={{ fontFamily: 'var(--font-mono)' }}>{selectedPass.vehiclePlate}</strong>
                </div>
                <div>
                  <span style={{ color: '#64748B', fontSize: '0.75rem', display: 'block' }}>TIME WINDOW</span>
                  <strong>{selectedPass.startTime} - {selectedPass.endTime} ({selectedPass.durationHours} hrs)</strong>
                </div>
              </div>

              <div style={{ marginTop: '16px', paddingTop: '12px', borderTop: '1px solid #E2E8F0', display: 'flex', justifyContent: 'space-between', fontSize: '0.85rem' }}>
                <span style={{ color: '#64748B' }}>Total: <strong>₹{selectedPass.totalAmount.toFixed(0)}</strong></span>
                <span style={{ color: '#059669', fontWeight: 600 }}>Zero Contact Entry</span>
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'space-between', gap: '8px', flexWrap: 'wrap' }}>
              <button onClick={() => setSelectedPass(null)} className="btn-secondary" style={{ padding: '8px 16px' }}>
                Back to All Bookings
              </button>
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
                {(() => {
                  const fac = MOCK_FACILITIES.find((f) => f.id === selectedPass.facilityId);
                  if (!fac) return null;
                  return (
                    <a
                      href={getDirectionsUrl(fac.coordinates[0], fac.coordinates[1], fac.name)}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="btn-secondary"
                      style={{ padding: '8px 12px', fontSize: '0.85rem' }}
                    >
                      <Navigation size={14} />
                      <span>Navigate</span>
                    </a>
                  );
                })()}
                <button
                  onClick={() => {
                    const receipt = [
                      '========================================',
                      '          ZIPSPOT PARKING PASS          ',
                      '========================================',
                      `Reference   : ${selectedPass.bookingReference}`,
                      `Status      : ${selectedPass.status.toUpperCase()}`,
                      `Facility    : ${selectedPass.facilityName}`,
                      `Address     : ${selectedPass.facilityAddress}`,
                      `Bay / Floor : ${selectedPass.slotId} (Level ${selectedPass.floor})`,
                      `Vehicle     : ${selectedPass.vehiclePlate} (${selectedPass.vehicleType})`,
                      `Date        : ${selectedPass.date}`,
                      `Window      : ${selectedPass.startTime} - ${selectedPass.endTime} (${selectedPass.durationHours} hrs)`,
                      `Total Paid  : INR ${selectedPass.totalAmount.toFixed(2)}`,
                      `QR Token    : ${selectedPass.qrPayload}`,
                      '========================================',
                    ].join('\n');
                    const blob = new Blob([receipt], { type: 'text/plain;charset=utf-8' });
                    const url = URL.createObjectURL(blob);
                    const link = document.createElement('a');
                    link.href = url;
                    link.download = `${selectedPass.bookingReference}-pass.txt`;
                    link.click();
                    URL.revokeObjectURL(url);
                  }}
                  className="btn-secondary"
                  style={{ padding: '8px 12px', fontSize: '0.85rem' }}
                >
                  <Download size={14} />
                  <span>Save Pass</span>
                </button>
                {selectedPass.status === 'active' && (
                  <button
                    onClick={() => handleExtendBooking(selectedPass.id)}
                    className="btn-secondary"
                    style={{ padding: '8px 14px', borderColor: '#059669', color: '#059669' }}
                  >
                    <Clock size={15} />
                    <span>Extend +1 hr</span>
                  </button>
                )}
                <button onClick={() => window.print()} className="btn-primary" style={{ padding: '8px 18px' }}>
                  Print Pass
                </button>
              </div>
            </div>
            {extendFeedback && extendFeedback.id === selectedPass.id && (
              <div
                style={{
                  marginTop: '12px',
                  padding: '8px 12px',
                  borderRadius: '10px',
                  fontSize: '0.82rem',
                  fontWeight: 600,
                  background: extendFeedback.ok ? '#ECFDF5' : '#FEF2F2',
                  color: extendFeedback.ok ? '#065F46' : '#DC2626',
                }}
              >
                {extendFeedback.msg}
              </div>
            )}
          </div>
        ) : (
          /* View 2: Bookings List */
          <div style={{ padding: '24px' }}>
            {/* Filter Tabs */}
            <div style={{ display: 'flex', gap: '8px', marginBottom: '20px' }}>
              <button
                onClick={() => setFilter('all')}
                style={{
                  padding: '6px 14px',
                  borderRadius: '20px',
                  fontSize: '0.85rem',
                  fontWeight: 600,
                  background: filter === 'all' ? '#0F172A' : '#F1F5F9',
                  color: filter === 'all' ? '#FFFFFF' : '#475569',
                }}
              >
                All ({bookings.length})
              </button>
              <button
                onClick={() => setFilter('active')}
                style={{
                  padding: '6px 14px',
                  borderRadius: '20px',
                  fontSize: '0.85rem',
                  fontWeight: 600,
                  background: filter === 'active' ? '#059669' : '#F1F5F9',
                  color: filter === 'active' ? '#FFFFFF' : '#475569',
                }}
              >
                Active ({bookings.filter((b) => b.status === 'active').length})
              </button>
              <button
                onClick={() => setFilter('cancelled')}
                style={{
                  padding: '6px 14px',
                  borderRadius: '20px',
                  fontSize: '0.85rem',
                  fontWeight: 600,
                  background: filter === 'cancelled' ? '#EF4444' : '#F1F5F9',
                  color: filter === 'cancelled' ? '#FFFFFF' : '#475569',
                }}
              >
                Cancelled ({bookings.filter((b) => b.status === 'cancelled').length})
              </button>
            </div>

            {/* List */}
            {filteredBookings.length === 0 ? (
              <div style={{ textAlign: 'center', padding: '40px 20px', color: '#64748B' }}>
                <Car size={36} color="#CBD5E1" style={{ marginBottom: '8px' }} />
                <p style={{ margin: 0, fontWeight: 600 }}>No reservations found in this category.</p>
                <p style={{ fontSize: '0.85rem', marginTop: '4px' }}>
                  Explore parking spots on the map to create your first reservation.
                </p>
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
                {filteredBookings.map((b) => (
                  <div
                    key={b.id}
                    style={{
                      border: '1px solid #E2E8F0',
                      borderRadius: '16px',
                      padding: '16px 20px',
                      background: '#FFFFFF',
                      boxShadow: '0 2px 6px rgba(15, 23, 42, 0.04)',
                      display: 'flex',
                      flexWrap: 'wrap',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      gap: '12px',
                    }}
                  >
                    <div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px', flexWrap: 'wrap' }}>
                        <span className={`badge ${b.status === 'active' ? 'badge-emerald' : 'badge-slate'}`}>
                          {b.status.toUpperCase()}
                        </span>
                        <span style={{ fontFamily: 'var(--font-mono)', fontWeight: 700, fontSize: '0.85rem', color: '#0F172A' }}>
                          {b.bookingReference}
                        </span>
                        <span style={{ fontSize: '0.8rem', color: '#64748B' }}>• {b.date}</span>
                        {(() => {
                          const label = getCountdownLabel(b);
                          if (!label) return null;
                          return (
                            <span
                              style={{
                                display: 'inline-flex',
                                alignItems: 'center',
                                gap: '4px',
                                fontSize: '0.72rem',
                                fontWeight: 700,
                                color: '#059669',
                                background: '#ECFDF5',
                                padding: '2px 8px',
                                borderRadius: '9999px',
                              }}
                            >
                              <Clock size={11} />
                              {label}
                            </span>
                          );
                        })()}
                      </div>
                      <h4 style={{ fontSize: '1.05rem', color: '#0A192F', margin: 0 }}>
                        {b.facilityName}
                      </h4>
                      <div style={{ fontSize: '0.85rem', color: '#64748B', display: 'flex', flexWrap: 'wrap', gap: '12px', marginTop: '4px' }}>
                        <span>
                          Bay: <strong style={{ color: '#059669', fontFamily: 'var(--font-mono)' }}>{b.slotId} (L{b.floor})</strong>
                        </span>
                        <span>
                          Window: <strong>{b.startTime} - {b.endTime}</strong>
                        </span>
                        <span>
                          Plate: <strong style={{ fontFamily: 'var(--font-mono)' }}>{b.vehiclePlate}</strong>
                        </span>
                        <span>
                          Total: <strong>₹{b.totalAmount.toFixed(0)}</strong>
                        </span>
                      </div>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
                      {b.status === 'active' && (
                        <button
                          onClick={() => handleExtendBooking(b.id)}
                          className="btn-secondary"
                          style={{ padding: '8px 12px', fontSize: '0.82rem', color: '#059669', borderColor: '#A7F3D0' }}
                          title="Extend reservation by 1 hour"
                        >
                          <Clock size={14} />
                          <span>+1 hr</span>
                        </button>
                      )}
                      <button
                        onClick={() => setSelectedPass(b)}
                        className="btn-secondary"
                        style={{ padding: '8px 14px', fontSize: '0.85rem' }}
                      >
                        <ExternalLink size={15} />
                        <span>View Pass</span>
                      </button>

                      {b.status === 'active' && (
                        cancelPromptId === b.id ? (
                          <div style={{ display: 'flex', gap: '4px' }}>
                            <button
                              onClick={() => handleCancelBooking(b.id)}
                              style={{
                                padding: '6px 10px',
                                borderRadius: '8px',
                                background: '#EF4444',
                                color: '#FFFFFF',
                                fontSize: '0.75rem',
                                fontWeight: 700,
                              }}
                            >
                              Confirm
                            </button>
                            <button
                              onClick={() => setCancelPromptId(null)}
                              style={{
                                padding: '6px 10px',
                                borderRadius: '8px',
                                background: '#F1F5F9',
                                color: '#475569',
                                fontSize: '0.75rem',
                              }}
                            >
                              No
                            </button>
                          </div>
                        ) : (
                          <button
                            onClick={() => setCancelPromptId(b.id)}
                            style={{
                              padding: '8px',
                              borderRadius: '8px',
                              color: '#94A3B8',
                              border: '1px solid #E2E8F0',
                            }}
                            title="Cancel reservation & release slot"
                          >
                            <Trash2 size={16} />
                          </button>
                        )
                      )}
                    </div>
                    {extendFeedback && extendFeedback.id === b.id && (
                      <div
                        style={{
                          width: '100%',
                          padding: '6px 12px',
                          borderRadius: '8px',
                          fontSize: '0.8rem',
                          fontWeight: 600,
                          background: extendFeedback.ok ? '#ECFDF5' : '#FEF2F2',
                          color: extendFeedback.ok ? '#065F46' : '#DC2626',
                        }}
                      >
                        {extendFeedback.msg}
                      </div>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
};
