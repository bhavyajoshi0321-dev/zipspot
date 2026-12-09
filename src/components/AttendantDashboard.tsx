import React, { useState, useEffect, useRef } from 'react';
import type { ParkingFacility } from '../types';
import { 
  processQrEntry, 
  processQrExit, 
  fetchPendingPayments, 
  verifyPaymentUtr, 
  fetchActiveSessions 
} from '../services/supabase';
import { 
  Scan, 
  LogIn, 
  LogOut, 
  CheckCircle2, 
  AlertCircle, 
  RefreshCw, 
  Car, 
  X,
  FileCheck2,
  Camera,
  Upload
} from 'lucide-react';

interface AttendantDashboardProps {
  isOpen: boolean;
  onClose: () => void;
  facilities: ParkingFacility[];
}

export const AttendantDashboard: React.FC<AttendantDashboardProps> = ({
  isOpen,
  onClose,
  facilities
}) => {
  const [selectedFacilityId, setSelectedFacilityId] = useState<string>(
    facilities[0]?.id || 'fac-1'
  );
  const [tokenInput, setTokenInput] = useState('');
  const [isProcessing, setIsProcessing] = useState(false);
  const [actionResult, setActionResult] = useState<{
    type: 'success' | 'error';
    title: string;
    message: string;
    details?: any;
  } | null>(null);

  // Pending FamPay UTR verification queue
  const [pendingPayments, setPendingPayments] = useState<any[]>([]);
  const [activeSessions, setActiveSessions] = useState<any[]>([]);
  const [verifyingId, setVerifyingId] = useState<string | null>(null);
  const [isCameraScanning, setIsCameraScanning] = useState(false);
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const streamRef = useRef<MediaStream | null>(null);

  const stopCameraScanner = React.useCallback(() => {
    if (streamRef.current) {
      streamRef.current.getTracks().forEach((t) => t.stop());
      streamRef.current = null;
    }
    setIsCameraScanning(false);
  }, []);

  useEffect(() => {
    if (isOpen) return;
    if (streamRef.current) {
      streamRef.current.getTracks().forEach((t) => t.stop());
      streamRef.current = null;
    }
    return () => {
      if (streamRef.current) {
        streamRef.current.getTracks().forEach((t) => t.stop());
        streamRef.current = null;
      }
    };
  }, [isOpen]);

  const handleStartCameraScan = async () => {
    setActionResult(null);
    const BarcodeDetectorCtor = (window as unknown as { BarcodeDetector?: any }).BarcodeDetector;
    if (!BarcodeDetectorCtor) {
      setActionResult({
        type: 'error',
        title: 'QR Camera Detector Unavailable',
        message: 'Your browser does not support native BarcodeDetector. Enter the booking reference manually or upload a QR image.',
      });
      return;
    }

    try {
      const stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: 'environment' } });
      streamRef.current = stream;
      setIsCameraScanning(true);
      const detector = new BarcodeDetectorCtor({ formats: ['qr_code'] });

      setTimeout(() => {
        if (videoRef.current) {
          videoRef.current.srcObject = stream;
          videoRef.current.play().catch(() => {});
        }
      }, 60);

      const pollFrame = async () => {
        if (!streamRef.current) return;
        if (videoRef.current && videoRef.current.readyState >= 2) {
          try {
            const codes = await detector.detect(videoRef.current);
            if (codes && codes.length > 0 && codes[0].rawValue) {
              setTokenInput(codes[0].rawValue);
              stopCameraScanner();
              setActionResult({
                type: 'success',
                title: 'QR Code Scanned',
                message: `Captured pass token: ${codes[0].rawValue}. Click Validate Entry to open barrier.`,
              });
              return;
            }
          } catch {
            // ignore transient frame read errors
          }
        }
        requestAnimationFrame(pollFrame);
      };
      requestAnimationFrame(pollFrame);
    } catch {
      stopCameraScanner();
      setActionResult({
        type: 'error',
        title: 'Camera Access Denied',
        message: 'Allow camera permission or enter the booking reference manually.',
      });
    }
  };

  const handleQrImageUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    e.target.value = '';
    if (!file) return;
    const BarcodeDetectorCtor = (window as unknown as { BarcodeDetector?: any }).BarcodeDetector;
    if (!BarcodeDetectorCtor) {
      setActionResult({
        type: 'error',
        title: 'QR Decoder Unavailable',
        message: 'Native BarcodeDetector is unavailable in this browser. Paste the booking reference directly.',
      });
      return;
    }
    try {
      const bitmap = await createImageBitmap(file);
      const detector = new BarcodeDetectorCtor({ formats: ['qr_code'] });
      const codes = await detector.detect(bitmap);
      if (codes && codes.length > 0 && codes[0].rawValue) {
        setTokenInput(codes[0].rawValue);
        setActionResult({
          type: 'success',
          title: 'QR Image Decoded',
          message: `Loaded token ${codes[0].rawValue}. Click Validate Entry to check in.`,
        });
      } else {
        setActionResult({
          type: 'error',
          title: 'No QR Found',
          message: 'Could not detect a valid QR code in the uploaded image.',
        });
      }
    } catch {
      setActionResult({
        type: 'error',
        title: 'Image Scan Failed',
        message: 'Could not read the selected image file.',
      });
    }
  };

  const selectedFacility = facilities.find(f => f.id === selectedFacilityId) || facilities[0];

  const refreshData = React.useCallback(async () => {
    const payments = await fetchPendingPayments();
    setPendingPayments(payments);
    const sessions = await fetchActiveSessions(selectedFacilityId);
    setActiveSessions(sessions);
  }, [selectedFacilityId]);

  useEffect(() => {
    if (!isOpen) return;
    let isMounted = true;
    const load = async () => {
      const [payments, sessions] = await Promise.all([
        fetchPendingPayments(),
        fetchActiveSessions(selectedFacilityId),
      ]);
      if (isMounted) {
        setPendingPayments(payments);
        setActiveSessions(sessions);
      }
    };
    load();
    return () => {
      isMounted = false;
    };
  }, [isOpen, selectedFacilityId]);

  // Handle Barrier Entry
  const handleProcessEntry = async () => {
    if (!tokenInput.trim()) {
      setActionResult({
        type: 'error',
        title: 'Input Missing',
        message: 'Please scan QR or enter a valid booking reference (e.g., ZIP-2026-8842).'
      });
      return;
    }

    setIsProcessing(true);
    setActionResult(null);

    const res = await processQrEntry(tokenInput.trim(), selectedFacilityId);
    setIsProcessing(false);

    if (res.success) {
      setActionResult({
        type: 'success',
        title: 'Barrier Opened — Entry Approved',
        message: `Vehicle ${res.vehiclePlate} authorized for Bay ${res.slotCode}. Barrier arm lifted.`,
        details: res
      });
      setTokenInput('');
      refreshData();
    } else {
      setActionResult({
        type: 'error',
        title: 'Entry Rejected',
        message: res.error || 'Invalid QR token, wrong facility, or slot already occupied.'
      });
    }
  };

  // Handle Barrier Exit
  const handleProcessExit = async (sessionId?: string) => {
    const targetSessionId = sessionId || activeSessions[0]?.id;
    if (!targetSessionId) {
      setActionResult({
        type: 'error',
        title: 'No Session Found',
        message: 'No active parked vehicle found for exit processing.'
      });
      return;
    }

    setIsProcessing(true);
    setActionResult(null);

    const res = await processQrExit(targetSessionId);
    setIsProcessing(false);

    if (res.success) {
      setActionResult({
        type: 'success',
        title: 'Barrier Opened — Exit Cleared',
        message: res.overtimeMinutes && res.overtimeMinutes > 0
          ? `Overtime: ${res.overtimeMinutes} mins. Additional fee ₹${res.overtimeAmount}. Slot released.`
          : 'Vehicle checked out on schedule. Slot released back to available inventory.',
        details: res
      });
      refreshData();
    } else {
      setActionResult({
        type: 'error',
        title: 'Exit Failed',
        message: res.error || 'Could not complete session exit.'
      });
    }
  };

  // Attendant approves FamPay UTR reference
  const handleApproveUtr = async (paymentId: string, utrNumber: string) => {
    setVerifyingId(paymentId);
    const res = await verifyPaymentUtr(paymentId, utrNumber || 'MANUAL-ATTENDANT-VERIFIED');
    setVerifyingId(null);
    if (res.success) {
      setPendingPayments(prev => prev.filter(p => p.id !== paymentId));
      setActionResult({
        type: 'success',
        title: 'FamPay UTR Approved',
        message: `Transaction verified against FamPay merchant statement. Reservation confirmed.`
      });
    } else {
      setActionResult({
        type: 'error',
        title: 'Approval Failed',
        message: res.error || 'Failed to verify transaction reference.'
      });
    }
  };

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
          maxWidth: '860px',
          maxHeight: '90vh',
          display: 'flex',
          flexDirection: 'column',
          overflow: 'hidden',
          boxShadow: '0 25px 50px -12px rgba(18, 24, 32, 0.25)',
          border: '1px solid #E2E8F0'
        }}
      >
        {/* Terminal Header */}
        <div
          style={{
            padding: '20px 28px',
            borderBottom: '1px solid #E2E8F0',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            background: 'linear-gradient(180deg, #121820 0%, #1A2430 100%)',
            color: '#FFFFFF'
          }}
        >
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '4px' }}>
              <span
                style={{
                  padding: '3px 10px',
                  borderRadius: '9999px',
                  background: 'rgba(5, 150, 105, 0.3)',
                  color: '#34D399',
                  fontSize: '0.75rem',
                  fontWeight: 700,
                  textTransform: 'uppercase'
                }}
              >
                Barrier Control Terminal
              </span>
              <span style={{ fontSize: '0.85rem', color: '#94A3B8' }}>Attendant Console</span>
            </div>
            <h2 style={{ fontSize: '1.4rem', fontWeight: 800, color: '#FFFFFF', margin: 0, letterSpacing: '-0.02em' }}>
              ZipSpot Barrier Attendant
            </h2>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <button
              onClick={refreshData}
              title="Refresh Queue"
              style={{
                background: 'rgba(255,255,255,0.1)',
                border: 'none',
                width: 36,
                height: 36,
                borderRadius: '50%',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                cursor: 'pointer',
                color: '#FFFFFF'
              }}
            >
              <RefreshCw size={16} />
            </button>
            <button
              onClick={onClose}
              style={{
                background: 'rgba(255,255,255,0.1)',
                border: 'none',
                width: 36,
                height: 36,
                borderRadius: '50%',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                cursor: 'pointer',
                color: '#FFFFFF'
              }}
            >
              <X size={18} />
            </button>
          </div>
        </div>

        {/* Facility Selector Bar */}
        <div style={{ padding: '14px 28px', background: '#F8FAFC', borderBottom: '1px solid #E2E8F0', display: 'flex', alignItems: 'center', gap: '16px', flexWrap: 'wrap' }}>
          <label htmlFor="attendant-facility-select" style={{ fontSize: '0.85rem', fontWeight: 700, color: '#475569' }}>
            Stationed Facility:
          </label>
          <select
            id="attendant-facility-select"
            name="attendant-facility-select"
            value={selectedFacilityId}
            onChange={(e) => setSelectedFacilityId(e.target.value)}
            style={{
              padding: '8px 14px',
              borderRadius: '10px',
              border: '1px solid #CBD5E1',
              fontWeight: 600,
              fontSize: '0.9rem',
              color: '#0F172A',
              background: '#FFFFFF'
            }}
          >
            {facilities.map(f => (
              <option key={f.id} value={f.id}>
                {f.name} ({f.city}) — {f.availableSlots} Open Bays
              </option>
            ))}
          </select>
        </div>

        {/* Content Body */}
        <div style={{ padding: '24px 28px', overflowY: 'auto', flex: 1 }}>
          {/* Action Result Notification */}
          {actionResult && (
            <div
              style={{
                padding: '16px 20px',
                borderRadius: '16px',
                marginBottom: '20px',
                background: actionResult.type === 'success' ? '#F0FDF4' : '#FEF2F2',
                border: `1px solid ${actionResult.type === 'success' ? '#BBF7D0' : '#FECACA'}`,
                display: 'flex',
                alignItems: 'flex-start',
                gap: '12px'
              }}
            >
              {actionResult.type === 'success' ? (
                <CheckCircle2 size={20} color="#16A34A" style={{ marginTop: '2px', flexShrink: 0 }} />
              ) : (
                <AlertCircle size={20} color="#DC2626" style={{ marginTop: '2px', flexShrink: 0 }} />
              )}
              <div style={{ flex: 1 }}>
                <h4 style={{ fontSize: '0.95rem', fontWeight: 700, color: actionResult.type === 'success' ? '#166534' : '#991B1B', margin: '0 0 4px 0' }}>
                  {actionResult.title}
                </h4>
                <p style={{ fontSize: '0.85rem', color: actionResult.type === 'success' ? '#15803D' : '#B91C1C', margin: 0 }}>
                  {actionResult.message}
                </p>
              </div>
              <button
                onClick={() => setActionResult(null)}
                style={{ background: 'transparent', border: 'none', cursor: 'pointer', color: '#94A3B8' }}
              >
                <X size={16} />
              </button>
            </div>
          )}

          {/* Barrier Scanner Input Block */}
          <div
            style={{
              background: '#F8FAFC',
              border: '1px solid #E2E8F0',
              borderRadius: '20px',
              padding: '24px',
              marginBottom: '24px'
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: '12px', marginBottom: '14px', flexWrap: 'wrap' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                <Scan size={20} color="#059669" />
                <h3 style={{ fontSize: '1.1rem', fontWeight: 800, color: '#121820', margin: 0 }}>
                  ALPR / QR Gate Validation
                </h3>
              </div>

              {/* Animated SVG Smart Gate Barrier */}
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '10px',
                  background: '#0F172A',
                  padding: '6px 12px',
                  borderRadius: '12px',
                  border: `1px solid ${actionResult?.type === 'success' ? '#10B981' : '#334155'}`,
                }}
              >
                <svg width="88" height="36" viewBox="0 0 140 72" aria-hidden="true">
                  {/* Pedestal */}
                  <rect x="10" y="42" width="28" height="28" rx="4" fill="#1E293B" stroke="#475569" strokeWidth="2" />
                  <circle
                    cx="24"
                    cy="50"
                    r="4"
                    fill={actionResult?.type === 'success' ? '#10B981' : actionResult?.type === 'error' ? '#EF4444' : '#F59E0B'}
                  />
                  {/* Pivoting Boom Arm */}
                  <g className={`barrier-arm ${actionResult?.type === 'success' ? 'open' : ''}`}>
                    <rect x="24" y="54" width="102" height="7" rx="3.5" fill="#F8FAFC" />
                    <rect x="44" y="54" width="14" height="7" fill="#EF4444" />
                    <rect x="74" y="54" width="14" height="7" fill="#EF4444" />
                    <rect x="104" y="54" width="14" height="7" fill="#EF4444" />
                    <circle cx="24" cy="57.5" r="5" fill="#10B981" />
                  </g>
                </svg>
                <span style={{ fontSize: '0.72rem', fontWeight: 700, fontFamily: 'var(--font-mono)', color: actionResult?.type === 'success' ? '#34D399' : '#94A3B8' }}>
                  {actionResult?.type === 'success' ? 'GATE OPEN' : 'GATE LOCKED'}
                </span>
              </div>
            </div>

            <div style={{ display: 'flex', gap: '12px', marginBottom: '12px', flexWrap: 'wrap' }}>
              <input
                id="attendant-qr-token"
                name="attendant-qr-token"
                aria-label="Scan gate pass QR or enter booking reference"
                type="text"
                placeholder="Scan gate pass QR or enter Booking Ref (e.g. ZIP-2026-8842)"
                value={tokenInput}
                onChange={(e) => setTokenInput(e.target.value)}
                style={{
                  flex: '1 1 300px',
                  padding: '12px 16px',
                  borderRadius: '12px',
                  border: '1px solid #CBD5E1',
                  fontFamily: 'monospace',
                  fontWeight: 700,
                  fontSize: '0.95rem'
                }}
              />

              <button
                onClick={handleProcessEntry}
                disabled={isProcessing}
                style={{
                  padding: '12px 20px',
                  borderRadius: '12px',
                  background: '#059669',
                  color: '#FFFFFF',
                  border: 'none',
                  fontWeight: 700,
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '8px',
                  cursor: isProcessing ? 'wait' : 'pointer'
                }}
              >
                <LogIn size={18} />
                Validate Entry
              </button>
            </div>

            {/* Quick Demo Pre-fills */}
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
              <span style={{ fontSize: '0.75rem', color: '#64748B', fontWeight: 600 }}>Quick Test:</span>
              <button
                type="button"
                onClick={() => setTokenInput('ZIP-2026-8842')}
                style={{
                  fontSize: '0.75rem',
                  padding: '4px 8px',
                  borderRadius: '6px',
                  background: '#FFFFFF',
                  border: '1px solid #CBD5E1',
                  cursor: 'pointer',
                  fontFamily: 'monospace'
                }}
              >
                Ref: ZIP-2026-8842
              </button>
              <button
                type="button"
                onClick={() => setTokenInput('GJ-03-ER-4092')}
                style={{
                  fontSize: '0.75rem',
                  padding: '4px 8px',
                  borderRadius: '6px',
                  background: '#FFFFFF',
                  border: '1px solid #CBD5E1',
                  cursor: 'pointer',
                  fontFamily: 'monospace'
                }}
              >
                Plate: GJ-03-ER-4092
              </button>

              <button
                type="button"
                onClick={isCameraScanning ? stopCameraScanner : handleStartCameraScan}
                style={{
                  fontSize: '0.75rem',
                  padding: '4px 10px',
                  borderRadius: '6px',
                  background: isCameraScanning ? '#FEE2E2' : '#ECFDF5',
                  color: isCameraScanning ? '#DC2626' : '#059669',
                  border: `1px solid ${isCameraScanning ? '#FCA5A5' : '#A7F3D0'}`,
                  cursor: 'pointer',
                  fontWeight: 700,
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '4px',
                }}
              >
                <Camera size={13} />
                <span>{isCameraScanning ? 'Stop Camera' : 'Camera QR Scan'}</span>
              </button>

              <label
                htmlFor="attendant-qr-file"
                style={{
                  fontSize: '0.75rem',
                  padding: '4px 10px',
                  borderRadius: '6px',
                  background: '#FFFFFF',
                  color: '#334155',
                  border: '1px solid #CBD5E1',
                  cursor: 'pointer',
                  fontWeight: 600,
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '4px',
                }}
              >
                <Upload size={13} />
                <span>Upload QR</span>
                <input
                  id="attendant-qr-file"
                  name="attendant-qr-file"
                  type="file"
                  accept="image/*"
                  onChange={handleQrImageUpload}
                  style={{ display: 'none' }}
                />
              </label>
            </div>

            {isOpen && isCameraScanning && (
              <div style={{ marginTop: '12px', borderRadius: '12px', overflow: 'hidden', border: '2px solid #10B981', background: '#0F172A', maxWidth: '340px' }}>
                <video ref={videoRef} muted playsInline style={{ width: '100%', display: 'block', maxHeight: '220px', objectFit: 'cover' }} />
              </div>
            )}
          </div>

          {/* FamPay UTR Verification Queue */}
          <div style={{ marginBottom: '24px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <FileCheck2 size={18} color="#059669" />
                <h3 style={{ fontSize: '1.05rem', fontWeight: 800, color: '#121820', margin: 0 }}>
                  FamPay UTR Verification Queue ({pendingPayments.length})
                </h3>
              </div>
              <span style={{ fontSize: '0.8rem', color: '#64748B' }}>
                Official Merchant: <strong style={{ color: '#0F172A' }}>{import.meta.env.VITE_FAMPAY_UPI_ID || 'merchant@upi'}</strong>
              </span>
            </div>

            {pendingPayments.length === 0 ? (
              <div style={{ padding: '20px', border: '1px dashed #CBD5E1', borderRadius: '16px', textAlign: 'center', color: '#64748B', fontSize: '0.9rem' }}>
                No pending FamPay transactions awaiting verification.
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                {pendingPayments.map((p) => (
                  <div
                    key={p.id}
                    style={{
                      border: '1px solid #E2E8F0',
                      borderRadius: '14px',
                      padding: '14px 18px',
                      background: '#FFFFFF',
                      display: 'flex',
                      flexWrap: 'wrap',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      gap: '12px'
                    }}
                  >
                    <div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '4px' }}>
                        <span style={{ fontFamily: 'monospace', fontWeight: 800, color: '#059669', fontSize: '0.9rem' }}>
                          UTR: {p.utr_number || 'Awaiting Input'}
                        </span>
                        <span style={{ fontSize: '0.75rem', padding: '2px 8px', background: '#FEF3C7', color: '#B45309', borderRadius: '9999px', fontWeight: 700 }}>
                          PENDING UTR
                        </span>
                      </div>
                      <p style={{ fontSize: '0.85rem', color: '#475569', margin: 0 }}>
                        Amount: <strong style={{ color: '#0F172A' }}>₹{Number(p.amount).toFixed(2)}</strong> • Ref: {p.reservations?.booking_reference || p.provider_reference} • Plate: {p.reservations?.vehicle_plate || 'N/A'}
                      </p>
                    </div>

                    <button
                      onClick={() => handleApproveUtr(p.id, p.utr_number || 'VERIFIED-BY-ATTENDANT')}
                      disabled={verifyingId === p.id}
                      style={{
                        padding: '8px 16px',
                        borderRadius: '10px',
                        background: '#10B981',
                        color: '#FFFFFF',
                        border: 'none',
                        fontWeight: 700,
                        fontSize: '0.85rem',
                        cursor: 'pointer'
                      }}
                    >
                      {verifyingId === p.id ? 'Verifying...' : 'Approve UTR & Confirm'}
                    </button>
                  </div>
                ))}
              </div>
            )}
          </div>

          {/* Active Parking Sessions (Vehicles Currently Parked) */}
          <div>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Car size={18} color="#059669" />
                <h3 style={{ fontSize: '1.05rem', fontWeight: 800, color: '#121820', margin: 0 }}>
                  Active Parked Vehicles ({activeSessions.length})
                </h3>
              </div>
            </div>

            {activeSessions.length === 0 ? (
              <div style={{ padding: '20px', border: '1px dashed #CBD5E1', borderRadius: '16px', textAlign: 'center', color: '#64748B', fontSize: '0.9rem' }}>
                No active parked sessions in {selectedFacility.name}.
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                {activeSessions.map((s) => (
                  <div
                    key={s.id}
                    style={{
                      border: '1px solid #E2E8F0',
                      borderRadius: '14px',
                      padding: '14px 18px',
                      background: '#FFFFFF',
                      display: 'flex',
                      flexWrap: 'wrap',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      gap: '12px'
                    }}
                  >
                    <div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '4px' }}>
                        <span style={{ fontFamily: 'monospace', fontWeight: 800, color: '#1E293B', fontSize: '1rem' }}>
                          {s.vehicle_plate}
                        </span>
                        <span style={{ fontSize: '0.8rem', fontWeight: 700, color: '#059669' }}>
                          Bay {s.slot_code}
                        </span>
                      </div>
                      <p style={{ fontSize: '0.85rem', color: '#64748B', margin: 0 }}>
                        Entered: {new Date(s.entry_time).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })} • Facility: {s.facilities?.name || selectedFacility.name}
                      </p>
                    </div>

                    <button
                      onClick={() => handleProcessExit(s.id)}
                      disabled={isProcessing}
                      style={{
                        padding: '8px 16px',
                        borderRadius: '10px',
                        background: '#0F172A',
                        color: '#FFFFFF',
                        border: 'none',
                        fontWeight: 700,
                        fontSize: '0.85rem',
                        cursor: 'pointer',
                        display: 'inline-flex',
                        alignItems: 'center',
                        gap: '6px'
                      }}
                    >
                      <LogOut size={15} />
                      Process Exit & Lift Barrier
                    </button>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
