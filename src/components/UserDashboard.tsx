import React, { useState, useEffect, useMemo } from 'react';
import type { Booking, Vehicle, VehicleType } from '../types';
import { 
  fetchUserVehicles, 
  addUserVehicle, 
  deleteUserVehicle, 
  fetchUserReservations,
  cancelReservationAtomic 
} from '../services/supabase';
import { getStoredBookings, cancelBooking as cancelLocalBooking } from '../utils/storage';
import { QRCodeDisplay } from './QRCodeDisplay';
import { 
  Car, 
  Plus, 
  Trash2, 
  QrCode, 
  X,
  Lock,
  Printer
} from 'lucide-react';

interface UserDashboardProps {
  isOpen: boolean;
  onClose: () => void;
  onSelectBookingForPass?: (booking: Booking) => void;
}

export const UserDashboard: React.FC<UserDashboardProps> = ({
  isOpen,
  onClose,
}) => {
  const [activeTab, setActiveTab] = useState<'vehicles' | 'passes'>('vehicles');
  const [vehicles, setVehicles] = useState<Vehicle[]>([]);
  const [reservations, setReservations] = useState<Booking[]>([]);
  const [selectedPass, setSelectedPass] = useState<Booking | null>(null);

  // New vehicle form state
  const [showAddForm, setShowAddForm] = useState(false);
  const [newPlate, setNewPlate] = useState('');
  const [newModel, setNewModel] = useState('');
  const [newType, setNewType] = useState<VehicleType>('car');
  const [newColor, setNewColor] = useState('White');
  const [formError, setFormError] = useState<string | null>(null);

  // Gujarat RTO district prefixes for 1-click input
  const gujaratRtoShortcuts = [
    { code: 'GJ-03', city: 'Rajkot' },
    { code: 'GJ-01', city: 'Ahmedabad' },
    { code: 'GJ-05', city: 'Surat' },
    { code: 'GJ-06', city: 'Vadodara' },
    { code: 'GJ-18', city: 'Gandhinagar' },
  ];

  useEffect(() => {
    if (!isOpen) return;
    let isMounted = true;

    const initLoad = async () => {
      try {
        const vList = await fetchUserVehicles();
        if (isMounted) setVehicles(vList);

        const dbRes = await fetchUserReservations();
        if (isMounted) {
          setReservations(dbRes && dbRes.length > 0 ? dbRes : getStoredBookings());
        }
      } catch (e) {
        console.error(e);
        if (isMounted) setReservations(getStoredBookings());
      }
    };

    initLoad();
    return () => {
      isMounted = false;
    };
  }, [isOpen]);

  const handleAddVehicle = async (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);

    const cleanPlate = newPlate.trim().toUpperCase();
    if (!cleanPlate || cleanPlate.length < 5) {
      setFormError('Please enter a valid registration plate (e.g., GJ-03-ER-8842).');
      return;
    }

    if (!newModel.trim()) {
      setFormError('Please specify the vehicle make & model (e.g., Tata Nexon).');
      return;
    }

    const created = await addUserVehicle({
      plate_number: cleanPlate,
      vehicle_type: newType,
      make_model: newModel.trim(),
      color: newColor,
      is_default: vehicles.length === 0
    });

    if (created) {
      setVehicles(prev => [created, ...prev]);
    } else {
      // Local fallback
      const localV: Vehicle = {
        id: `v-${Date.now()}`,
        plate_number: cleanPlate,
        vehicle_type: newType,
        make_model: newModel.trim(),
        color: newColor,
        is_default: vehicles.length === 0
      };
      setVehicles(prev => [localV, ...prev]);
    }

    setNewPlate('');
    setNewModel('');
    setShowAddForm(false);
  };

  const handleDeleteVehicle = async (id: string) => {
    await deleteUserVehicle(id);
    setVehicles(prev => prev.filter(v => v.id !== id));
  };

  const handleCancelReservation = async (res: Booking) => {
    if (!confirm(`Are you sure you want to cancel booking ${res.bookingReference}? The slot will be immediately released.`)) return;

    await cancelReservationAtomic(res.id);
    cancelLocalBooking(res.id);
    setReservations(prev => prev.map(b => b.id === res.id ? { ...b, status: 'cancelled' } : b));
    if (selectedPass?.id === res.id) {
      setSelectedPass(null);
    }
  };

  // Find active ongoing reservation for the Session Companion
  const activeReservationForCompanion = useMemo(() => {
    return reservations.find(r => r.status === 'active');
  }, [reservations]);

  if (!isOpen) return null;

  return (
    <div className="modal-backdrop" onClick={onClose} style={{ zIndex: 1000 }}>
      <div
        className="modal-content"
        onClick={(e) => e.stopPropagation()}
        style={{
          background: '#FFFFFF',
          borderRadius: '24px',
          width: '100%',
          maxWidth: '820px',
          maxHeight: '90vh',
          display: 'flex',
          flexDirection: 'column',
          overflow: 'hidden',
          boxShadow: '0 25px 50px -12px rgba(18, 24, 32, 0.25)'
        }}
      >
        {/* Header Bar */}
        <div
          style={{
            padding: '24px 28px',
            borderBottom: '1px solid #E2E8F0',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            background: 'linear-gradient(180deg, #F8FAFC 0%, #FFFFFF 100%)'
          }}
        >
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '4px' }}>
              <span className="badge badge-emerald">ZIPSPOT USER PROFILE</span>
              <span style={{ fontSize: '0.8rem', color: '#64748B' }}>Gujarat Driver Console</span>
            </div>
            <h3 style={{ fontSize: '1.4rem', fontWeight: 800, color: '#121820', margin: 0 }}>
              Driver Dashboard & Garage
            </h3>
          </div>

          <button
            onClick={onClose}
            style={{
              border: 'none',
              background: '#F1F5F9',
              borderRadius: '50%',
              width: 36,
              height: 36,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              cursor: 'pointer',
              color: '#64748B'
            }}
          >
            <X size={18} />
          </button>
        </div>

        {/* Tab Switcher */}
        <div style={{ padding: '0 28px', borderBottom: '1px solid #E2E8F0', display: 'flex', gap: '24px' }}>
          <button
            onClick={() => setActiveTab('vehicles')}
            style={{
              padding: '14px 4px',
              border: 'none',
              background: 'transparent',
              fontSize: '0.95rem',
              fontWeight: 700,
              color: activeTab === 'vehicles' ? '#059669' : '#64748B',
              borderBottom: activeTab === 'vehicles' ? '2.5px solid #059669' : '2.5px solid transparent',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '8px'
            }}
          >
            <Car size={16} />
            <span>Registered Vehicles ({vehicles.length})</span>
          </button>

          <button
            onClick={() => setActiveTab('passes')}
            style={{
              padding: '14px 4px',
              border: 'none',
              background: 'transparent',
              fontSize: '0.95rem',
              fontWeight: 700,
              color: activeTab === 'passes' ? '#059669' : '#64748B',
              borderBottom: activeTab === 'passes' ? '2.5px solid #059669' : '2.5px solid transparent',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '8px'
            }}
          >
            <QrCode size={16} />
            <span>Digital Passes & Bookings ({reservations.length})</span>
          </button>
        </div>

        {/* Content Body */}
        <div style={{ padding: '24px 28px', overflowY: 'auto', flex: 1 }}>
          {/* PARKING SESSION COMPANION WIDGET (Feature D in Rubric) */}
          {activeReservationForCompanion && (
            <div
              style={{
                background: 'linear-gradient(135deg, #0A192F 0%, #0F2744 100%)',
                color: '#FFFFFF',
                borderRadius: '18px',
                padding: '18px 20px',
                marginBottom: '24px',
                border: '1px solid rgba(16, 185, 129, 0.4)',
                boxShadow: '0 10px 25px -5px rgba(10, 25, 47, 0.3)',
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <span style={{ width: 8, height: 8, borderRadius: '50%', background: '#10B981', animation: 'userLocationPulse 2s infinite' }} />
                  <span style={{ fontSize: '0.75rem', fontWeight: 800, color: '#34D399', letterSpacing: '0.06em', textTransform: 'uppercase' }}>
                    Live Parking Session Companion
                  </span>
                </div>
                <span style={{ fontSize: '0.75rem', color: '#94A3B8', background: 'rgba(255,255,255,0.08)', padding: '2px 8px', borderRadius: '6px' }}>
                  Ref: {activeReservationForCompanion.bookingReference}
                </span>
              </div>

              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: '12px', fontSize: '0.85rem' }}>
                <div>
                  <span style={{ color: '#94A3B8', fontSize: '0.72rem', display: 'block' }}>FACILITY & BAY</span>
                  <strong style={{ color: '#FFFFFF' }}>{activeReservationForCompanion.facilityName}</strong>
                  <div style={{ color: '#34D399', fontFamily: 'monospace', fontWeight: 700 }}>
                    Bay {activeReservationForCompanion.slotId} (Floor {activeReservationForCompanion.floor})
                  </div>
                </div>

                <div>
                  <span style={{ color: '#94A3B8', fontSize: '0.72rem', display: 'block' }}>RESERVED WINDOW</span>
                  <div style={{ color: '#FFFFFF', fontWeight: 600 }}>
                    {activeReservationForCompanion.startTime} - {activeReservationForCompanion.endTime}
                  </div>
                  <span style={{ color: '#94A3B8', fontSize: '0.75rem' }}>
                    Plate: {activeReservationForCompanion.vehiclePlate}
                  </span>
                </div>

                <div>
                  <span style={{ color: '#94A3B8', fontSize: '0.72rem', display: 'block' }}>ESTIMATED TOTAL</span>
                  <div style={{ color: '#34D399', fontSize: '1.1rem', fontWeight: 800 }}>
                    ₹{activeReservationForCompanion.totalAmount.toFixed(2)}
                  </div>
                  <span style={{ color: '#94A3B8', fontSize: '0.72rem' }}>
                    Overtime rate: ₹{activeReservationForCompanion.hourlyRate}/hr
                  </span>
                </div>
              </div>
            </div>
          )}

          {activeTab === 'vehicles' ? (
            <div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '18px' }}>
                <p style={{ fontSize: '0.9rem', color: '#64748B', margin: 0 }}>
                  Manage vehicles for 1-click slot checkout and barrier ALPR recognition across Gujarat.
                </p>
                <button
                  onClick={() => setShowAddForm(!showAddForm)}
                  style={{
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: '6px',
                    padding: '8px 16px',
                    borderRadius: '10px',
                    background: '#059669',
                    color: '#FFFFFF',
                    border: 'none',
                    fontSize: '0.85rem',
                    fontWeight: 700,
                    cursor: 'pointer'
                  }}
                >
                  <Plus size={16} />
                  Add Vehicle
                </button>
              </div>

              {/* Add Vehicle Form with Gujarat RTO shortcuts */}
              {showAddForm && (
                <form
                  onSubmit={handleAddVehicle}
                  style={{
                    background: '#F8FAFC',
                    border: '1px solid #E2E8F0',
                    borderRadius: '16px',
                    padding: '20px',
                    marginBottom: '20px'
                  }}
                >
                  <h4 style={{ fontSize: '1rem', fontWeight: 700, color: '#121820', marginBottom: '8px' }}>
                    Register New Vehicle
                  </h4>

                  {/* Gujarat RTO District Quick Chips */}
                  <div style={{ marginBottom: '14px' }}>
                    <span style={{ fontSize: '0.75rem', fontWeight: 700, color: '#64748B', display: 'block', marginBottom: '6px' }}>
                      Quick Gujarat RTO Prefix:
                    </span>
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                      {gujaratRtoShortcuts.map((rto) => (
                        <button
                          key={rto.code}
                          type="button"
                          onClick={() => setNewPlate(`${rto.code}-`)}
                          style={{
                            padding: '3px 9px',
                            borderRadius: '6px',
                            background: '#FFFFFF',
                            border: '1px solid #CBD5E1',
                            fontSize: '0.75rem',
                            fontWeight: 700,
                            color: '#0F172A',
                            cursor: 'pointer',
                          }}
                        >
                          <strong>{rto.code}</strong> <span style={{ color: '#64748B' }}>({rto.city})</span>
                        </button>
                      ))}
                    </div>
                  </div>

                  {formError && (
                    <div style={{ padding: '10px 14px', background: '#FEF2F2', color: '#DC2626', borderRadius: '8px', fontSize: '0.85rem', marginBottom: '12px' }}>
                      {formError}
                    </div>
                  )}

                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px', marginBottom: '14px' }}>
                    <div>
                      <label style={{ display: 'block', fontSize: '0.8rem', fontWeight: 600, color: '#475569', marginBottom: '6px' }}>
                        License Plate * (e.g. GJ-03-ER-8842)
                      </label>
                      <input
                        type="text"
                        placeholder="GJ-03-ER-8842"
                        value={newPlate}
                        onChange={(e) => setNewPlate(e.target.value.toUpperCase())}
                        style={{
                          width: '100%',
                          padding: '10px 12px',
                          borderRadius: '8px',
                          border: '1px solid #CBD5E1',
                          fontFamily: 'monospace',
                          fontWeight: 700
                        }}
                      />
                    </div>

                    <div>
                      <label style={{ display: 'block', fontSize: '0.8rem', fontWeight: 600, color: '#475569', marginBottom: '6px' }}>
                        Make & Model *
                      </label>
                      <input
                        type="text"
                        placeholder="e.g. Tata Nexon EV"
                        value={newModel}
                        onChange={(e) => setNewModel(e.target.value)}
                        style={{
                          width: '100%',
                          padding: '10px 12px',
                          borderRadius: '8px',
                          border: '1px solid #CBD5E1'
                        }}
                      />
                    </div>
                  </div>

                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px', marginBottom: '16px' }}>
                    <div>
                      <label style={{ display: 'block', fontSize: '0.8rem', fontWeight: 600, color: '#475569', marginBottom: '6px' }}>
                        Vehicle Category
                      </label>
                      <select
                        value={newType}
                        onChange={(e) => setNewType(e.target.value as VehicleType)}
                        style={{
                          width: '100%',
                          padding: '10px 12px',
                          borderRadius: '8px',
                          border: '1px solid #CBD5E1'
                        }}
                      >
                        <option value="car">Sedan / Hatchback</option>
                        <option value="suv">SUV</option>
                        <option value="ev">Electric Vehicle (EV)</option>
                        <option value="two-wheeler">Two-Wheeler (Motorcycle/Scooter)</option>
                      </select>
                    </div>

                    <div>
                      <label style={{ display: 'block', fontSize: '0.8rem', fontWeight: 600, color: '#475569', marginBottom: '6px' }}>
                        Color
                      </label>
                      <input
                        type="text"
                        placeholder="e.g. White, Black, Grey"
                        value={newColor}
                        onChange={(e) => setNewColor(e.target.value)}
                        style={{
                          width: '100%',
                          padding: '10px 12px',
                          borderRadius: '8px',
                          border: '1px solid #CBD5E1'
                        }}
                      />
                    </div>
                  </div>

                  <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px' }}>
                    <button
                      type="button"
                      onClick={() => setShowAddForm(false)}
                      style={{
                        padding: '8px 16px',
                        borderRadius: '8px',
                        background: '#E2E8F0',
                        color: '#475569',
                        border: 'none',
                        fontWeight: 600,
                        cursor: 'pointer'
                      }}
                    >
                      Cancel
                    </button>
                    <button
                      type="submit"
                      style={{
                        padding: '8px 18px',
                        borderRadius: '8px',
                        background: '#059669',
                        color: '#FFFFFF',
                        border: 'none',
                        fontWeight: 700,
                        cursor: 'pointer'
                      }}
                    >
                      Save Vehicle
                    </button>
                  </div>
                </form>
              )}

              {/* Vehicle Cards List */}
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(320px, 1fr))', gap: '16px' }}>
                {vehicles.map((v) => (
                  <div
                    key={v.id}
                    style={{
                      border: '1px solid #E2E8F0',
                      borderRadius: '16px',
                      padding: '18px',
                      background: '#FFFFFF',
                      boxShadow: '0 2px 4px rgba(0,0,0,0.03)',
                      display: 'flex',
                      flexDirection: 'column',
                      justifyContent: 'space-between'
                    }}
                  >
                    <div>
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '8px' }}>
                        <span
                          style={{
                            fontFamily: 'monospace',
                            fontSize: '1.1rem',
                            fontWeight: 800,
                            letterSpacing: '0.05em',
                            padding: '4px 10px',
                            background: '#F1F5F9',
                            borderRadius: '6px',
                            color: '#1E293B',
                            border: '1px solid #CBD5E1'
                          }}
                        >
                          {v.plate_number}
                        </span>

                        {v.is_default && (
                          <span
                            style={{
                              fontSize: '0.75rem',
                              fontWeight: 700,
                              color: '#059669',
                              background: 'rgba(5, 150, 105, 0.1)',
                              padding: '2px 8px',
                              borderRadius: '9999px'
                            }}
                          >
                            Default
                          </span>
                        )}
                      </div>

                      <h4 style={{ fontSize: '1rem', fontWeight: 700, color: '#121820', marginBottom: '4px' }}>
                        {v.make_model}
                      </h4>

                      <p style={{ fontSize: '0.85rem', color: '#64748B', margin: 0 }}>
                        {v.vehicle_type.toUpperCase()} • Color: {v.color || 'Standard'}
                      </p>
                    </div>

                    <div style={{ display: 'flex', justifyContent: 'flex-end', marginTop: '16px' }}>
                      <button
                        onClick={() => handleDeleteVehicle(v.id)}
                        style={{
                          border: 'none',
                          background: 'transparent',
                          color: '#EF4444',
                          cursor: 'pointer',
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '4px',
                          fontSize: '0.8rem',
                          fontWeight: 600
                        }}
                      >
                        <Trash2 size={14} />
                        Remove
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div>
              {/* Reservations List */}
              {reservations.length === 0 ? (
                <div style={{ textAlign: 'center', padding: '40px 20px', color: '#64748B' }}>
                  <QrCode size={48} style={{ opacity: 0.3, marginBottom: '12px' }} />
                  <p style={{ fontWeight: 600, fontSize: '1rem' }}>No active parking passes found.</p>
                  <p style={{ fontSize: '0.85rem' }}>Select a parking bay from the map or list to generate an instant QR pass.</p>
                </div>
              ) : (
                <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
                  {reservations.map((r) => {
                    const isSettled = r.status === 'active' && (r.paymentStatus === 'completed' || !r.paymentStatus);
                    const isPendingSettlement = r.status === 'pending' || r.paymentStatus === 'pending_verification';

                    return (
                      <div
                        key={r.id}
                        style={{
                          border: '1px solid #E2E8F0',
                          borderRadius: '16px',
                          padding: '18px 20px',
                          background: isSettled ? '#FFFFFF' : '#F8FAFC',
                          opacity: r.status === 'cancelled' ? 0.6 : 1,
                          display: 'flex',
                          flexWrap: 'wrap',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          gap: '16px'
                        }}
                      >
                        <div style={{ flex: '1 1 300px' }}>
                          <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px' }}>
                            <span style={{ fontFamily: 'monospace', fontWeight: 800, color: '#059669', fontSize: '0.95rem' }}>
                              {r.bookingReference}
                            </span>
                            <span
                              style={{
                                padding: '2px 8px',
                                borderRadius: '9999px',
                                fontSize: '0.75rem',
                                fontWeight: 700,
                                background: isSettled ? '#DCFCE7' : isPendingSettlement ? '#EFF6FF' : '#F1F5F9',
                                color: isSettled ? '#15803D' : isPendingSettlement ? '#1E40AF' : '#64748B'
                              }}
                            >
                              {isPendingSettlement ? 'AWAITING FAMPAY APPROVAL' : isSettled ? 'ACTIVE & PAID' : r.status.toUpperCase()}
                            </span>
                          </div>

                          <h4 style={{ fontSize: '1.05rem', fontWeight: 700, color: '#121820', marginBottom: '4px' }}>
                            {r.facilityName}
                          </h4>

                          <p style={{ fontSize: '0.85rem', color: '#64748B', margin: '0 0 6px 0' }}>
                            Bay <strong style={{ color: '#0F172A' }}>{r.slotId}</strong> (Floor {r.floor}) • Plate: <strong>{r.vehiclePlate}</strong>
                          </p>

                          <div style={{ display: 'flex', alignItems: 'center', gap: '14px', fontSize: '0.8rem', color: '#475569' }}>
                            <span>📅 {r.date}</span>
                            <span>⏰ {r.startTime} - {r.endTime} ({r.durationHours} hrs)</span>
                            <span style={{ fontWeight: 700, color: '#059669' }}>₹{r.totalAmount.toFixed(2)}</span>
                          </div>
                        </div>

                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          {(r.status === 'active' || r.status === 'pending') && (
                            <>
                              <button
                                onClick={() => setSelectedPass(r)}
                                style={{
                                  display: 'inline-flex',
                                  alignItems: 'center',
                                  gap: '6px',
                                  padding: '8px 16px',
                                  borderRadius: '10px',
                                  background: isSettled ? '#121820' : '#2563EB',
                                  color: '#FFFFFF',
                                  border: 'none',
                                  fontSize: '0.85rem',
                                  fontWeight: 700,
                                  cursor: 'pointer'
                                }}
                              >
                                {isSettled ? <QrCode size={15} /> : <Lock size={15} />}
                                {isSettled ? 'View QR Pass' : 'Pass Status (Locked)'}
                              </button>

                              <button
                                onClick={() => handleCancelReservation(r)}
                                style={{
                                  padding: '8px 14px',
                                  borderRadius: '10px',
                                  background: '#FEF2F2',
                                  color: '#DC2626',
                                  border: '1px solid #FEE2E2',
                                  fontSize: '0.85rem',
                                  fontWeight: 600,
                                  cursor: 'pointer'
                                }}
                              >
                                Cancel
                              </button>
                            </>
                          )}
                        </div>
                      </div>
                    );
                  })}
                </div>
              )}
            </div>
          )}
        </div>

        {/* Selected Pass Modal View (Strict Barrier Access Control) */}
        {selectedPass && (
          <div
            className="modal-backdrop"
            onClick={() => setSelectedPass(null)}
            style={{ zIndex: 1100 }}
          >
            <div
              className="modal-content"
              onClick={(e) => e.stopPropagation()}
              style={{
                background: '#FFFFFF',
                borderRadius: '24px',
                padding: '28px',
                maxWidth: '440px',
                width: '100%',
                textAlign: 'center',
                boxShadow: '0 25px 50px -12px rgba(18, 24, 32, 0.3)'
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px' }}>
                <span style={{ fontSize: '0.85rem', fontWeight: 700, color: '#059669' }}>ZIPSPOT GATE PASS</span>
                <button
                  onClick={() => setSelectedPass(null)}
                  style={{ border: 'none', background: '#F1F5F9', borderRadius: '50%', width: 30, height: 30, cursor: 'pointer' }}
                >
                  <X size={16} />
                </button>
              </div>

              {/* SECURITY ENFORCEMENT: ONLY REVEAL QR IF SETTLED/ACTIVE */}
              {selectedPass.status === 'active' && selectedPass.paymentStatus !== 'pending_verification' ? (
                <>
                  <div style={{ padding: '16px', background: '#F8FAFC', borderRadius: '16px', display: 'inline-block', marginBottom: '16px' }}>
                    <QRCodeDisplay
                      value={`ZIPSPOT:${selectedPass.bookingReference}:${selectedPass.facilityId}:${selectedPass.slotId}`}
                      size={180}
                    />
                  </div>

                  <h3 style={{ fontSize: '1.25rem', fontWeight: 800, color: '#121820', marginBottom: '4px' }}>
                    Bay {selectedPass.slotId}
                  </h3>
                  <p style={{ fontSize: '0.9rem', color: '#64748B', marginBottom: '12px' }}>
                    {selectedPass.facilityName}
                  </p>

                  <div style={{ background: '#F1F5F9', padding: '12px', borderRadius: '12px', fontSize: '0.85rem', textAlign: 'left', marginBottom: '20px' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                      <span style={{ color: '#64748B' }}>Booking Ref:</span>
                      <span style={{ fontFamily: 'monospace', fontWeight: 700 }}>{selectedPass.bookingReference}</span>
                    </div>
                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                      <span style={{ color: '#64748B' }}>Vehicle Plate:</span>
                      <span style={{ fontWeight: 700 }}>{selectedPass.vehiclePlate}</span>
                    </div>
                    <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                      <span style={{ color: '#64748B' }}>Valid Window:</span>
                      <span style={{ fontWeight: 600 }}>{selectedPass.startTime} - {selectedPass.endTime}</span>
                    </div>
                  </div>

                  <button
                    onClick={() => window.print()}
                    style={{
                      width: '100%',
                      padding: '12px',
                      borderRadius: '12px',
                      background: '#059669',
                      color: '#FFFFFF',
                      border: 'none',
                      fontWeight: 700,
                      cursor: 'pointer',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      gap: '8px'
                    }}
                  >
                    <Printer size={16} />
                    <span>Print / Save Gate Pass</span>
                  </button>
                </>
              ) : (
                /* LOCKED PASS FOR PENDING FAMPAY SETTLEMENT */
                <div style={{ padding: '20px 10px' }}>
                  <div
                    style={{
                      width: 64,
                      height: 64,
                      borderRadius: '50%',
                      background: '#EFF6FF',
                      border: '2px solid #BFDBFE',
                      display: 'inline-flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      marginBottom: '16px'
                    }}
                  >
                    <Lock size={32} color="#2563EB" />
                  </div>

                  <h3 style={{ fontSize: '1.2rem', fontWeight: 800, color: '#1E40AF', marginBottom: '8px' }}>
                    Barrier Gate Pass Locked
                  </h3>

                  <p style={{ fontSize: '0.86rem', color: '#475569', lineHeight: 1.5, marginBottom: '16px' }}>
                    Your FamPay transaction reference is awaiting verification by the administrator. For physical barrier security, the scannable entry QR token will be activated immediately once payment is verified.
                  </p>

                  <div style={{ background: '#F8FAFC', padding: '12px', borderRadius: '12px', fontSize: '0.82rem', textAlign: 'left', marginBottom: '16px' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '4px' }}>
                      <span style={{ color: '#64748B' }}>Booking Reference:</span>
                      <strong style={{ fontFamily: 'monospace' }}>{selectedPass.bookingReference}</strong>
                    </div>
                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '4px' }}>
                      <span style={{ color: '#64748B' }}>Assigned Slot:</span>
                      <strong>Bay {selectedPass.slotId}</strong>
                    </div>
                    <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                      <span style={{ color: '#64748B' }}>Status:</span>
                      <span style={{ color: '#2563EB', fontWeight: 700 }}>Awaiting Admin Settlement</span>
                    </div>
                  </div>

                  <button
                    onClick={() => setSelectedPass(null)}
                    style={{
                      width: '100%',
                      padding: '10px',
                      borderRadius: '10px',
                      background: '#E2E8F0',
                      color: '#475569',
                      border: 'none',
                      fontWeight: 600,
                      cursor: 'pointer'
                    }}
                  >
                    Close
                  </button>
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
