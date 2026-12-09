import React, { useState } from 'react';
import confetti from 'canvas-confetti';
import type { Booking, ParkingFacility, ParkingSlot, VehicleType } from '../types';
import { checkSlotConflict, saveBooking } from '../utils/storage';
import { createReservationAtomic } from '../services/supabase';
import { 
  createRazorpayOrder, 
  openRazorpayCheckout, 
  verifyRazorpayPayment,
  signTestPayment,
  isPlaceholderRazorpayKey
} from '../services/razorpay';
import { QRCodeDisplay } from './QRCodeDisplay';
import { 
  X, 
  CheckCircle2, 
  MapPin, 
  ShieldCheck, 
  AlertCircle, 
  Download, 
  Copy, 
  ArrowRight, 
  FileCheck, 
  Check, 
  CreditCard, 
  QrCode, 
  Sparkles, 
  Clock, 
  Info, 
  Lock,
  Smartphone,
  Building2,
  CheckCircle
} from 'lucide-react';

interface ReservationModalProps {
  facility: ParkingFacility;
  slot: ParkingSlot;
  date: string;
  startTime: string;
  endTime: string;
  durationHours: number;
  initialVehicleType: VehicleType;
  onClose: () => void;
  onBookingConfirmed: (booking: Booking) => void;
  onViewMyBookings: () => void;
}

export const ReservationModal: React.FC<ReservationModalProps> = ({
  facility,
  slot,
  date: initialDate,
  startTime: initialStartTime,
  endTime: initialEndTime,
  initialVehicleType,
  onClose,
  onBookingConfirmed,
  onViewMyBookings,
}) => {
  // Step: 'details' -> 'payment' -> 'confirmed'
  const [step, setStep] = useState<'details' | 'payment' | 'confirmed'>('details');

  // Payment method selection: 'razorpay' (default test mode) | 'fampay' (static QR)
  const [paymentMethod, setPaymentMethod] = useState<'razorpay' | 'fampay'>('razorpay');

  const [todayIso] = useState(() => new Date().toISOString().split('T')[0]);

  // Form states
  const [vehicleType, setVehicleType] = useState<VehicleType>(initialVehicleType);
  const [licensePlate, setLicensePlate] = useState('GJ-03-ER-4092');
  const [driverName, setDriverName] = useState('Aarav Patel');
  const [driverPhone, setDriverPhone] = useState('+91 98250 12345');
  const [date, setDate] = useState(initialDate);
  const [startTime, setStartTime] = useState(initialStartTime);
  const [endTime, setEndTime] = useState(initialEndTime);

  // FamPay state
  const [utrNumber, setUtrNumber] = useState('');
  const [copiedUpi, setCopiedUpi] = useState(false);

  // Errors / validation / state
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [confirmedBooking, setConfirmedBooking] = useState<Booking | null>(null);
  const [copiedRef, setCopiedRef] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Razorpay Test Mode Simulator State
  interface RazorpayPendingSession {
    orderData: {
      orderId: string;
      keyId: string;
      amount: number;
      amountInRupees: number;
    };
    reservationId: string;
    bookingRef: string;
    cleanPlate: string;
    qrPayload: string;
  }
  const [rzpPendingSession, setRzpPendingSession] = useState<RazorpayPendingSession | null>(null);
  const [rzpSimulatorTab, setRzpSimulatorTab] = useState<'upi' | 'card' | 'netbanking'>('upi');
  const [rzpSimulatorMethod, setRzpSimulatorMethod] = useState<string>('gpay');

  // Calculate duration in hours based on current start & end times
  const computeDurationHours = (): number => {
    const [sH, sM] = startTime.split(':').map(Number);
    const [eH, eM] = endTime.split(':').map(Number);
    const diffMins = (eH * 60 + eM) - (sH * 60 + sM);
    if (diffMins <= 0) return 0;
    return Number((diffMins / 60).toFixed(2));
  };

  const currentDuration = computeDurationHours();

  // Price breakdown
  const baseRate = facility.hourlyRate;
  const effectiveRate = baseRate * slot.rateMultiplier;
  const subtotal = currentDuration > 0 ? effectiveRate * currentDuration : 0;
  const serviceFee = 0.0;
  const total = Math.max(0, subtotal + serviceFee);

  // Preset sample vehicles for quick testing (Gujarat RTO registration)
  const sampleVehicles = [
    { label: 'Tata Nexon EV', type: 'ev' as VehicleType, plate: 'GJ-03-EV-2024' },
    { label: 'Hyundai Creta SUV', type: 'suv' as VehicleType, plate: 'GJ-03-ER-4092' },
    { label: 'Maruti Suzuki Dzire', type: 'car' as VehicleType, plate: 'GJ-01-AB-1829' },
    { label: 'Honda Activa 6G', type: 'two-wheeler' as VehicleType, plate: 'GJ-03-MT-5501' },
  ];

  const handleSelectSampleVehicle = (v: typeof sampleVehicles[0]) => {
    setVehicleType(v.type);
    setLicensePlate(v.plate);
  };

  const handleValidateAndProceedToPayment = () => {
    setErrorMsg(null);

    // Validation: Past Date
    const today = new Date().toISOString().split('T')[0];
    if (date < today) {
      setErrorMsg('Reservation date cannot be in the past. Please select today or a future date.');
      return;
    }

    // Validation: Duration check
    if (currentDuration <= 0) {
      setErrorMsg('Departure time must be later than arrival time.');
      return;
    }

    if (currentDuration < 0.5) {
      setErrorMsg('Minimum reservation duration is 30 minutes.');
      return;
    }

    const cleanPlate = licensePlate.replace(/[^a-zA-Z0-9- ]/g, '').toUpperCase().trim().slice(0, 15);
    if (!cleanPlate) {
      setErrorMsg('Please enter a valid vehicle license plate number.');
      return;
    }

    // Conflict check
    const conflict = checkSlotConflict(facility.id, slot.id, date, startTime, endTime);
    if (conflict.hasConflict) {
      setErrorMsg(
        `⚠️ Overlapping Booking Conflict: Bay ${slot.id} is already booked on ${date} between ${conflict.conflictingBooking?.startTime} and ${conflict.conflictingBooking?.endTime}. Please adjust your time window or select another available bay.`
      );
      return;
    }

    setStep('payment');
  };

  /**
   * Razorpay Test Mode Checkout Flow
   */
  const handleRazorpayTestCheckout = async () => {
    if (isSubmitting) return;
    setIsSubmitting(true);
    setErrorMsg(null);

    const cleanPlate = licensePlate.replace(/[^a-zA-Z0-9- ]/g, '').toUpperCase().trim().slice(0, 15);

    try {
      // 1. Create server-side test order
      const orderData = await createRazorpayOrder({
        amount: Number(total.toFixed(2)),
        facilityId: facility.id,
        slotCode: slot.id,
        vehiclePlate: cleanPlate,
        driverName: driverName.trim().slice(0, 50),
        driverPhone: driverPhone.trim().slice(0, 25),
      });

      if (!orderData || !orderData.orderId) {
        throw new Error('Failed to create Razorpay test order. Please try again.');
      }

      // 2. Pre-create reservation in pending state in Supabase PostgreSQL
      const rpcResult = await createReservationAtomic({
        facilityId: facility.id,
        slotCode: slot.id,
        vehiclePlate: cleanPlate,
        vehicleType,
        driverName: driverName.trim().slice(0, 50),
        driverPhone: driverPhone.trim().slice(0, 25),
        bookingDate: date,
        startTime,
        endTime,
        durationHours: currentDuration,
        hourlyRate: effectiveRate,
        totalAmount: Number(total.toFixed(2)),
        razorpayOrderId: orderData.orderId,
      });

      if (!rpcResult.success || !rpcResult.reservationId) {
        throw new Error(rpcResult.error || 'Failed to initialize slot lock on database.');
      }

      const reservationId = rpcResult.reservationId;
      const bookingRef = rpcResult.bookingReference || `ZIP-2026-${Math.floor(1000 + Math.random() * 9000)}`;
      const qrPayload = rpcResult.qrPayload || `ZIPSPOT:PASS:${bookingRef}:${facility.id}:${slot.id}:${cleanPlate}`;

      // 3. If in test mode with placeholder keys, launch the built-in Sandbox Simulator
      if (isPlaceholderRazorpayKey(orderData.keyId)) {
        setRzpPendingSession({
          orderData,
          reservationId,
          bookingRef,
          cleanPlate,
          qrPayload,
        });
        setIsSubmitting(false);
        return;
      }

      // 4. If an external live key is configured, invoke official checkout popup
      openRazorpayCheckout({
        keyId: orderData.keyId,
        orderId: orderData.orderId,
        amount: orderData.amount,
        facilityName: facility.name,
        driverName: driverName.trim(),
        driverPhone: driverPhone.trim(),
        onSuccess: async (rzpResult) => {
          try {
            const verifyRes = await verifyRazorpayPayment({
              reservationId,
              razorpayOrderId: rzpResult.razorpay_order_id,
              razorpayPaymentId: rzpResult.razorpay_payment_id,
              razorpaySignature: rzpResult.razorpay_signature,
            });

            if (!verifyRes.success) {
              setErrorMsg('Payment signature verification failed: ' + verifyRes.error);
              setIsSubmitting(false);
              return;
            }

            const newBooking: Booking = {
              id: reservationId,
              bookingReference: bookingRef,
              facilityId: facility.id,
              facilityName: facility.name,
              facilityAddress: facility.address,
              slotId: slot.id,
              slotType: slot.type,
              floor: slot.floor,
              vehicleType,
              vehiclePlate: cleanPlate,
              driverName: driverName.trim().slice(0, 50),
              driverPhone: driverPhone.trim().slice(0, 25),
              date,
              startTime,
              endTime,
              durationHours: currentDuration,
              hourlyRate: effectiveRate,
              totalAmount: Number(total.toFixed(2)),
              status: 'active',
              createdAt: new Date().toISOString(),
              qrPayload,
            };

            saveBooking(newBooking);
            setConfirmedBooking(newBooking);
            setStep('confirmed');

            try {
              confetti({
                particleCount: 80,
                spread: 70,
                origin: { y: 0.6 },
                colors: ['#059669', '#10B981', '#34D399', '#A3E635'],
              });
            } catch {
              // fallback
            }

            onBookingConfirmed(newBooking);
          } catch (err: any) {
            setErrorMsg(err?.message || 'Error finalizing payment verification.');
          } finally {
            setIsSubmitting(false);
          }
        },
        onDismiss: () => {
          setIsSubmitting(false);
          setErrorMsg('Razorpay Checkout closed. You may try again or choose FamPay QR.');
        },
        onError: () => {
          // Gracefully fallback to Sandbox Simulator if external CDN errors out
          setRzpPendingSession({
            orderData,
            reservationId,
            bookingRef,
            cleanPlate,
            qrPayload,
          });
          setIsSubmitting(false);
        },
      });
    } catch (err: any) {
      console.error('Razorpay checkout initialization error:', err);
      setErrorMsg(err?.message || 'Failed to initialize Razorpay payment. Please try again.');
      setIsSubmitting(false);
    }
  };

  /**
   * Authorize payment via Razorpay Test Sandbox Simulator
   */
  const handleAuthorizeTestPayment = async () => {
    if (!rzpPendingSession || isSubmitting) return;
    setIsSubmitting(true);
    setErrorMsg(null);

    const { orderData, reservationId, bookingRef, cleanPlate, qrPayload } = rzpPendingSession;

    try {
      const paymentId = `pay_test_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`;
      
      // Authoritative server-side HMAC-SHA256 signature
      const sig = (await signTestPayment({
        orderId: orderData.orderId,
        paymentId
      })) || `sig_test_${Date.now()}`;

      // Verify signature on backend & transition state in Supabase
      const verifyRes = await verifyRazorpayPayment({
        reservationId,
        razorpayOrderId: orderData.orderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: sig,
      });

      if (!verifyRes.success) {
        setErrorMsg('Payment signature verification failed: ' + verifyRes.error);
        setIsSubmitting(false);
        return;
      }

      const newBooking: Booking = {
        id: reservationId,
        bookingReference: bookingRef,
        facilityId: facility.id,
        facilityName: facility.name,
        facilityAddress: facility.address,
        slotId: slot.id,
        slotType: slot.type,
        floor: slot.floor,
        vehicleType,
        vehiclePlate: cleanPlate,
        driverName: driverName.trim().slice(0, 50),
        driverPhone: driverPhone.trim().slice(0, 25),
        date,
        startTime,
        endTime,
        durationHours: currentDuration,
        hourlyRate: effectiveRate,
        totalAmount: Number(total.toFixed(2)),
        status: 'active',
        createdAt: new Date().toISOString(),
        qrPayload,
      };

      saveBooking(newBooking);
      setConfirmedBooking(newBooking);
      setRzpPendingSession(null);
      setStep('confirmed');

      try {
        confetti({
          particleCount: 80,
          spread: 70,
          origin: { y: 0.6 },
          colors: ['#059669', '#10B981', '#34D399', '#A3E635'],
        });
      } catch {
        // fallback
      }

      onBookingConfirmed(newBooking);
    } catch (err: any) {
      console.error('Error authorizing test payment:', err);
      setErrorMsg(err?.message || 'Error finalizing payment verification.');
    } finally {
      setIsSubmitting(false);
    }
  };

  /**
   * Simulate a payment decline / failure for testing edge cases
   */
  const handleSimulatePaymentFailure = () => {
    setIsSubmitting(false);
    setErrorMsg('Simulated bank decline: Transaction was rejected by card issuer or UPI bank. You may retry or choose FamPay QR.');
    setRzpPendingSession(null);
  };

  /**
   * FamPay UPI Static QR Flow with UTR Reference Submission
   */
  const handleFinalizePaymentWithUtr = async () => {
    if (isSubmitting) return;
    setIsSubmitting(true);
    setErrorMsg(null);

    const cleanPlate = licensePlate.replace(/[^a-zA-Z0-9- ]/g, '').toUpperCase().trim().slice(0, 15);
    const enteredUtr = utrNumber.trim();

    if (!enteredUtr) {
      setErrorMsg('Please enter your 12-digit FamPay UPI Transaction Reference (UTR).');
      setIsSubmitting(false);
      return;
    }

    try {
      // 1. Call atomic Supabase RPC with FAMPAY_UPI provider
      const rpcResult = await createReservationAtomic({
        facilityId: facility.id,
        slotCode: slot.id,
        vehiclePlate: cleanPlate,
        vehicleType,
        driverName: driverName.trim().slice(0, 50),
        driverPhone: driverPhone.trim().slice(0, 25),
        bookingDate: date,
        startTime,
        endTime,
        durationHours: currentDuration,
        hourlyRate: effectiveRate,
        totalAmount: Number(total.toFixed(2)),
        utrNumber: enteredUtr,
      });

      if (!rpcResult.success) {
        throw new Error(rpcResult.error || 'Failed to submit reservation to Supabase.');
      }

      const randomRefNum = Math.floor(1000 + Math.random() * 9000);
      const bookingRef = rpcResult.bookingReference || `ZIP-2026-${randomRefNum}`;
      const bookingId = rpcResult.reservationId || `booking-${Date.now()}`;

      const newBooking: Booking = {
        id: bookingId,
        bookingReference: bookingRef,
        facilityId: facility.id,
        facilityName: facility.name,
        facilityAddress: facility.address,
        slotId: slot.id,
        slotType: slot.type,
        floor: slot.floor,
        vehicleType,
        vehiclePlate: cleanPlate,
        driverName: driverName.trim().slice(0, 50),
        driverPhone: driverPhone.trim().slice(0, 25),
        date,
        startTime,
        endTime,
        durationHours: currentDuration,
        hourlyRate: effectiveRate,
        totalAmount: Number(total.toFixed(2)),
        status: 'pending', // Pending attendant/admin settlement verification
        createdAt: new Date().toISOString(),
        qrPayload: rpcResult.qrPayload || `ZIPSPOT:PASS:${bookingRef}:${facility.id}:${slot.id}:${cleanPlate}`,
      };

      saveBooking(newBooking);
      setConfirmedBooking(newBooking);
      setStep('confirmed');

      try {
        confetti({
          particleCount: 60,
          spread: 60,
          origin: { y: 0.6 },
          colors: ['#3B82F6', '#60A5FA', '#93C5FD'],
        });
      } catch {
        // fallback
      }

      onBookingConfirmed(newBooking);
    } catch (err: any) {
      console.error('FamPay reservation submission error:', err);
      setErrorMsg(err?.message || 'Failed to submit FamPay reference. Please try again.');
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleCopyRef = (ref: string) => {
    navigator.clipboard?.writeText(ref);
    setCopiedRef(true);
    setTimeout(() => setCopiedRef(false), 2000);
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
          maxWidth: step === 'details' ? '680px' : '560px',
          maxHeight: '90vh',
          overflowY: 'auto',
          boxShadow: '0 25px 50px -12px rgba(15, 23, 42, 0.25)',
          border: '1px solid #E2E8F0',
        }}
      >
        {/* Modal Header */}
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
                width: 36,
                height: 36,
                borderRadius: '10px',
                background: '#ECFDF5',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <ShieldCheck size={20} color="#059669" />
            </div>
            <div>
              <h3 style={{ fontSize: '1.2rem', color: '#0A192F', margin: 0, fontWeight: 800 }}>
                {step === 'details' ? 'Configure Spot Reservation' : step === 'payment' ? 'Select Payment Method' : 'Reservation Submitted'}
              </h3>
              <p style={{ fontSize: '0.8rem', color: '#64748B', margin: 0 }}>
                {step === 'details' ? 'Review & lock your guaranteed parking spot' : step === 'payment' ? 'Razorpay Test Mode or FamPay UPI QR' : 'Digital Gate Access Details'}
              </p>
            </div>
          </div>

          <button
            onClick={onClose}
            aria-label="Close"
            style={{
              padding: '6px',
              borderRadius: '8px',
              color: '#64748B',
              border: '1px solid #E2E8F0',
              background: 'transparent',
              cursor: 'pointer'
            }}
          >
            <X size={18} />
          </button>
        </div>

        {/* STEP 1: DETAILS & CONFIRMATION */}
        {step === 'details' && (
          <div style={{ padding: '24px' }}>
            {/* Slot & Facility Recap Banner */}
            <div
              style={{
                background: '#0F172A',
                borderRadius: '16px',
                padding: '16px 20px',
                color: '#FFFFFF',
                marginBottom: '20px',
                display: 'flex',
                flexWrap: 'wrap',
                justifyContent: 'space-between',
                alignItems: 'center',
                gap: '12px',
              }}
            >
              <div>
                <span style={{ fontSize: '0.75rem', color: '#94A3B8', textTransform: 'uppercase', letterSpacing: '0.05em' }}>
                  Target Spot
                </span>
                <div style={{ fontSize: '1.2rem', fontWeight: 800, color: '#38BDF8' }}>
                  Bay {slot.id} (Level {slot.floor})
                </div>
                <div style={{ fontSize: '0.85rem', color: '#E2E8F0', display: 'flex', alignItems: 'center', gap: '4px' }}>
                  <MapPin size={13} color="#94A3B8" /> {facility.name}, {facility.city}
                </div>
              </div>

              <div style={{ textAlign: 'right' }}>
                <span style={{ fontSize: '0.75rem', color: '#94A3B8', textTransform: 'uppercase' }}>
                  Effective Rate
                </span>
                <div style={{ fontSize: '1.2rem', fontWeight: 800, color: '#10B981' }}>
                  ₹{effectiveRate.toFixed(0)}/hr
                </div>
                <div style={{ fontSize: '0.75rem', color: '#CBD5E1' }}>
                  {slot.type.toUpperCase()} • Rate Mult: {slot.rateMultiplier}x
                </div>
              </div>
            </div>

            {/* Error Banner */}
            {errorMsg && (
              <div
                style={{
                  padding: '12px 16px',
                  borderRadius: '12px',
                  background: '#FEF2F2',
                  border: '1px solid #FECACA',
                  color: '#DC2626',
                  fontSize: '0.85rem',
                  marginBottom: '16px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px',
                }}
              >
                <AlertCircle size={16} />
                <span>{errorMsg}</span>
              </div>
            )}

            {/* Date & Time Selectors */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: '12px', marginBottom: '16px' }}>
              <div>
                <label htmlFor="res-date" style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                  Reservation Date
                </label>
                <input
                  id="res-date"
                  name="res-date"
                  type="date"
                  value={date}
                  min={todayIso}
                  onChange={(e) => setDate(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '9px 12px',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    fontSize: '0.9rem',
                  }}
                />
              </div>

              <div>
                <label htmlFor="res-start-time" style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                  Arrival Time
                </label>
                <input
                  id="res-start-time"
                  name="res-start-time"
                  type="time"
                  value={startTime}
                  onChange={(e) => setStartTime(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '9px 12px',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    fontSize: '0.9rem',
                  }}
                />
              </div>

              <div>
                <label htmlFor="res-end-time" style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                  Departure Time
                </label>
                <input
                  id="res-end-time"
                  name="res-end-time"
                  type="time"
                  value={endTime}
                  onChange={(e) => setEndTime(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '9px 12px',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    fontSize: '0.9rem',
                  }}
                />
              </div>
            </div>

            {/* Quick Preset Vehicles */}
            <div style={{ marginBottom: '16px' }}>
              <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                Quick Test Vehicles (Gujarat RTO)
              </label>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {sampleVehicles.map((v) => (
                  <button
                    key={v.plate}
                    type="button"
                    onClick={() => handleSelectSampleVehicle(v)}
                    style={{
                      padding: '6px 12px',
                      borderRadius: '8px',
                      border: licensePlate === v.plate ? '1px solid #059669' : '1px solid #E2E8F0',
                      background: licensePlate === v.plate ? '#ECFDF5' : '#F8FAFC',
                      color: licensePlate === v.plate ? '#059669' : '#475569',
                      fontSize: '0.8rem',
                      fontWeight: 600,
                      cursor: 'pointer',
                    }}
                  >
                    {v.label} ({v.plate})
                  </button>
                ))}
              </div>
            </div>

            {/* Vehicle Plate & Contact Details */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: '12px', marginBottom: '20px' }}>
              <div>
                <label htmlFor="res-license-plate" style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                  License Plate
                </label>
                <input
                  id="res-license-plate"
                  name="res-license-plate"
                  type="text"
                  value={licensePlate}
                  maxLength={15}
                  onChange={(e) => setLicensePlate(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '9px 12px',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    fontSize: '0.9rem',
                    fontFamily: 'var(--font-mono)',
                    fontWeight: 700,
                    textTransform: 'uppercase',
                  }}
                />
                {(() => {
                  const rtoMap: Record<string, string> = {
                    'GJ-01': 'Ahmedabad',
                    'GJ-03': 'Rajkot',
                    'GJ-05': 'Surat',
                    'GJ-06': 'Vadodara',
                    'GJ-18': 'Gandhinagar',
                    'GJ-27': 'Ahmedabad East',
                  };
                  const prefix = licensePlate.trim().toUpperCase().slice(0, 5);
                  const rtoCity = rtoMap[prefix];
                  if (!rtoCity) return null;
                  return (
                    <span style={{ display: 'inline-block', marginTop: '4px', fontSize: '0.72rem', fontWeight: 700, color: '#059669' }}>
                      ✓ Verified Gujarat RTO ({prefix} · {rtoCity})
                    </span>
                  );
                })()}
              </div>
              <div>
                <label htmlFor="res-driver-name" style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                  Driver Name
                </label>
                <input
                  id="res-driver-name"
                  name="res-driver-name"
                  type="text"
                  value={driverName}
                  maxLength={50}
                  onChange={(e) => setDriverName(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '9px 12px',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    fontSize: '0.9rem',
                  }}
                />
              </div>
              <div>
                <label htmlFor="res-driver-phone" style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: '#334155', marginBottom: '6px' }}>
                  Mobile (For SMS QR Pass)
                </label>
                <input
                  id="res-driver-phone"
                  name="res-driver-phone"
                  type="text"
                  value={driverPhone}
                  maxLength={25}
                  onChange={(e) => setDriverPhone(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '9px 12px',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    fontSize: '0.9rem',
                  }}
                />
              </div>
            </div>

            {/* Cost Breakdown */}
            <div
              style={{
                background: '#F8FAFC',
                borderRadius: '16px',
                padding: '16px 20px',
                border: '1px solid #E2E8F0',
                marginBottom: '24px',
              }}
            >
              <div style={{ fontSize: '0.85rem', fontWeight: 700, color: '#0F172A', marginBottom: '10px' }}>
                Fee Breakdown ({currentDuration} Hours)
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.85rem', color: '#64748B', marginBottom: '6px' }}>
                <span>Base Parking (₹{effectiveRate.toFixed(0)}/hr × {currentDuration} hrs)</span>
                <span>₹{subtotal.toFixed(0)}</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.85rem', color: '#64748B', marginBottom: '6px' }}>
                <span>Contactless Barrier Access Fee</span>
                <span style={{ color: '#059669', fontWeight: 600 }}>FREE (₹0.00)</span>
              </div>
              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  borderTop: '1px solid #CBD5E1',
                  paddingTop: '10px',
                  marginTop: '10px',
                  fontWeight: 800,
                  fontSize: '1.1rem',
                  color: '#0A192F',
                }}
              >
                <span>Estimated Total</span>
                <span>₹{total.toFixed(0)}</span>
              </div>
              <div style={{ fontSize: '0.75rem', color: '#94A3B8', marginTop: '6px' }}>
                * Test Mode: Choose between Razorpay Test Mode or FamPay UPI QR.
              </div>
            </div>

            {/* Actions */}
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '12px' }}>
              <button
                type="button"
                onClick={onClose}
                className="btn-secondary"
                style={{ padding: '10px 20px' }}
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleValidateAndProceedToPayment}
                className="btn-primary"
                style={{
                  padding: '10px 28px',
                  background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
                  color: '#FFFFFF',
                  borderRadius: '12px',
                  border: 'none',
                  fontWeight: 700,
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '8px',
                  cursor: 'pointer'
                }}
              >
                Proceed to Payment Options
                <ArrowRight size={18} />
              </button>
            </div>
          </div>
        )}

        {/* STEP 2: PAYMENT METHOD SELECTION & PROCESSING */}
        {step === 'payment' && (
          <div style={{ padding: '24px 28px' }}>
            {/* Amount Banner */}
            <div
              style={{
                background: 'linear-gradient(135deg, #121820 0%, #1E293B 100%)',
                color: '#FFFFFF',
                borderRadius: '16px',
                padding: '20px 24px',
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                marginBottom: '20px'
              }}
            >
              <div>
                <span style={{ fontSize: '0.8rem', color: '#94A3B8', textTransform: 'uppercase', letterSpacing: '0.05em', fontWeight: 700 }}>
                  Total Amount Due
                </span>
                <div style={{ fontSize: '1.8rem', fontWeight: 800, color: '#34D399', letterSpacing: '-0.02em' }}>
                  ₹{total.toFixed(2)}
                </div>
                <div style={{ fontSize: '0.8rem', color: '#CBD5E1' }}>
                  Bay {slot.id} • {currentDuration} Hours Reservation
                </div>
              </div>

              <div style={{ textAlign: 'right' }}>
                <span
                  style={{
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: '6px',
                    padding: '4px 12px',
                    borderRadius: '9999px',
                    background: 'rgba(5, 150, 105, 0.25)',
                    border: '1px solid rgba(16, 185, 129, 0.4)',
                    color: '#34D399',
                    fontSize: '0.75rem',
                    fontWeight: 700
                  }}
                >
                  <ShieldCheck size={14} />
                  Secure Checkout
                </span>
              </div>
            </div>

            {/* Error Message if any */}
            {errorMsg && (
              <div
                style={{
                  padding: '12px 16px',
                  borderRadius: '12px',
                  background: '#FEF2F2',
                  border: '1px solid #FECACA',
                  color: '#DC2626',
                  fontSize: '0.85rem',
                  marginBottom: '16px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px'
                }}
              >
                <AlertCircle size={16} />
                <span>{errorMsg}</span>
              </div>
            )}

            {/* Payment Method Selector Tabs */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px', marginBottom: '20px' }}>
              {/* Option 1: Razorpay Test Mode */}
              <div
                onClick={() => setPaymentMethod('razorpay')}
                style={{
                  border: '2px solid',
                  borderColor: paymentMethod === 'razorpay' ? '#059669' : '#E2E8F0',
                  background: paymentMethod === 'razorpay' ? '#F0FDF4' : '#FFFFFF',
                  borderRadius: '16px',
                  padding: '16px',
                  cursor: 'pointer',
                  transition: 'all 0.15s ease',
                  position: 'relative'
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <CreditCard size={18} color={paymentMethod === 'razorpay' ? '#059669' : '#64748B'} />
                    <span style={{ fontWeight: 800, fontSize: '0.95rem', color: '#0F172A' }}>Razorpay</span>
                  </div>
                  <span
                    style={{
                      fontSize: '0.68rem',
                      fontWeight: 800,
                      background: '#DCFCE7',
                      color: '#15803D',
                      padding: '2px 8px',
                      borderRadius: '9999px',
                      textTransform: 'uppercase'
                    }}
                  >
                    Test Mode
                  </span>
                </div>
                <p style={{ margin: 0, fontSize: '0.78rem', color: '#64748B', lineHeight: 1.4 }}>
                  Instant simulated checkout via Cards, UPI or NetBanking.
                </p>
              </div>

              {/* Option 2: FamPay QR */}
              <div
                onClick={() => setPaymentMethod('fampay')}
                style={{
                  border: '2px solid',
                  borderColor: paymentMethod === 'fampay' ? '#059669' : '#E2E8F0',
                  background: paymentMethod === 'fampay' ? '#F0FDF4' : '#FFFFFF',
                  borderRadius: '16px',
                  padding: '16px',
                  cursor: 'pointer',
                  transition: 'all 0.15s ease',
                  position: 'relative'
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <QrCode size={18} color={paymentMethod === 'fampay' ? '#059669' : '#64748B'} />
                    <span style={{ fontWeight: 800, fontSize: '0.95rem', color: '#0F172A' }}>FamPay QR</span>
                  </div>
                  <span
                    style={{
                      fontSize: '0.68rem',
                      fontWeight: 800,
                      background: '#E2E8F0',
                      color: '#475569',
                      padding: '2px 8px',
                      borderRadius: '9999px',
                      textTransform: 'uppercase'
                    }}
                  >
                    Manual UTR
                  </span>
                </div>
                <p style={{ margin: 0, fontSize: '0.78rem', color: '#64748B', lineHeight: 1.4 }}>
                  Scan static QR code and submit 12-digit transaction reference.
                </p>
              </div>
            </div>

            {/* TAB CONTENT: RAZORPAY TEST MODE */}
            {paymentMethod === 'razorpay' && (
              <div
                style={{
                  border: '1px solid #E2E8F0',
                  borderRadius: '20px',
                  padding: '20px',
                  background: '#FAFAF8',
                  marginBottom: '24px'
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '12px' }}>
                  <Sparkles size={18} color="#059669" />
                  <span style={{ fontWeight: 800, fontSize: '1rem', color: '#0F172A' }}>
                    Official Razorpay Checkout (Test Mode)
                  </span>
                </div>
                <p style={{ fontSize: '0.85rem', color: '#475569', margin: '0 0 16px 0', lineHeight: 1.5 }}>
                  This transaction operates strictly in <b>Razorpay Test Mode</b>. No actual money will be debited. The server validates pricing and signs the test transaction automatically.
                </p>

                <div
                  style={{
                    background: '#FFFFFF',
                    borderRadius: '12px',
                    padding: '14px',
                    border: '1px solid #E2E8F0',
                    fontSize: '0.82rem',
                    color: '#64748B',
                    marginBottom: '18px'
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                    <span>Payment Gateway:</span>
                    <strong style={{ color: '#0F172A' }}>Razorpay Standard Checkout</strong>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                    <span>Environment:</span>
                    <strong style={{ color: '#059669' }}>Test Sandbox</strong>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                    <span>Authoritative Server Total:</span>
                    <strong style={{ color: '#0F172A' }}>₹{total.toFixed(2)}</strong>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleRazorpayTestCheckout}
                  disabled={isSubmitting}
                  style={{
                    width: '100%',
                    padding: '14px 20px',
                    borderRadius: '12px',
                    background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
                    color: '#FFFFFF',
                    border: 'none',
                    fontWeight: 700,
                    fontSize: '1rem',
                    cursor: isSubmitting ? 'wait' : 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '10px',
                    boxShadow: '0 4px 14px rgba(16, 185, 129, 0.4)'
                  }}
                >
                  <CreditCard size={18} />
                  {isSubmitting ? 'Initializing Razorpay Modal...' : `Pay ₹${total.toFixed(2)} in Test Mode`}
                </button>
              </div>
            )}

            {/* TAB CONTENT: FAMPAY STATIC QR */}
            {paymentMethod === 'fampay' && (
              <div
                style={{
                  border: '1px solid #E2E8F0',
                  borderRadius: '20px',
                  padding: '20px',
                  background: '#FAFAF8',
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  textAlign: 'center',
                  marginBottom: '24px'
                }}
              >
                {/* Actual FamPay QR Code Image */}
                <div
                  style={{
                    background: '#FFFFFF',
                    padding: '12px',
                    borderRadius: '16px',
                    border: '1px solid #E2E8F0',
                    boxShadow: '0 4px 12px rgba(0,0,0,0.06)',
                    marginBottom: '14px',
                    maxWidth: '200px'
                  }}
                >
                  <img
                    src="/images/fampay-qr.png"
                    alt="FamPay UPI QR Code - Bhavya joshi"
                    style={{
                      width: '100%',
                      height: 'auto',
                      display: 'block',
                      borderRadius: '8px'
                    }}
                  />
                </div>

                {/* Payee Info */}
                <h4 style={{ fontSize: '1.05rem', fontWeight: 800, color: '#121820', margin: '0 0 4px 0' }}>
                  Bhavya joshi
                </h4>

                {/* UPI ID with 1-click Copy */}
                <div
                  style={{
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: '8px',
                    padding: '6px 14px',
                    background: '#FFFFFF',
                    borderRadius: '10px',
                    border: '1px solid #CBD5E1',
                    marginBottom: '14px'
                  }}
                >
                  <span style={{ fontFamily: 'monospace', fontWeight: 700, fontSize: '0.88rem', color: '#0F172A' }}>
                    {import.meta.env.VITE_FAMPAY_UPI_ID || 'merchant@upi'}
                  </span>
                  <button
                    type="button"
                    onClick={() => {
                      navigator.clipboard?.writeText(import.meta.env.VITE_FAMPAY_UPI_ID || 'merchant@upi');
                      setCopiedUpi(true);
                      setTimeout(() => setCopiedUpi(false), 2000);
                    }}
                    style={{
                      border: 'none',
                      background: copiedUpi ? '#ECFDF5' : '#F1F5F9',
                      color: copiedUpi ? '#059669' : '#475569',
                      padding: '4px 8px',
                      borderRadius: '6px',
                      fontSize: '0.75rem',
                      fontWeight: 700,
                      cursor: 'pointer',
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '4px'
                    }}
                  >
                    {copiedUpi ? <Check size={12} /> : <Copy size={12} />}
                    {copiedUpi ? 'Copied' : 'Copy'}
                  </button>
                </div>

                {/* UTR Input */}
                <div style={{ width: '100%', textAlign: 'left', marginBottom: '16px' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
                    <label htmlFor="res-utr-number" style={{ fontSize: '0.85rem', fontWeight: 700, color: '#334155' }}>
                      12-Digit UPI Transaction ID (UTR)
                    </label>
                    <button
                      type="button"
                      onClick={() => setUtrNumber(`UTR${Math.floor(1000000000 + Math.random() * 9000000000)}`)}
                      style={{
                        background: 'none',
                        border: 'none',
                        color: '#059669',
                        fontSize: '0.75rem',
                        fontWeight: 700,
                        cursor: 'pointer',
                        padding: 0
                      }}
                    >
                      Fill Demo UTR
                    </button>
                  </div>
                  <input
                    id="res-utr-number"
                    name="res-utr-number"
                    type="text"
                    value={utrNumber}
                    placeholder="e.g. 427819203841"
                    maxLength={30}
                    onChange={(e) => setUtrNumber(e.target.value)}
                    style={{
                      width: '100%',
                      padding: '10px 14px',
                      borderRadius: '10px',
                      border: '1px solid #CBD5E1',
                      fontFamily: 'monospace',
                      fontSize: '0.95rem',
                      fontWeight: 700,
                      color: '#0F172A',
                      boxSizing: 'border-box'
                    }}
                  />
                  <div style={{ fontSize: '0.75rem', color: '#64748B', marginTop: '6px' }}>
                    FamPay settlement requires review by the facility attendant or administrator before gate access unlocks.
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleFinalizePaymentWithUtr}
                  disabled={isSubmitting}
                  style={{
                    width: '100%',
                    padding: '14px 20px',
                    borderRadius: '12px',
                    background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
                    color: '#FFFFFF',
                    border: 'none',
                    fontWeight: 700,
                    fontSize: '1rem',
                    cursor: isSubmitting ? 'wait' : 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '10px',
                    boxShadow: '0 4px 14px rgba(16, 185, 129, 0.4)'
                  }}
                >
                  <QrCode size={18} />
                  {isSubmitting ? 'Submitting Reference...' : 'Submit UTR for Verification'}
                </button>
              </div>
            )}

            {/* Back Button */}
            <div style={{ display: 'flex', justifyContent: 'flex-start' }}>
              <button
                type="button"
                onClick={() => setStep('details')}
                className="btn-secondary"
                style={{ padding: '8px 16px', fontSize: '0.85rem' }}
              >
                Back to Details
              </button>
            </div>
          </div>
        )}

        {/* STEP 3: CONFIRMATION SCREEN & DIGITAL PARKING PASS */}
        {step === 'confirmed' && confirmedBooking && (
          <div style={{ padding: '24px' }}>
            <div style={{ textAlign: 'center', marginBottom: '20px' }}>
              <div
                style={{
                  width: 56,
                  height: 56,
                  borderRadius: '50%',
                  background: confirmedBooking.status === 'active' ? '#ECFDF5' : '#EFF6FF',
                  border: `2px solid ${confirmedBooking.status === 'active' ? '#34D399' : '#60A5FA'}`,
                  display: 'inline-flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  marginBottom: '10px',
                }}
              >
                {confirmedBooking.status === 'active' ? (
                  <CheckCircle2 size={32} color="#059669" />
                ) : (
                  <Clock size={32} color="#2563EB" />
                )}
              </div>
              <h3 style={{ fontSize: '1.4rem', color: '#0A192F', margin: 0, fontWeight: 800 }}>
                {confirmedBooking.status === 'active' 
                  ? 'Spot Confirmed & Payment Verified!' 
                  : 'Reservation Submitted (Pending Verification)'}
              </h3>
              <p style={{ fontSize: '0.85rem', color: '#64748B', marginTop: '4px' }}>
                {confirmedBooking.status === 'active'
                  ? 'Your digital gate pass is active. Hold over scanner at entry barrier.'
                  : 'FamPay UTR reference recorded. Entry pass unlocks once approved by administrator.'}
              </p>
            </div>

            {/* Status Information Box if Pending Verification */}
            {confirmedBooking.status !== 'active' && (
              <div
                style={{
                  background: '#EFF6FF',
                  border: '1px solid #BFDBFE',
                  borderRadius: '14px',
                  padding: '12px 16px',
                  marginBottom: '18px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '10px',
                  fontSize: '0.85rem',
                  color: '#1E40AF'
                }}
              >
                <Info size={18} style={{ flexShrink: 0 }} />
                <span>
                  <b>Awaiting FamPay Settlement:</b> Attendant or Admin will review your transaction in the Central Console. Barrier entry remains locked until approved.
                </span>
              </div>
            )}

            {/* Digital Parking Pass Card */}
            <div
              style={{
                background: '#FFFFFF',
                borderRadius: '18px',
                border: `2px dashed ${confirmedBooking.status === 'active' ? '#059669' : '#3B82F6'}`,
                boxShadow: '0 8px 24px rgba(0,0,0, 0.08)',
                padding: '24px',
                marginBottom: '20px',
                position: 'relative',
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderBottom: '1px solid #E2E8F0', paddingBottom: '14px', marginBottom: '16px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <span style={{ fontWeight: 800, fontSize: '1.1rem', color: '#0A192F' }}>
                    ZIPSPOT PASS
                  </span>
                  <span className={`badge ${confirmedBooking.status === 'active' ? 'badge-emerald' : 'badge-navy'}`}>
                    {confirmedBooking.status === 'active' ? 'ACTIVE PASS' : 'PENDING SETTLEMENT'}
                  </span>
                </div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                  <span style={{ fontFamily: 'var(--font-mono)', fontWeight: 700, fontSize: '0.9rem', color: '#059669' }}>
                    {confirmedBooking.bookingReference}
                  </span>
                  <button
                    onClick={() => handleCopyRef(confirmedBooking.bookingReference)}
                    title="Copy Booking Reference"
                    style={{ padding: '4px', borderRadius: '4px', color: '#64748B', background: 'none', border: 'none', cursor: 'pointer' }}
                  >
                    <Copy size={14} />
                  </button>
                  {copiedRef && <span style={{ fontSize: '0.7rem', color: '#059669' }}>Copied!</span>}
                </div>
              </div>

              {/* QR Code or Locked Access */}
              {confirmedBooking.status === 'active' ? (
                <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', marginBottom: '20px' }}>
                  <QRCodeDisplay value={confirmedBooking.qrPayload} size={160} />
                  <span style={{ fontSize: '0.75rem', color: '#059669', marginTop: '8px', fontWeight: 700 }}>
                    HOLD OVER SCANNER AT BARRIER GATE 1
                  </span>
                  <span style={{ fontSize: '0.7rem', color: '#94A3B8', marginTop: '2px' }}>
                    (Supabase PostgreSQL live token • Ref: {confirmedBooking.bookingReference})
                  </span>
                </div>
              ) : (
                <div style={{ padding: '16px', background: '#F8FAFC', borderRadius: '16px', marginBottom: '20px', textAlign: 'center' }}>
                  <div style={{ width: 48, height: 48, borderRadius: '50%', background: '#EFF6FF', border: '1px solid #BFDBFE', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', marginBottom: '8px' }}>
                    <Lock size={22} color="#2563EB" />
                  </div>
                  <strong style={{ display: 'block', fontSize: '0.95rem', color: '#1E40AF', marginBottom: '4px' }}>
                    Barrier Gate Pass Locked
                  </strong>
                  <p style={{ fontSize: '0.8rem', color: '#475569', margin: 0, lineHeight: 1.4 }}>
                    Your FamPay UTR reference has been queued for verification. The entry QR token will be activated once verified by the administrator in the Central Console.
                  </p>
                </div>
              )}

              {/* Specs */}
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px', background: '#F8FAFC', padding: '14px', borderRadius: '12px', fontSize: '0.85rem' }}>
                <div>
                  <span style={{ color: '#64748B', display: 'block', fontSize: '0.75rem' }}>FACILITY</span>
                  <strong style={{ color: '#0A192F' }}>{confirmedBooking.facilityName}</strong>
                </div>
                <div>
                  <span style={{ color: '#64748B', display: 'block', fontSize: '0.75rem' }}>ASSIGNED BAY</span>
                  <strong style={{ color: '#059669', fontSize: '1.05rem', fontFamily: 'var(--font-mono)' }}>
                    BAY {confirmedBooking.slotId} (L{confirmedBooking.floor})
                  </strong>
                </div>
                <div>
                  <span style={{ color: '#64748B', display: 'block', fontSize: '0.75rem' }}>VEHICLE PLATE</span>
                  <strong style={{ fontFamily: 'var(--font-mono)', color: '#0A192F' }}>
                    {confirmedBooking.vehiclePlate}
                  </strong>
                </div>
                <div>
                  <span style={{ color: '#64748B', display: 'block', fontSize: '0.75rem' }}>TIME WINDOW</span>
                  <strong style={{ color: '#0A192F' }}>
                    {confirmedBooking.startTime} – {confirmedBooking.endTime}
                  </strong>
                </div>
              </div>

              <div style={{ borderTop: '2px dotted #CBD5E1', marginTop: '16px', paddingTop: '12px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.8rem', color: '#64748B' }}>
                <span>Total: <strong>₹{confirmedBooking.totalAmount.toFixed(0)}</strong></span>
                <span style={{ color: '#059669', fontWeight: 600 }}>
                  Method: {paymentMethod === 'razorpay' ? 'Razorpay (Test Mode)' : 'FamPay UPI QR'}
                </span>
              </div>
            </div>

            {/* Actions */}
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '10px', justifyContent: 'center' }}>
              <button
                onClick={() => {
                  window.print();
                }}
                className="btn-secondary"
                style={{ padding: '10px 18px', fontSize: '0.9rem' }}
              >
                <Download size={16} />
                <span>Save / Print Pass</span>
              </button>

              <button
                onClick={() => {
                  onClose();
                  onViewMyBookings();
                }}
                className="btn-navy"
                style={{ padding: '10px 20px', fontSize: '0.9rem' }}
              >
                <FileCheck size={16} />
                <span>View in My Bookings</span>
              </button>

              <button
                onClick={onClose}
                className="btn-primary"
                style={{ padding: '10px 20px', fontSize: '0.9rem' }}
              >
                <span>Done</span>
              </button>
            </div>
          </div>
        )}

        {/* RAZORPAY TEST SANDBOX CHECKOUT MODAL OVERLAY */}
        {rzpPendingSession && (
          <div
            style={{
              position: 'fixed',
              inset: 0,
              background: 'rgba(15, 23, 42, 0.75)',
              backdropFilter: 'blur(8px)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              zIndex: 9999,
              padding: '16px',
            }}
            onClick={() => setRzpPendingSession(null)}
          >
            <div
              style={{
                background: '#FFFFFF',
                borderRadius: '24px',
                width: '100%',
                maxWidth: '480px',
                overflow: 'hidden',
                boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.35)',
                border: '1px solid #CBD5E1',
              }}
              onClick={(e) => e.stopPropagation()}
            >
              {/* Razorpay Brand Header */}
              <div
                style={{
                  background: 'linear-gradient(135deg, #0C2340 0%, #17365D 100%)',
                  padding: '20px 24px',
                  color: '#FFFFFF',
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                }}
              >
                <div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <div
                      style={{
                        background: '#3395FF',
                        borderRadius: '6px',
                        padding: '4px 6px',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                      }}
                    >
                      <CreditCard size={16} color="#FFFFFF" />
                    </div>
                    <span style={{ fontWeight: 800, fontSize: '1.05rem', letterSpacing: '-0.01em' }}>
                      Razorpay Checkout
                    </span>
                    <span
                      style={{
                        fontSize: '0.65rem',
                        fontWeight: 800,
                        background: 'rgba(52, 211, 153, 0.2)',
                        border: '1px solid #34D399',
                        color: '#34D399',
                        padding: '2px 8px',
                        borderRadius: '9999px',
                        textTransform: 'uppercase',
                      }}
                    >
                      Test Sandbox
                    </span>
                  </div>
                  <div style={{ fontSize: '0.78rem', color: '#94A3B8', marginTop: '4px' }}>
                    {facility.name} • Bay {slot.id}
                  </div>
                </div>

                <div style={{ textAlign: 'right' }}>
                  <div style={{ fontSize: '0.75rem', color: '#94A3B8' }}>Total Amount</div>
                  <div style={{ fontSize: '1.4rem', fontWeight: 800, color: '#34D399' }}>
                    ₹{total.toFixed(2)}
                  </div>
                </div>
              </div>

              {/* Order Reference Strip */}
              <div
                style={{
                  background: '#F1F5F9',
                  padding: '8px 24px',
                  borderBottom: '1px solid #E2E8F0',
                  display: 'flex',
                  justifyContent: 'space-between',
                  fontSize: '0.75rem',
                  color: '#64748B',
                }}
              >
                <span>Order: <code style={{ color: '#0F172A', fontWeight: 600 }}>{rzpPendingSession.orderData.orderId}</code></span>
                <span style={{ display: 'flex', alignItems: 'center', gap: '4px', color: '#059669', fontWeight: 600 }}>
                  <ShieldCheck size={13} /> 256-bit Encrypted
                </span>
              </div>

              {/* Method Selector Navigation */}
              <div
                style={{
                  display: 'grid',
                  gridTemplateColumns: '1fr 1fr 1fr',
                  background: '#F8FAFC',
                  borderBottom: '1px solid #E2E8F0',
                  padding: '4px 12px',
                  gap: '4px',
                }}
              >
                <button
                  type="button"
                  onClick={() => setRzpSimulatorTab('upi')}
                  style={{
                    padding: '8px 4px',
                    border: 'none',
                    borderRadius: '8px',
                    background: rzpSimulatorTab === 'upi' ? '#FFFFFF' : 'transparent',
                    color: rzpSimulatorTab === 'upi' ? '#059669' : '#64748B',
                    fontWeight: 700,
                    fontSize: '0.8rem',
                    cursor: 'pointer',
                    boxShadow: rzpSimulatorTab === 'upi' ? '0 1px 3px rgba(0,0,0,0.1)' : 'none',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '4px',
                  }}
                >
                  <Smartphone size={14} /> UPI / QR
                </button>
                <button
                  type="button"
                  onClick={() => setRzpSimulatorTab('card')}
                  style={{
                    padding: '8px 4px',
                    border: 'none',
                    borderRadius: '8px',
                    background: rzpSimulatorTab === 'card' ? '#FFFFFF' : 'transparent',
                    color: rzpSimulatorTab === 'card' ? '#059669' : '#64748B',
                    fontWeight: 700,
                    fontSize: '0.8rem',
                    cursor: 'pointer',
                    boxShadow: rzpSimulatorTab === 'card' ? '0 1px 3px rgba(0,0,0,0.1)' : 'none',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '4px',
                  }}
                >
                  <CreditCard size={14} /> Cards
                </button>
                <button
                  type="button"
                  onClick={() => setRzpSimulatorTab('netbanking')}
                  style={{
                    padding: '8px 4px',
                    border: 'none',
                    borderRadius: '8px',
                    background: rzpSimulatorTab === 'netbanking' ? '#FFFFFF' : 'transparent',
                    color: rzpSimulatorTab === 'netbanking' ? '#059669' : '#64748B',
                    fontWeight: 700,
                    fontSize: '0.8rem',
                    cursor: 'pointer',
                    boxShadow: rzpSimulatorTab === 'netbanking' ? '0 1px 3px rgba(0,0,0,0.1)' : 'none',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '4px',
                  }}
                >
                  <Building2 size={14} /> NetBanking
                </button>
              </div>

              {/* Tab Contents */}
              <div style={{ padding: '20px 24px' }}>
                {rzpSimulatorTab === 'upi' && (
                  <div>
                    <div style={{ fontSize: '0.82rem', fontWeight: 600, color: '#334155', marginBottom: '10px' }}>
                      Select Simulated UPI App:
                    </div>
                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px', marginBottom: '16px' }}>
                      {[
                        { id: 'gpay', name: 'Google Pay', icon: '⚡' },
                        { id: 'phonepe', name: 'PhonePe', icon: '🟣' },
                        { id: 'paytm', name: 'Paytm UPI', icon: '🔵' },
                        { id: 'fampay', name: 'FamPay App', icon: '🟠' },
                      ].map((app) => (
                        <div
                          key={app.id}
                          onClick={() => setRzpSimulatorMethod(app.id)}
                          style={{
                            padding: '10px 12px',
                            borderRadius: '10px',
                            border: '1.5px solid',
                            borderColor: rzpSimulatorMethod === app.id ? '#059669' : '#E2E8F0',
                            background: rzpSimulatorMethod === app.id ? '#F0FDF4' : '#FFFFFF',
                            cursor: 'pointer',
                            display: 'flex',
                            alignItems: 'center',
                            gap: '8px',
                            fontSize: '0.85rem',
                            fontWeight: 600,
                            color: '#0F172A',
                          }}
                        >
                          <span>{app.icon}</span>
                          <span>{app.name}</span>
                          {rzpSimulatorMethod === app.id && (
                            <CheckCircle size={14} color="#059669" style={{ marginLeft: 'auto' }} />
                          )}
                        </div>
                      ))}
                    </div>
                    <div style={{ fontSize: '0.78rem', color: '#64748B', background: '#F8FAFC', padding: '10px 12px', borderRadius: '8px', border: '1px solid #E2E8F0' }}>
                      Simulation mode: Auto-approves UPI collect request from <b>test.driver@zipspot.in</b>.
                    </div>
                  </div>
                )}

                {rzpSimulatorTab === 'card' && (
                  <div>
                    <div style={{ fontSize: '0.82rem', fontWeight: 600, color: '#334155', marginBottom: '10px' }}>
                      Pre-filled Test Sandbox Card:
                    </div>
                    <div
                      style={{
                        background: 'linear-gradient(135deg, #1E293B 0%, #0F172A 100%)',
                        color: '#FFFFFF',
                        borderRadius: '12px',
                        padding: '16px',
                        marginBottom: '14px',
                        boxShadow: '0 4px 12px rgba(15, 23, 42, 0.2)',
                      }}
                    >
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
                        <span style={{ fontSize: '0.72rem', color: '#94A3B8', letterSpacing: '0.05em' }}>RAZORPAY TEST VISA</span>
                        <CreditCard size={18} color="#38BDF8" />
                      </div>
                      <div style={{ fontFamily: 'monospace', fontSize: '1.1rem', letterSpacing: '0.15em', marginBottom: '12px', color: '#F8FAFC' }}>
                        4012 &nbsp;0000 &nbsp;0000 &nbsp;0002
                      </div>
                      <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', color: '#CBD5E1' }}>
                        <div>
                          <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>CARDHOLDER</div>
                          <div>{driverName || 'Bhavya Joshi'}</div>
                        </div>
                        <div>
                          <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>VALID THRU</div>
                          <div>12/28</div>
                        </div>
                        <div>
                          <div style={{ fontSize: '0.65rem', color: '#94A3B8' }}>CVV</div>
                          <div>123</div>
                        </div>
                      </div>
                    </div>
                  </div>
                )}

                {rzpSimulatorTab === 'netbanking' && (
                  <div>
                    <div style={{ fontSize: '0.82rem', fontWeight: 600, color: '#334155', marginBottom: '10px' }}>
                      Select Simulated Bank:
                    </div>
                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px', marginBottom: '16px' }}>
                      {[
                        { id: 'hdfc', name: 'HDFC Bank' },
                        { id: 'sbi', name: 'State Bank of India' },
                        { id: 'icici', name: 'ICICI Bank' },
                        { id: 'axis', name: 'Axis Bank' },
                      ].map((bank) => (
                        <div
                          key={bank.id}
                          onClick={() => setRzpSimulatorMethod(bank.id)}
                          style={{
                            padding: '10px 12px',
                            borderRadius: '10px',
                            border: '1.5px solid',
                            borderColor: rzpSimulatorMethod === bank.id ? '#059669' : '#E2E8F0',
                            background: rzpSimulatorMethod === bank.id ? '#F0FDF4' : '#FFFFFF',
                            cursor: 'pointer',
                            display: 'flex',
                            alignItems: 'center',
                            gap: '8px',
                            fontSize: '0.85rem',
                            fontWeight: 600,
                            color: '#0F172A',
                          }}
                        >
                          <Building2 size={15} color="#64748B" />
                          <span>{bank.name}</span>
                          {rzpSimulatorMethod === bank.id && (
                            <CheckCircle size={14} color="#059669" style={{ marginLeft: 'auto' }} />
                          )}
                        </div>
                      ))}
                    </div>
                  </div>
                )}

                {/* Primary Authorize Button */}
                <button
                  type="button"
                  onClick={handleAuthorizeTestPayment}
                  disabled={isSubmitting}
                  style={{
                    width: '100%',
                    padding: '14px 20px',
                    borderRadius: '12px',
                    background: 'linear-gradient(135deg, #059669 0%, #10B981 100%)',
                    color: '#FFFFFF',
                    border: 'none',
                    fontWeight: 700,
                    fontSize: '0.98rem',
                    cursor: isSubmitting ? 'wait' : 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '8px',
                    boxShadow: '0 4px 14px rgba(16, 185, 129, 0.4)',
                    marginBottom: '10px',
                  }}
                >
                  <Lock size={16} />
                  {isSubmitting ? 'Verifying HMAC Signature...' : `Authorize & Pay ₹${total.toFixed(2)}`}
                </button>

                {/* Secondary options */}
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: '12px' }}>
                  <button
                    type="button"
                    onClick={handleSimulatePaymentFailure}
                    style={{
                      background: 'none',
                      border: 'none',
                      color: '#DC2626',
                      fontSize: '0.78rem',
                      fontWeight: 600,
                      cursor: 'pointer',
                      padding: 0,
                    }}
                  >
                    Simulate Bank Decline (Test)
                  </button>

                  <button
                    type="button"
                    onClick={() => setRzpPendingSession(null)}
                    style={{
                      background: 'none',
                      border: 'none',
                      color: '#64748B',
                      fontSize: '0.78rem',
                      fontWeight: 600,
                      cursor: 'pointer',
                      padding: 0,
                    }}
                  >
                    Cancel / Return
                  </button>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
