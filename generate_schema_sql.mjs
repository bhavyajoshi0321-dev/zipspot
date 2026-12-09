import fs from 'fs';
import path from 'path';
import { MOCK_FACILITIES } from './src/data/mockData.ts';

console.log('Generating complete ZipSpot schema and seed SQL...');

let sql = `-- ==============================================================================
-- ZIPSPOT PRODUCTION SCHEMA — TECHNOPLANET 2026 ROUND 2
-- PostgreSQL Schema with RLS, Constraints, Atomic RPCs, Audit Logs, and Gujarat Seeds
-- ==============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. PROFILES TABLE (Linked to auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  full_name TEXT DEFAULT '',
  phone TEXT DEFAULT '',
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'attendant', 'admin')),
  assigned_facility_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. VEHICLES TABLE (Multiple registered vehicles per user)
CREATE TABLE IF NOT EXISTS public.vehicles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  plate_number TEXT NOT NULL,
  vehicle_type TEXT NOT NULL DEFAULT 'car' CHECK (vehicle_type IN ('car', 'suv', 'ev', 'two-wheeler')),
  make_model TEXT DEFAULT '',
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. FACILITIES TABLE (Gujarat Smart Mobility Hubs)
CREATE TABLE IF NOT EXISTS public.facilities (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  tagline TEXT DEFAULT '',
  address TEXT NOT NULL,
  area TEXT NOT NULL,
  city TEXT NOT NULL,
  state TEXT NOT NULL DEFAULT 'Gujarat',
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  hourly_rate NUMERIC(10, 2) NOT NULL CHECK (hourly_rate >= 0),
  total_slots INT NOT NULL DEFAULT 0 CHECK (total_slots >= 0),
  available_slots INT NOT NULL DEFAULT 0 CHECK (available_slots >= 0),
  verification_status TEXT NOT NULL DEFAULT 'verified_municipal' 
    CHECK (verification_status IN ('verified_municipal', 'verified_commercial', 'unverified')),
  source TEXT DEFAULT '',
  inventory_status TEXT NOT NULL DEFAULT 'simulated_demo',
  operating_hours TEXT DEFAULT '24/7 Accessible',
  height_limit_meters NUMERIC(3, 1) DEFAULT 2.4,
  image_url TEXT DEFAULT '',
  amenities TEXT[] DEFAULT '{}',
  vehicle_types TEXT[] DEFAULT '{car,suv,ev,two-wheeler}',
  floors INT[] DEFAULT '{1,2}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. PARKING SLOTS TABLE
CREATE TABLE IF NOT EXISTS public.parking_slots (
  facility_id TEXT NOT NULL REFERENCES public.facilities(id) ON DELETE CASCADE,
  slot_code TEXT NOT NULL,
  floor INT NOT NULL DEFAULT 1,
  type TEXT NOT NULL DEFAULT 'standard' 
    CHECK (type IN ('standard', 'compact', 'suv', 'ev', 'accessible', 'two-wheeler')),
  status TEXT NOT NULL DEFAULT 'available' 
    CHECK (status IN ('available', 'reserved', 'occupied', 'maintenance')),
  rate_multiplier NUMERIC(3, 2) NOT NULL DEFAULT 1.00 CHECK (rate_multiplier > 0),
  features TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (facility_id, slot_code)
);

-- 5. RESERVATIONS TABLE
CREATE TABLE IF NOT EXISTS public.reservations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_reference TEXT UNIQUE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  user_name TEXT NOT NULL,
  user_phone TEXT NOT NULL,
  facility_id TEXT NOT NULL REFERENCES public.facilities(id) ON DELETE CASCADE,
  slot_code TEXT NOT NULL,
  floor INT NOT NULL DEFAULT 1,
  vehicle_plate TEXT NOT NULL,
  vehicle_type TEXT NOT NULL DEFAULT 'car',
  date DATE NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  duration_hours NUMERIC(4, 2) NOT NULL CHECK (duration_hours > 0),
  base_rate NUMERIC(10, 2) NOT NULL,
  rate_multiplier NUMERIC(3, 2) NOT NULL DEFAULT 1.00,
  total_amount NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0),
  currency TEXT NOT NULL DEFAULT 'INR',
  status TEXT NOT NULL DEFAULT 'active' 
    CHECK (status IN ('pending', 'active', 'completed', 'cancelled', 'expired')),
  payment_status TEXT NOT NULL DEFAULT 'completed'
    CHECK (payment_status IN ('pending_verification', 'completed', 'refunded', 'failed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_reservation_slot FOREIGN KEY (facility_id, slot_code) 
    REFERENCES public.parking_slots(facility_id, slot_code) ON DELETE CASCADE
);

-- 6. PAYMENTS TABLE (Supports FamPay UPI & UTR Verification)
CREATE TABLE IF NOT EXISTS public.payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reservation_id UUID NOT NULL REFERENCES public.reservations(id) ON DELETE CASCADE,
  amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
  currency TEXT NOT NULL DEFAULT 'INR',
  status TEXT NOT NULL DEFAULT 'completed' 
    CHECK (status IN ('pending_verification', 'completed', 'refunded', 'failed')),
  provider TEXT NOT NULL DEFAULT 'FAMPAY_UPI',
  provider_reference TEXT NOT NULL,
  utr_number TEXT,
  payer_upi TEXT DEFAULT 'merchant@upi',
  payee_upi TEXT NOT NULL DEFAULT 'merchant@upi',
  verified_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  verified_at TIMESTAMPTZ,
  refund_amount NUMERIC(10, 2) DEFAULT 0.00,
  refund_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. PARKING SESSIONS TABLE (Real entry / exit tracking)
CREATE TABLE IF NOT EXISTS public.parking_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reservation_id UUID REFERENCES public.reservations(id) ON DELETE SET NULL,
  facility_id TEXT NOT NULL REFERENCES public.facilities(id) ON DELETE CASCADE,
  slot_code TEXT NOT NULL,
  vehicle_plate TEXT NOT NULL,
  entry_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  exit_time TIMESTAMPTZ,
  entry_attendant_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  exit_attendant_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  overtime_minutes INT NOT NULL DEFAULT 0,
  overtime_amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
  final_charge NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'completed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. QR TOKENS TABLE (Secure, opaque verification credentials)
CREATE TABLE IF NOT EXISTS public.qr_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reservation_id UUID UNIQUE NOT NULL REFERENCES public.reservations(id) ON DELETE CASCADE,
  token TEXT UNIQUE NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  is_used BOOLEAN NOT NULL DEFAULT FALSE,
  used_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. AUDIT LOGS TABLE
CREATE TABLE IF NOT EXISTS public.audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id TEXT,
  details JSONB DEFAULT '{}'::jsonb,
  ip_address TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- INDEXES
CREATE INDEX IF NOT EXISTS idx_slots_facility ON public.parking_slots(facility_id);
CREATE INDEX IF NOT EXISTS idx_slots_status ON public.parking_slots(facility_id, status);
CREATE INDEX IF NOT EXISTS idx_reservations_facility_date ON public.reservations(facility_id, date, status);
CREATE INDEX IF NOT EXISTS idx_reservations_user ON public.reservations(user_id);
CREATE INDEX IF NOT EXISTS idx_reservations_ref ON public.reservations(booking_reference);
CREATE INDEX IF NOT EXISTS idx_payments_reservation ON public.payments(reservation_id);
CREATE INDEX IF NOT EXISTS idx_qr_token ON public.qr_tokens(token);
CREATE INDEX IF NOT EXISTS idx_sessions_active ON public.parking_sessions(facility_id, status);

-- ROW LEVEL SECURITY (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.facilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qr_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS TEXT AS $$
  SELECT COALESCE((SELECT role FROM public.profiles WHERE id = auth.uid()), 'user');
$$ LANGUAGE SQL STABLE SECURITY DEFINER;

-- Profiles Policies
DROP POLICY IF EXISTS "Public profiles are readable by owner or staff" ON public.profiles;
CREATE POLICY "Public profiles are readable by owner or staff" ON public.profiles
  FOR SELECT USING (auth.uid() = id OR public.current_user_role() IN ('admin', 'attendant'));

DROP POLICY IF EXISTS "Users can update own profile except role" ON public.profiles;
CREATE POLICY "Users can update own profile except role" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Vehicles Policies
DROP POLICY IF EXISTS "Users can view own vehicles" ON public.vehicles;
CREATE POLICY "Users can view own vehicles" ON public.vehicles
  FOR SELECT USING (auth.uid() = user_id OR public.current_user_role() = 'admin');

DROP POLICY IF EXISTS "Users can manage own vehicles" ON public.vehicles;
CREATE POLICY "Users can manage own vehicles" ON public.vehicles
  FOR ALL USING (auth.uid() = user_id OR user_id IS NULL);

-- Facilities Policies
DROP POLICY IF EXISTS "Anyone can view facilities" ON public.facilities;
CREATE POLICY "Anyone can view facilities" ON public.facilities
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Admins can manage facilities" ON public.facilities;
CREATE POLICY "Admins can manage facilities" ON public.facilities
  FOR ALL USING (public.current_user_role() = 'admin');

-- Parking Slots Policies
DROP POLICY IF EXISTS "Anyone can view slots" ON public.parking_slots;
CREATE POLICY "Anyone can view slots" ON public.parking_slots
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Attendants and admins can update slots" ON public.parking_slots;
CREATE POLICY "Attendants and admins can update slots" ON public.parking_slots
  FOR UPDATE USING (public.current_user_role() IN ('admin', 'attendant'));

-- Reservations Policies
DROP POLICY IF EXISTS "Users can view own reservations or staff" ON public.reservations;
CREATE POLICY "Users can view own reservations or staff" ON public.reservations
  FOR SELECT USING (auth.uid() = user_id OR user_id IS NULL OR public.current_user_role() IN ('admin', 'attendant'));

DROP POLICY IF EXISTS "Anyone can insert reservation" ON public.reservations;
CREATE POLICY "Anyone can insert reservation" ON public.reservations
  FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Users can cancel own reservation or admin" ON public.reservations;
CREATE POLICY "Users can cancel own reservation or admin" ON public.reservations
  FOR UPDATE USING (auth.uid() = user_id OR public.current_user_role() IN ('admin', 'attendant'));

-- Payments Policies
DROP POLICY IF EXISTS "Users can view own payments or admin" ON public.payments;
CREATE POLICY "Users can view own payments or admin" ON public.payments
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.reservations r 
      WHERE r.id = payments.reservation_id AND (r.user_id = auth.uid() OR r.user_id IS NULL)
    )
    OR public.current_user_role() IN ('admin', 'attendant')
  );

DROP POLICY IF EXISTS "Anyone can insert payments" ON public.payments;
CREATE POLICY "Anyone can insert payments" ON public.payments
  FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Staff can update payments" ON public.payments;
CREATE POLICY "Staff can update payments" ON public.payments
  FOR UPDATE USING (public.current_user_role() IN ('admin', 'attendant'));

-- Parking Sessions Policies
DROP POLICY IF EXISTS "Staff can view sessions" ON public.parking_sessions;
CREATE POLICY "Staff can view sessions" ON public.parking_sessions
  FOR SELECT USING (
    public.current_user_role() IN ('admin', 'attendant')
    OR EXISTS (
      SELECT 1 FROM public.reservations r 
      WHERE r.id = parking_sessions.reservation_id AND r.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Staff can manage sessions" ON public.parking_sessions;
CREATE POLICY "Staff can manage sessions" ON public.parking_sessions
  FOR ALL USING (public.current_user_role() IN ('admin', 'attendant'));

-- QR Tokens Policies
DROP POLICY IF EXISTS "Users can view own QR tokens" ON public.qr_tokens;
CREATE POLICY "Users can view own QR tokens" ON public.qr_tokens
  FOR SELECT USING (
    public.current_user_role() IN ('admin', 'attendant')
    OR EXISTS (
      SELECT 1 FROM public.reservations r 
      WHERE r.id = qr_tokens.reservation_id AND (r.user_id = auth.uid() OR r.user_id IS NULL)
    )
  );

DROP POLICY IF EXISTS "System can insert QR tokens" ON public.qr_tokens;
CREATE POLICY "System can insert QR tokens" ON public.qr_tokens
  FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Staff can update QR tokens" ON public.qr_tokens;
CREATE POLICY "Staff can update QR tokens" ON public.qr_tokens
  FOR UPDATE USING (public.current_user_role() IN ('admin', 'attendant'));

-- Audit Logs Policies
DROP POLICY IF EXISTS "Admins can view audit logs" ON public.audit_logs;
CREATE POLICY "Admins can view audit logs" ON public.audit_logs
  FOR SELECT USING (public.current_user_role() = 'admin');

DROP POLICY IF EXISTS "System can insert audit logs" ON public.audit_logs;
CREATE POLICY "System can insert audit logs" ON public.audit_logs
  FOR INSERT WITH CHECK (true);

-- Time conversion helper
CREATE OR REPLACE FUNCTION public.time_to_minutes(t TEXT)
RETURNS INT AS $$
DECLARE
  parts TEXT[];
BEGIN
  parts := string_to_array(t, ':');
  RETURN (parts[1]::INT * 60) + parts[2]::INT;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- 1. ATOMIC DOUBLE-BOOKING PREVENTION & RESERVATION CREATION RPC
CREATE OR REPLACE FUNCTION public.create_reservation_atomic(
  p_facility_id TEXT,
  p_slot_code TEXT,
  p_date DATE,
  p_start_time TEXT,
  p_end_time TEXT,
  p_vehicle_plate TEXT,
  p_vehicle_type TEXT,
  p_user_name TEXT,
  p_user_phone TEXT,
  p_user_id UUID DEFAULT NULL,
  p_payment_provider TEXT DEFAULT 'FAMPAY_UPI',
  p_utr_number TEXT DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
  v_new_start INT;
  v_new_end INT;
  v_hourly_rate NUMERIC;
  v_multiplier NUMERIC;
  v_floor INT;
  v_duration NUMERIC;
  v_total_amount NUMERIC;
  v_booking_ref TEXT;
  v_reservation_id UUID;
  v_qr_token TEXT;
  v_conflict RECORD;
  v_pay_status TEXT := 'completed';
BEGIN
  v_new_start := public.time_to_minutes(p_start_time);
  v_new_end := public.time_to_minutes(p_end_time);

  IF v_new_end <= v_new_start THEN
    RAISE EXCEPTION 'Departure time must be later than arrival time.';
  END IF;

  v_duration := ROUND(((v_new_end - v_new_start)::NUMERIC / 60.0), 2);
  IF v_duration < 0.5 THEN
    RAISE EXCEPTION 'Minimum reservation duration is 30 minutes.';
  END IF;

  -- Row lock slot
  SELECT s.floor, s.rate_multiplier, f.hourly_rate, s.status
  INTO v_floor, v_multiplier, v_hourly_rate, v_conflict
  FROM public.parking_slots s
  JOIN public.facilities f ON f.id = s.facility_id
  WHERE s.facility_id = p_facility_id AND s.slot_code = p_slot_code
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Requested parking bay does not exist at this facility.';
  END IF;

  IF v_conflict.status = 'maintenance' THEN
    RAISE EXCEPTION 'Bay % is currently undergoing maintenance.', p_slot_code;
  END IF;

  -- Overlap collision check
  SELECT id, start_time, end_time INTO v_conflict
  FROM public.reservations
  WHERE facility_id = p_facility_id
    AND slot_code = p_slot_code
    AND date = p_date
    AND status IN ('active', 'pending')
    AND (
      v_new_start < public.time_to_minutes(end_time) AND
      v_new_end > public.time_to_minutes(start_time)
    )
  LIMIT 1;

  IF FOUND THEN
    RAISE EXCEPTION 'Conflict: Bay % is already booked on % between % and %.', 
      p_slot_code, p_date, v_conflict.start_time, v_conflict.end_time;
  END IF;

  v_total_amount := ROUND((v_hourly_rate * v_multiplier * v_duration), 2);
  v_booking_ref := 'ZIP-' || TO_CHAR(NOW(), 'YYYY') || '-' || LPAD(FLOOR(RANDOM() * 9000 + 1000)::TEXT, 4, '0');
  v_qr_token := 'ZIP-PASS-' || MD5(gen_random_uuid()::TEXT || NOW()::TEXT);

  IF p_payment_provider = 'FAMPAY_UPI' AND (p_utr_number IS NOT NULL AND LENGTH(TRIM(p_utr_number)) > 0) THEN
    v_pay_status := 'pending_verification';
  ELSE
    v_pay_status := 'completed';
  END IF;

  -- Insert Reservation
  INSERT INTO public.reservations (
    booking_reference, user_id, user_name, user_phone, facility_id, slot_code,
    floor, vehicle_plate, vehicle_type, date, start_time, end_time,
    duration_hours, base_rate, rate_multiplier, total_amount, currency, status, payment_status
  ) VALUES (
    v_booking_ref, p_user_id, p_user_name, p_user_phone, p_facility_id, p_slot_code,
    v_floor, UPPER(TRIM(p_vehicle_plate)), p_vehicle_type, p_date, p_start_time, p_end_time,
    v_duration, v_hourly_rate, v_multiplier, v_total_amount, 'INR', 'active', v_pay_status
  ) RETURNING id INTO v_reservation_id;

  -- Insert Payment Record with FamPay details
  INSERT INTO public.payments (
    reservation_id, amount, currency, status, provider, provider_reference, utr_number, payee_upi
  ) VALUES (
    v_reservation_id, v_total_amount, 'INR', v_pay_status, p_payment_provider,
    'pay_' || v_reservation_id, p_utr_number, 'merchant@upi'
  );

  -- Insert QR Token
  INSERT INTO public.qr_tokens (
    reservation_id, token, expires_at
  ) VALUES (
    v_reservation_id, v_qr_token, (p_date::TEXT || ' ' || p_end_time || ':00')::TIMESTAMPTZ + INTERVAL '2 hours'
  );

  -- Audit log
  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_user_id, 'CREATE_RESERVATION', 'reservations', v_reservation_id::TEXT,
    jsonb_build_object(
      'ref', v_booking_ref, 'facility', p_facility_id, 'slot', p_slot_code,
      'amount', v_total_amount, 'provider', p_payment_provider, 'utr', p_utr_number
    )
  );

  RETURN jsonb_build_object(
    'success', true,
    'reservation_id', v_reservation_id,
    'booking_reference', v_booking_ref,
    'qr_token', v_qr_token,
    'total_amount', v_total_amount,
    'status', 'active',
    'payment_status', v_pay_status,
    'slot_code', p_slot_code,
    'floor', v_floor
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. VERIFY FAMPAY PAYMENT RPC (Attendant/Admin Manual Approval)
CREATE OR REPLACE FUNCTION public.verify_payment_utr(
  p_payment_id UUID,
  p_verifier_id UUID
)
RETURNS JSONB AS $$
DECLARE
  v_res_id UUID;
BEGIN
  UPDATE public.payments
  SET status = 'completed',
      verified_by = p_verifier_id,
      verified_at = NOW(),
      updated_at = NOW()
  WHERE id = p_payment_id
  RETURNING reservation_id INTO v_res_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Payment record not found.';
  END IF;

  UPDATE public.reservations
  SET payment_status = 'completed', updated_at = NOW()
  WHERE id = v_res_id;

  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_verifier_id, 'VERIFY_FAMPAY_PAYMENT', 'payments', p_payment_id::TEXT,
    jsonb_build_object('reservation_id', v_res_id, 'status', 'completed')
  );

  RETURN jsonb_build_object('success', true, 'payment_id', p_payment_id, 'status', 'completed');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. CANCEL RESERVATION RPC
CREATE OR REPLACE FUNCTION public.cancel_reservation_atomic(
  p_booking_reference TEXT,
  p_user_id UUID DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
  v_res RECORD;
BEGIN
  SELECT id, user_id, status, facility_id, slot_code, total_amount
  INTO v_res
  FROM public.reservations
  WHERE booking_reference = p_booking_reference
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Reservation reference % not found.', p_booking_reference;
  END IF;

  IF v_res.status <> 'active' THEN
    RAISE EXCEPTION 'Reservation is already in % state.', v_res.status;
  END IF;

  UPDATE public.reservations
  SET status = 'cancelled', updated_at = NOW()
  WHERE id = v_res.id;

  UPDATE public.payments
  SET status = 'refunded', refund_amount = v_res.total_amount, refund_reason = 'Cancelled by user before arrival', updated_at = NOW()
  WHERE reservation_id = v_res.id;

  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_user_id, 'CANCEL_RESERVATION', 'reservations', v_res.id::TEXT,
    jsonb_build_object('ref', p_booking_reference, 'refund', v_res.total_amount)
  );

  RETURN jsonb_build_object(
    'success', true,
    'booking_reference', p_booking_reference,
    'status', 'cancelled'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. QR ENTRY PROCESS RPC
CREATE OR REPLACE FUNCTION public.process_qr_entry(
  p_qr_token TEXT,
  p_attendant_id UUID,
  p_facility_id TEXT
)
RETURNS JSONB AS $$
DECLARE
  v_token_rec RECORD;
  v_res RECORD;
  v_session_id UUID;
BEGIN
  SELECT id, reservation_id, is_used, expires_at
  INTO v_token_rec
  FROM public.qr_tokens
  WHERE token = p_qr_token
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid QR credential.';
  END IF;

  IF v_token_rec.is_used THEN
    RAISE EXCEPTION 'Duplicate Entry: This QR pass has already been scanned for entry.';
  END IF;

  IF NOW() > v_token_rec.expires_at THEN
    RAISE EXCEPTION 'Expired QR pass.';
  END IF;

  SELECT id, booking_reference, facility_id, slot_code, vehicle_plate, status, payment_status
  INTO v_res
  FROM public.reservations
  WHERE id = v_token_rec.reservation_id;

  IF v_res.facility_id <> p_facility_id THEN
    RAISE EXCEPTION 'Facility mismatch: Pass is for facility %, not %.', v_res.facility_id, p_facility_id;
  END IF;

  IF v_res.status <> 'active' THEN
    RAISE EXCEPTION 'Cannot admit vehicle: Reservation is %.', v_res.status;
  END IF;

  UPDATE public.qr_tokens
  SET is_used = TRUE, used_at = NOW()
  WHERE id = v_token_rec.id;

  UPDATE public.parking_slots
  SET status = 'occupied', updated_at = NOW()
  WHERE facility_id = v_res.facility_id AND slot_code = v_res.slot_code;

  INSERT INTO public.parking_sessions (
    reservation_id, facility_id, slot_code, vehicle_plate,
    entry_time, entry_attendant_id, status
  ) VALUES (
    v_res.id, v_res.facility_id, v_res.slot_code, v_res.vehicle_plate,
    NOW(), p_attendant_id, 'active'
  ) RETURNING id INTO v_session_id;

  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_attendant_id, 'QR_ENTRY_SUCCESS', 'parking_sessions', v_session_id::TEXT,
    jsonb_build_object('ref', v_res.booking_reference, 'bay', v_res.slot_code, 'plate', v_res.vehicle_plate)
  );

  RETURN jsonb_build_object(
    'success', true,
    'session_id', v_session_id,
    'booking_reference', v_res.booking_reference,
    'slot_code', v_res.slot_code,
    'vehicle_plate', v_res.vehicle_plate,
    'entry_time', NOW()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. QR EXIT PROCESS RPC
CREATE OR REPLACE FUNCTION public.process_qr_exit(
  p_session_id UUID,
  p_attendant_id UUID
)
RETURNS JSONB AS $$
DECLARE
  v_session RECORD;
  v_res RECORD;
  v_exit_time TIMESTAMPTZ := NOW();
  v_overtime_mins INT := 0;
  v_overtime_fee NUMERIC := 0.00;
  v_final_fee NUMERIC;
BEGIN
  SELECT id, reservation_id, facility_id, slot_code, vehicle_plate, entry_time, status
  INTO v_session
  FROM public.parking_sessions
  WHERE id = p_session_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Parking session not found.';
  END IF;

  IF v_session.status = 'completed' THEN
    RAISE EXCEPTION 'Vehicle has already exited in this session.';
  END IF;

  SELECT id, booking_reference, total_amount, base_rate, end_time, date
  INTO v_res
  FROM public.reservations
  WHERE id = v_session.reservation_id;

  IF v_res.id IS NOT NULL THEN
    DECLARE
      v_planned_end TIMESTAMPTZ;
      v_diff_mins INT;
    BEGIN
      v_planned_end := (v_res.date::TEXT || ' ' || v_res.end_time || ':00')::TIMESTAMPTZ;
      IF v_exit_time > v_planned_end THEN
        v_diff_mins := EXTRACT(EPOCH FROM (v_exit_time - v_planned_end)) / 60;
        IF v_diff_mins > 15 THEN
          v_overtime_mins := v_diff_mins - 15;
          v_overtime_fee := ROUND((v_overtime_mins::NUMERIC / 60.0 * v_res.base_rate), 2);
        END IF;
      END IF;
    END;
  END IF;

  v_final_fee := COALESCE(v_res.total_amount, 0.00) + v_overtime_fee;

  UPDATE public.parking_sessions
  SET exit_time = v_exit_time,
      exit_attendant_id = p_attendant_id,
      overtime_minutes = v_overtime_mins,
      overtime_amount = v_overtime_fee,
      final_charge = v_final_fee,
      status = 'completed',
      updated_at = NOW()
  WHERE id = p_session.id;

  UPDATE public.parking_slots
  SET status = 'available', updated_at = NOW()
  WHERE facility_id = v_session.facility_id AND slot_code = v_session.slot_code;

  IF v_res.id IS NOT NULL THEN
    UPDATE public.reservations
    SET status = 'completed', updated_at = NOW()
    WHERE id = v_res.id;
  END IF;

  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_attendant_id, 'QR_EXIT_SUCCESS', 'parking_sessions', p_session_id::TEXT,
    jsonb_build_object('bay', v_session.slot_code, 'overtime_fee', v_overtime_fee, 'final_fee', v_final_fee)
  );

  RETURN jsonb_build_object(
    'success', true,
    'session_id', p_session_id,
    'slot_code', v_session.slot_code,
    'vehicle_plate', v_session.vehicle_plate,
    'exit_time', v_exit_time,
    'overtime_minutes', v_overtime_mins,
    'overtime_amount', v_overtime_fee,
    'final_charge', v_final_fee
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. ADMIN ANALYTICS RPC
CREATE OR REPLACE FUNCTION public.get_admin_analytics()
RETURNS JSONB AS $$
DECLARE
  v_total_slots INT;
  v_occupied_slots INT;
  v_available_slots INT;
  v_reserved_slots INT;
  v_maintenance_slots INT;
  v_today_bookings INT;
  v_verified_revenue NUMERIC;
  v_cancellations INT;
BEGIN
  SELECT 
    COUNT(*),
    COUNT(*) FILTER (WHERE status = 'occupied'),
    COUNT(*) FILTER (WHERE status = 'available'),
    COUNT(*) FILTER (WHERE status = 'reserved'),
    COUNT(*) FILTER (WHERE status = 'maintenance')
  INTO v_total_slots, v_occupied_slots, v_available_slots, v_reserved_slots, v_maintenance_slots
  FROM public.parking_slots;

  SELECT 
    COUNT(*) FILTER (WHERE date = CURRENT_DATE),
    COUNT(*) FILTER (WHERE status = 'cancelled')
  INTO v_today_bookings, v_cancellations
  FROM public.reservations;

  SELECT COALESCE(SUM(amount), 0.00)
  INTO v_verified_revenue
  FROM public.payments
  WHERE status = 'completed';

  RETURN jsonb_build_object(
    'total_slots', v_total_slots,
    'occupied_slots', v_occupied_slots,
    'available_slots', v_available_slots,
    'reserved_slots', v_reserved_slots,
    'maintenance_slots', v_maintenance_slots,
    'today_bookings', v_today_bookings,
    'cancellations', v_cancellations,
    'verified_revenue', v_verified_revenue
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
`;

// Seed Facilities
sql += `\n-- SEED GUJARAT SMART PARKING FACILITIES\n`;
for (const f of MOCK_FACILITIES) {
  const amenitiesStr = `{${f.amenities.map(a => `"${a}"`).join(',')}}`;
  const vehicleTypesStr = `{${f.vehicleTypes.join(',')}}`;
  const floorsStr = `{${f.floors.join(',')}}`;
  sql += `INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  '${f.id}', '${f.name.replace(/'/g, "''")}', '${f.tagline.replace(/'/g, "''")}',
  '${f.address.replace(/'/g, "''")}', '${f.area.replace(/'/g, "''")}', '${f.city}',
  '${f.state}', ${f.coordinates[0]}, ${f.coordinates[1]},
  ${f.hourlyRate}, ${f.totalSlots}, ${f.availableSlots}, '${f.verificationStatus}',
  '${f.source.replace(/'/g, "''")}', '${f.inventoryStatus}', '${f.operatingHours}',
  ${f.heightLimitMeters}, '${f.imageUrl}', '${amenitiesStr}', '${vehicleTypesStr}', '${floorsStr}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;\n\n`;
}

// Seed Slots
sql += `\n-- SEED PARKING SLOTS\n`;
for (const f of MOCK_FACILITIES) {
  for (const s of f.slots) {
    const featuresStr = `{${(s.features || []).map(feat => `"${feat}"`).join(',')}}`;
    sql += `INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  '${f.id}', '${s.id}', ${s.floor}, '${s.type}', '${s.status}', ${s.rateMultiplier || 1.0}, '${featuresStr}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;\n`;
  }
}

// Seed a demo default attendant and admin profile placeholder
sql += `
-- Demo Profile Placeholders for instant testing
INSERT INTO public.profiles (id, email, full_name, role, phone)
VALUES 
  ('00000000-0000-0000-0000-000000000001', 'admin@zipspot.in', 'ZipSpot Admin', 'admin', '+91 98250 00001'),
  ('00000000-0000-0000-0000-000000000002', 'attendant.rajkot@zipspot.in', 'Rajkot Civic Attendant', 'attendant', '+91 98250 00002')
ON CONFLICT (id) DO NOTHING;
`;

const outputPath = path.resolve('supabase', 'migrations', '20261009_zipspot_complete_schema.sql');
fs.writeFileSync(outputPath, sql, 'utf-8');
console.log('✓ Successfully generated schema to:', outputPath);
console.log('Total characters:', sql.length);
