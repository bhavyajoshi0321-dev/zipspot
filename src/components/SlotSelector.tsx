import React, { useState, useMemo, useEffect } from 'react';
import type { ParkingFacility, ParkingSlot, SlotStatus, SlotType, VehicleType } from '../types';
import {
  fetchSlotsFromSupabase,
  fetchFacilityBookedSlotsFromSupabase,
  subscribeToSlotUpdates,
} from '../services/supabase';
import { 
  Car, 
  Zap, 
  Accessibility, 
  Bike, 
  Check, 
  Lock, 
  AlertTriangle, 
  ArrowRight, 
  Info, 
  Layers, 
  Sparkles,
  MoveHorizontal
} from 'lucide-react';

interface SlotSelectorProps {
  facility: ParkingFacility;
  durationHours: number;
  initialVehicleType: VehicleType;
  onSlotSelected: (slot: ParkingSlot) => void;
  onClose?: () => void;
  bookedSlotIds?: string[];
  bookingDate?: string;
  startTime?: string;
  endTime?: string;
}

export const SlotSelector: React.FC<SlotSelectorProps> = ({
  facility,
  durationHours,
  initialVehicleType,
  onSlotSelected,
  bookedSlotIds = [],
  bookingDate,
  startTime,
  endTime,
}) => {
  const [activeFloor, setActiveFloor] = useState<number>(1);
  const [selectedSlotId, setSelectedSlotId] = useState<string | null>(null);
  const [prevFacilityId, setPrevFacilityId] = useState(facility.id);
  const [liveSlots, setLiveSlots] = useState<ParkingSlot[] | null>(null);
  const [remoteBookedIds, setRemoteBookedIds] = useState<string[]>([]);
  const [isRealtimeSynced, setIsRealtimeSynced] = useState(false);
  const [typeFilter, setTypeFilter] = useState<SlotType | 'all'>(
    initialVehicleType === 'ev' ? 'ev' : initialVehicleType === 'two-wheeler' ? 'two-wheeler' : 'all'
  );

  // Synchronize state when facility prop changes during render
  if (facility.id !== prevFacilityId) {
    setPrevFacilityId(facility.id);
    setSelectedSlotId(null);
    setActiveFloor(1);
    setLiveSlots(null);
    setRemoteBookedIds([]);
    setIsRealtimeSynced(false);
  }

  // Fetch live Supabase slots & overlapping remote reservations + subscribe to Realtime updates
  useEffect(() => {
    let isMounted = true;
    const syncLiveInventory = async () => {
      try {
        const [slotsData, remoteBooked] = await Promise.all([
          fetchSlotsFromSupabase(facility.id),
          bookingDate && startTime && endTime
            ? fetchFacilityBookedSlotsFromSupabase(facility.id, bookingDate, startTime, endTime)
            : Promise.resolve([]),
        ]);
        if (!isMounted) return;
        if (slotsData && slotsData.length > 0) {
          setLiveSlots(slotsData);
          setIsRealtimeSynced(true);
        }
        setRemoteBookedIds(remoteBooked);
      } catch {
        // Keep initial facility.slots fallback
      }
    };

    syncLiveInventory();

    const unsubscribe = subscribeToSlotUpdates(facility.id, (payload) => {
      const updated = payload?.new;
      if (!isMounted || !updated?.slot_code) return;
      setLiveSlots((prev) => {
        const base = prev ?? facility.slots;
        return base.map((slot) =>
          slot.id === updated.slot_code
            ? {
                ...slot,
                status: (updated.status as SlotStatus) || slot.status,
                rateMultiplier: Number(updated.rate_multiplier) || slot.rateMultiplier,
              }
            : slot
        );
      });
      setIsRealtimeSynced(true);
    });

    return () => {
      isMounted = false;
      unsubscribe();
    };
  }, [facility.id, facility.slots, bookingDate, startTime, endTime]);

  const mergedBookedSlotIds = useMemo(
    () => Array.from(new Set([...bookedSlotIds, ...remoteBookedIds])),
    [bookedSlotIds, remoteBookedIds]
  );

  const activeSlotsSource = liveSlots ?? facility.slots;

  // Derive effective selection (if selected bay became booked, treat as null)
  const effectiveSelectedSlotId = (selectedSlotId && !mergedBookedSlotIds.includes(selectedSlotId))
    ? selectedSlotId
    : null;

  // Compute floor slots with dynamic booked override
  const floorSlots = useMemo(() => {
    return activeSlotsSource.filter((s) => s.floor === activeFloor).map((slot) => {
      if (mergedBookedSlotIds.includes(slot.id)) {
        return { ...slot, status: 'reserved' as SlotStatus };
      }
      return slot;
    });
  }, [activeSlotsSource, activeFloor, mergedBookedSlotIds]);

  const selectedSlot = useMemo(() => {
    const slot = activeSlotsSource.find((s) => s.id === effectiveSelectedSlotId);
    if (!slot || slot.floor !== activeFloor) return null;
    return slot;
  }, [activeSlotsSource, effectiveSelectedSlotId, activeFloor]);

  // Status counts for legend
  const stats = useMemo(() => {
    return {
      available: floorSlots.filter((s) => s.status === 'available').length,
      occupied: floorSlots.filter((s) => s.status === 'occupied').length,
      reserved: floorSlots.filter((s) => s.status === 'reserved').length,
      maintenance: floorSlots.filter((s) => s.status === 'maintenance').length,
    };
  }, [floorSlots]);

  // Group slots into visually distinct zones for the floor plan
  const carAndEvSlots = floorSlots.filter((s) => s.type !== 'two-wheeler');
  const bikeSlots = floorSlots.filter((s) => s.type === 'two-wheeler');

  // Split car slots into two realistic rows facing the central driveway
  const rowA = carAndEvSlots.slice(0, Math.ceil(carAndEvSlots.length / 2));
  const rowB = carAndEvSlots.slice(Math.ceil(carAndEvSlots.length / 2));

  // Safe pricing calculation
  const safeDuration = Math.max(0.5, isNaN(durationHours) || durationHours <= 0 ? 1 : durationHours);
  const estimatedCost = useMemo(() => {
    if (!selectedSlot) return facility.hourlyRate * safeDuration;
    return facility.hourlyRate * (selectedSlot.rateMultiplier || 1.0) * safeDuration;
  }, [selectedSlot, facility.hourlyRate, safeDuration]);

  const getSlotIcon = (type: SlotType) => {
    switch (type) {
      case 'ev':
        return <Zap size={13} color="#10B981" />;
      case 'accessible':
        return <Accessibility size={13} color="#3B82F6" />;
      case 'two-wheeler':
        return <Bike size={13} color="#F59E0B" />;
      default:
        return <Car size={13} color="#94A3B8" />;
    }
  };

  const handleSelectSlot = (slot: ParkingSlot) => {
    if (slot.status !== 'available') return;
    setSelectedSlotId(slot.id);
  };

  return (
    <div className="surface-panel" style={{ background: '#ffffff', borderRadius: '20px', overflow: 'hidden', boxShadow: '0 4px 20px rgba(15, 23, 42, 0.08)', border: '1px solid #E2E8F0' }}>
      {/* Header bar */}
      <div
        style={{
          padding: '20px 24px',
          borderBottom: '1px solid #E2E8F0',
          display: 'flex',
          flexWrap: 'wrap',
          justifyContent: 'space-between',
          alignItems: 'center',
          gap: '16px',
          background: 'linear-gradient(180deg, #F8FAFC 0%, #FFFFFF 100%)',
        }}
      >
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '4px' }}>
            <span className="badge badge-emerald">
              <Sparkles size={12} /> {isRealtimeSynced ? 'Live PostgreSQL Floor Sync' : 'Interactive Floor Plan'}
            </span>
            <span style={{ fontSize: '0.85rem', color: '#64748B' }}>
              {facility.address}
            </span>
          </div>
          <h2 style={{ fontSize: '1.4rem', color: '#0A192F', margin: 0 }}>
            {facility.name} — Bay Selection
          </h2>
        </div>

        {/* Floor Level Selector */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <span style={{ fontSize: '0.85rem', fontWeight: 600, color: '#475569', display: 'flex', alignItems: 'center', gap: '4px' }}>
            <Layers size={15} /> Floor:
          </span>
          <div style={{ background: '#F1F5F9', padding: '4px', borderRadius: '12px', display: 'flex', gap: '4px' }}>
            {facility.floors.map((floorNum) => (
              <button
                key={floorNum}
                onClick={() => {
                  setActiveFloor(floorNum);
                  setSelectedSlotId(null);
                }}
                style={{
                  padding: '6px 14px',
                  borderRadius: '8px',
                  fontSize: '0.85rem',
                  fontWeight: 700,
                  transition: 'all 0.2s',
                  background: activeFloor === floorNum ? '#0F172A' : 'transparent',
                  color: activeFloor === floorNum ? '#FFFFFF' : '#475569',
                  boxShadow: activeFloor === floorNum ? '0 2px 6px rgba(0,0,0,0.15)' : 'none',
                }}
              >
                Level {floorNum} {floorNum === 1 ? '(Ground & EV)' : '(Upper Deck)'}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* Filter Tabs & Legend */}
      <div
        style={{
          padding: '12px 24px',
          background: '#F8FAFC',
          borderBottom: '1px solid #E2E8F0',
          display: 'flex',
          flexWrap: 'wrap',
          justifyContent: 'space-between',
          alignItems: 'center',
          gap: '12px',
        }}
      >
        {/* Category Filter */}
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
          <button
            onClick={() => setTypeFilter('all')}
            style={{
              padding: '6px 12px',
              borderRadius: '20px',
              fontSize: '0.8rem',
              fontWeight: 600,
              background: typeFilter === 'all' ? '#0F172A' : '#FFFFFF',
              color: typeFilter === 'all' ? '#FFFFFF' : '#64748B',
              border: '1px solid ' + (typeFilter === 'all' ? '#0F172A' : '#CBD5E1'),
            }}
          >
            All Bay Types
          </button>
          <button
            onClick={() => setTypeFilter('standard')}
            style={{
              padding: '6px 12px',
              borderRadius: '20px',
              fontSize: '0.8rem',
              fontWeight: 600,
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
              background: typeFilter === 'standard' ? '#0F172A' : '#FFFFFF',
              color: typeFilter === 'standard' ? '#FFFFFF' : '#64748B',
              border: '1px solid ' + (typeFilter === 'standard' ? '#0F172A' : '#CBD5E1'),
            }}
          >
            <Car size={13} /> Car Bays
          </button>
          <button
            onClick={() => setTypeFilter('ev')}
            style={{
              padding: '6px 12px',
              borderRadius: '20px',
              fontSize: '0.8rem',
              fontWeight: 600,
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
              background: typeFilter === 'ev' ? '#059669' : '#FFFFFF',
              color: typeFilter === 'ev' ? '#FFFFFF' : '#059669',
              border: '1px solid ' + (typeFilter === 'ev' ? '#059669' : '#A7F3D0'),
            }}
          >
            <Zap size={13} /> ⚡ EV Fast Chargers
          </button>
          <button
            onClick={() => setTypeFilter('accessible')}
            style={{
              padding: '6px 12px',
              borderRadius: '20px',
              fontSize: '0.8rem',
              fontWeight: 600,
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
              background: typeFilter === 'accessible' ? '#2563EB' : '#FFFFFF',
              color: typeFilter === 'accessible' ? '#FFFFFF' : '#2563EB',
              border: '1px solid ' + (typeFilter === 'accessible' ? '#2563EB' : '#BFDBFE'),
            }}
          >
            <Accessibility size={13} /> ♿ Accessible
          </button>
          <button
            onClick={() => setTypeFilter('two-wheeler')}
            style={{
              padding: '6px 12px',
              borderRadius: '20px',
              fontSize: '0.8rem',
              fontWeight: 600,
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
              background: typeFilter === 'two-wheeler' ? '#D97706' : '#FFFFFF',
              color: typeFilter === 'two-wheeler' ? '#FFFFFF' : '#D97706',
              border: '1px solid ' + (typeFilter === 'two-wheeler' ? '#D97706' : '#FDE68A'),
            }}
          >
            <Bike size={13} /> 🏍️ Two-Wheelers
          </button>
        </div>

        {/* Legend */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '14px', fontSize: '0.8rem', flexWrap: 'wrap' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ width: 12, height: 12, borderRadius: '3px', background: '#10B981', border: '1px solid #059669' }} />
            <span style={{ color: '#0F172A', fontWeight: 600 }}>Available ({stats.available})</span>
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ width: 12, height: 12, borderRadius: '3px', background: '#334155', border: '1px solid #1E293B' }} />
            <span style={{ color: '#64748B' }}>Occupied ({stats.occupied})</span>
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ width: 12, height: 12, borderRadius: '3px', background: '#F59E0B' }} />
            <span style={{ color: '#64748B' }}>Reserved ({stats.reserved})</span>
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ width: 12, height: 12, borderRadius: '3px', background: '#EF4444' }} />
            <span style={{ color: '#64748B' }}>Offline ({stats.maintenance})</span>
          </div>
        </div>
      </div>

      {/* Mobile Scroll Indicator Tip */}
      <div
        style={{
          background: '#EFF6FF',
          padding: '6px 16px',
          fontSize: '0.75rem',
          color: '#1E40AF',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          gap: '6px',
          borderBottom: '1px solid #DBEAFE',
        }}
      >
        <MoveHorizontal size={14} />
        <span>Interactive blueprint: Click an Available bay. Scroll horizontally on smaller screens.</span>
      </div>

      {/* Architectural Parking Deck View */}
      <div style={{ padding: '24px', overflowX: 'auto', background: '#F1F5F9', WebkitOverflowScrolling: 'touch' }}>
        <div
          className="parking-deck-surface"
          style={{
            minWidth: '720px',
            borderRadius: '16px',
            padding: '24px 28px',
            position: 'relative',
            border: '2px solid #1E293B',
            boxShadow: 'inset 0 2px 8px rgba(0,0,0,0.4)',
          }}
        >
          {/* Deck Entrance & Road Signage */}
          <div
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              borderBottom: '2px dashed rgba(255,255,255,0.2)',
              paddingBottom: '12px',
              marginBottom: '20px',
              color: '#94A3B8',
              fontSize: '0.8rem',
              fontWeight: 600,
              letterSpacing: '0.05em',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <span style={{ color: '#10B981' }}>▲ ENTRY BARRIER 1</span>
              <span>• ALPR CAMERA ACTIVE</span>
              <span>• SPEED LIMIT 10 KM/H</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <span style={{ color: '#38BDF8' }}>🛗 LIFT LOBBY & ACCESSIBLE RAMP</span>
              <span style={{ color: '#A3E635' }}>⚡ EV SUBSTATION</span>
            </div>
          </div>

          {/* Row A: Top parking bays */}
          <div style={{ marginBottom: '24px' }}>
            <div style={{ fontSize: '0.75rem', color: '#64748B', fontWeight: 700, marginBottom: '8px', letterSpacing: '0.08em' }}>
              BAY ROW A — NORTH WALL
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(78px, 1fr))', gap: '10px' }}>
              {rowA.map((slot) => {
                const isSelected = selectedSlot?.id === slot.id;
                const isFilteredOut = typeFilter !== 'all' && slot.type !== typeFilter;
                const isAvailable = slot.status === 'available';

                return (
                  <button
                    key={slot.id}
                    onClick={() => handleSelectSlot(slot)}
                    disabled={!isAvailable}
                    aria-label={`Slot ${slot.id}, ${slot.type}, status ${slot.status}`}
                    style={{
                      height: '110px',
                      borderRadius: '8px',
                      padding: '8px 6px',
                      display: 'flex',
                      flexDirection: 'column',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      position: 'relative',
                      border: isSelected
                        ? '3px solid #10B981'
                        : isAvailable
                        ? '2px solid rgba(16, 185, 129, 0.6)'
                        : slot.status === 'occupied'
                        ? '1px solid #334155'
                        : slot.status === 'reserved'
                        ? '1px solid #D97706'
                        : '1px solid #EF4444',
                      background: isSelected
                        ? 'rgba(16, 185, 129, 0.25)'
                        : isAvailable
                        ? 'rgba(16, 185, 129, 0.08)'
                        : slot.status === 'occupied'
                        ? '#1E293B'
                        : slot.status === 'reserved'
                        ? 'rgba(217, 119, 6, 0.2)'
                        : 'rgba(239, 68, 68, 0.15)',
                      cursor: isAvailable ? 'pointer' : 'not-allowed',
                      opacity: isFilteredOut ? 0.35 : 1,
                      transition: 'all 0.15s ease',
                      boxShadow: isSelected ? '0 0 15px rgba(16, 185, 129, 0.6)' : 'none',
                    }}
                  >
                    {/* Top Bay Stopper / Curb */}
                    <div
                      style={{
                        width: '70%',
                        height: '4px',
                        background: '#64748B',
                        borderRadius: '2px',
                        marginBottom: '4px',
                      }}
                    />

                    {/* Slot ID */}
                    <span
                      style={{
                        fontFamily: 'var(--font-mono)',
                        fontSize: '0.85rem',
                        fontWeight: 700,
                        color: isSelected ? '#34D399' : isAvailable ? '#FFFFFF' : '#94A3B8',
                      }}
                    >
                      {slot.id}
                    </span>

                    {/* Icon or Status Silhouette */}
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      {isSelected ? (
                        <div
                          style={{
                            background: '#10B981',
                            width: 26,
                            height: 26,
                            borderRadius: '50%',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            boxShadow: '0 0 10px #10B981',
                          }}
                        >
                          <Check size={16} color="#FFFFFF" strokeWidth={3} />
                        </div>
                      ) : slot.status === 'occupied' ? (
                        <div style={{ opacity: 0.7 }}>
                          <Car size={22} color="#64748B" />
                        </div>
                      ) : slot.status === 'reserved' ? (
                        <Lock size={16} color="#F59E0B" />
                      ) : slot.status === 'maintenance' ? (
                        <AlertTriangle size={16} color="#EF4444" />
                      ) : (
                        getSlotIcon(slot.type)
                      )}
                    </div>

                    {/* Rate pill / status text */}
                    <div style={{ fontSize: '0.68rem', fontWeight: 600 }}>
                      {isSelected ? (
                        <span style={{ color: '#34D399' }}>SELECTED</span>
                      ) : isAvailable ? (
                        <span style={{ color: '#10B981' }}>
                          ₹{(facility.hourlyRate * slot.rateMultiplier).toFixed(0)}/h
                        </span>
                      ) : (
                        <span style={{ color: '#64748B', textTransform: 'capitalize' }}>
                          {slot.status}
                        </span>
                      )}
                    </div>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Central Two-Way Drive Lane */}
          <div
            style={{
              height: '70px',
              background: '#0B132B',
              margin: '12px 0 24px 0',
              borderRadius: '8px',
              borderTop: '2px solid rgba(255,255,255,0.15)',
              borderBottom: '2px solid rgba(255,255,255,0.15)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '0 24px',
              position: 'relative',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'rgba(255,255,255,0.4)', fontSize: '0.8rem', fontWeight: 700 }}>
              <span>◄ ◄ ONE-WAY CIRCLING LANE</span>
            </div>
            {/* Dashed Center Road Markings */}
            <div
              style={{
                position: 'absolute',
                top: '50%',
                left: '20px',
                right: '20px',
                borderTop: '2px dashed #E2E8F0',
                opacity: 0.3,
              }}
            />
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'rgba(255,255,255,0.4)', fontSize: '0.8rem', fontWeight: 700 }}>
              <span>EXIT RAMPS AHEAD ► ►</span>
            </div>
          </div>

          {/* Row B: Bottom parking bays */}
          <div>
            <div style={{ fontSize: '0.75rem', color: '#64748B', fontWeight: 700, marginBottom: '8px', letterSpacing: '0.08em' }}>
              BAY ROW B — SOUTH WALL (EV & ACCESSIBLE PRIORITY)
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(78px, 1fr))', gap: '10px' }}>
              {rowB.map((slot) => {
                const isSelected = selectedSlot?.id === slot.id;
                const isFilteredOut = typeFilter !== 'all' && slot.type !== typeFilter;
                const isAvailable = slot.status === 'available';

                return (
                  <button
                    key={slot.id}
                    onClick={() => handleSelectSlot(slot)}
                    disabled={!isAvailable}
                    aria-label={`Slot ${slot.id}, ${slot.type}, status ${slot.status}`}
                    style={{
                      height: '110px',
                      borderRadius: '8px',
                      padding: '8px 6px',
                      display: 'flex',
                      flexDirection: 'column',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      position: 'relative',
                      border: isSelected
                        ? '3px solid #10B981'
                        : isAvailable
                        ? '2px solid rgba(16, 185, 129, 0.6)'
                        : slot.status === 'occupied'
                        ? '1px solid #334155'
                        : slot.status === 'reserved'
                        ? '1px solid #D97706'
                        : '1px solid #EF4444',
                      background: isSelected
                        ? 'rgba(16, 185, 129, 0.25)'
                        : isAvailable
                        ? 'rgba(16, 185, 129, 0.08)'
                        : slot.status === 'occupied'
                        ? '#1E293B'
                        : slot.status === 'reserved'
                        ? 'rgba(217, 119, 6, 0.2)'
                        : 'rgba(239, 68, 68, 0.15)',
                      cursor: isAvailable ? 'pointer' : 'not-allowed',
                      opacity: isFilteredOut ? 0.35 : 1,
                      transition: 'all 0.15s ease',
                      boxShadow: isSelected ? '0 0 15px rgba(16, 185, 129, 0.6)' : 'none',
                    }}
                  >
                    {/* Top Bay Stopper */}
                    <div
                      style={{
                        width: '70%',
                        height: '4px',
                        background: '#64748B',
                        borderRadius: '2px',
                        marginBottom: '4px',
                      }}
                    />

                    {/* Slot ID */}
                    <span
                      style={{
                        fontFamily: 'var(--font-mono)',
                        fontSize: '0.85rem',
                        fontWeight: 700,
                        color: isSelected ? '#34D399' : isAvailable ? '#FFFFFF' : '#94A3B8',
                      }}
                    >
                      {slot.id}
                    </span>

                    {/* Icon or Status Silhouette */}
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      {isSelected ? (
                        <div
                          style={{
                            background: '#10B981',
                            width: 26,
                            height: 26,
                            borderRadius: '50%',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            boxShadow: '0 0 10px #10B981',
                          }}
                        >
                          <Check size={16} color="#FFFFFF" strokeWidth={3} />
                        </div>
                      ) : slot.status === 'occupied' ? (
                        <div style={{ opacity: 0.7 }}>
                          <Car size={22} color="#64748B" />
                        </div>
                      ) : slot.status === 'reserved' ? (
                        <Lock size={16} color="#F59E0B" />
                      ) : slot.status === 'maintenance' ? (
                        <AlertTriangle size={16} color="#EF4444" />
                      ) : (
                        getSlotIcon(slot.type)
                      )}
                    </div>

                    {/* Rate pill */}
                    <div style={{ fontSize: '0.68rem', fontWeight: 600 }}>
                      {isSelected ? (
                        <span style={{ color: '#34D399' }}>SELECTED</span>
                      ) : isAvailable ? (
                        <span style={{ color: '#10B981' }}>
                          ₹{(facility.hourlyRate * slot.rateMultiplier).toFixed(0)}/h
                        </span>
                      ) : (
                        <span style={{ color: '#64748B', textTransform: 'capitalize' }}>
                          {slot.status}
                        </span>
                      )}
                    </div>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Two-Wheeler Specialized Bay Row */}
          {bikeSlots.length > 0 && (
            <div style={{ marginTop: '24px', paddingTop: '16px', borderTop: '1px solid #334155' }}>
              <div style={{ fontSize: '0.75rem', color: '#F59E0B', fontWeight: 700, marginBottom: '8px', letterSpacing: '0.08em' }}>
                🏍️ TWO-WHEELER & MOTORCYCLE SECURE ZONE (BOLLARD-ANCHORED)
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(65px, 1fr))', gap: '8px' }}>
                {bikeSlots.map((slot) => {
                  const isSelected = selectedSlot?.id === slot.id;
                  const isFilteredOut = typeFilter !== 'all' && slot.type !== typeFilter;
                  const isAvailable = slot.status === 'available';

                  return (
                    <button
                      key={slot.id}
                      onClick={() => handleSelectSlot(slot)}
                      disabled={!isAvailable}
                      style={{
                        height: '80px',
                        borderRadius: '6px',
                        padding: '6px 4px',
                        display: 'flex',
                        flexDirection: 'column',
                        justifyContent: 'space-between',
                        alignItems: 'center',
                        border: isSelected
                          ? '2px solid #F59E0B'
                          : isAvailable
                          ? '1px solid rgba(245, 158, 11, 0.6)'
                          : '1px solid #334155',
                        background: isSelected
                          ? 'rgba(245, 158, 11, 0.25)'
                          : isAvailable
                          ? 'rgba(245, 158, 11, 0.08)'
                          : '#1E293B',
                        cursor: isAvailable ? 'pointer' : 'not-allowed',
                        opacity: isFilteredOut ? 0.35 : 1,
                      }}
                    >
                      <span style={{ fontFamily: 'var(--font-mono)', fontSize: '0.75rem', fontWeight: 700, color: '#FFFFFF' }}>
                        {slot.id}
                      </span>
                      <Bike size={16} color={isSelected ? '#F59E0B' : isAvailable ? '#FBBF24' : '#64748B'} />
                      <span style={{ fontSize: '0.65rem', color: '#CBD5E1', fontWeight: 600 }}>
                        ₹{(facility.hourlyRate * slot.rateMultiplier).toFixed(0)}/h
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Footer / Selected Slot Action Bar */}
      <div
        style={{
          padding: '20px 24px',
          background: '#FFFFFF',
          borderTop: '1px solid #E2E8F0',
          display: 'flex',
          flexWrap: 'wrap',
          justifyContent: 'space-between',
          alignItems: 'center',
          gap: '16px',
        }}
      >
        {selectedSlot ? (
          <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
            <div
              style={{
                width: 48,
                height: 48,
                borderRadius: '12px',
                background: '#ECFDF5',
                border: '1px solid #A7F3D0',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              {getSlotIcon(selectedSlot.type)}
            </div>
            <div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <span style={{ fontWeight: 800, fontSize: '1.1rem', color: '#0A192F' }}>
                  Bay {selectedSlot.id}
                </span>
                <span className="badge badge-emerald">
                  {selectedSlot.type.toUpperCase()} BAY
                </span>
                <span style={{ fontSize: '0.85rem', color: '#64748B' }}>
                  Level {selectedSlot.floor}
                </span>
              </div>
              <div style={{ fontSize: '0.85rem', color: '#64748B', marginTop: '2px' }}>
                {selectedSlot.features.join(' • ')}
              </div>
            </div>
          </div>
        ) : (
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', color: '#64748B' }}>
            <Info size={18} color="#059669" />
            <span style={{ fontSize: '0.95rem' }}>
              Please click on any <strong>Available</strong> bay on the layout above to lock your spot.
            </span>
          </div>
        )}

        {/* Pricing & CTA */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '20px' }}>
          <div style={{ textAlign: 'right' }}>
            <div style={{ fontSize: '0.8rem', color: '#64748B' }}>
              Est. Total ({safeDuration} hrs)
            </div>
            <div style={{ fontSize: '1.35rem', fontWeight: 800, color: '#0A192F' }}>
              ₹{estimatedCost.toFixed(0)}
            </div>
          </div>

          <button
            onClick={() => {
              if (selectedSlot) {
                onSlotSelected(selectedSlot);
              }
            }}
            disabled={!selectedSlot}
            className="btn-primary"
            style={{
              padding: '12px 28px',
              fontSize: '1rem',
              opacity: selectedSlot ? 1 : 0.5,
              cursor: selectedSlot ? 'pointer' : 'not-allowed',
            }}
          >
            <span>Proceed to Reservation</span>
            <ArrowRight size={18} />
          </button>
        </div>
      </div>
    </div>
  );
};
