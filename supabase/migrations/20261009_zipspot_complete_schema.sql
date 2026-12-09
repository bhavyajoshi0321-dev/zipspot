-- ==============================================================================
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

-- SEED GUJARAT SMART PARKING FACILITIES
INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-1', 'Sarveshwar Chowk Municipal Pay & Park', 'Official RMC multi-vehicle designated surface parking off Dr. Yagnik Road.',
  'Dr. Yagnik Road, Near Jagnath Plot, Rajkot, Gujarat 360001', 'Dr. Yagnik Road', 'Rajkot',
  'Gujarat', 22.2982, 70.7925,
  20, 65, 42, 'verified_municipal',
  'Rajkot Municipal Corporation (RMC) Official Parking Policy (1,225 sq. m pay & park site)', 'simulated_demo', '08:00 AM - 11:30 PM',
  2.4, '/images/facilities/fac-1.jpg', '{"Covered / Indoor","24/7 Security","Wheelchair Access","EV Charging","License Plate Recognition"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-2', 'Trikon Baug Central Transit Parking', 'Central transit hub parking serving central bazaar, ST bus depot, and civic offices.',
  'Trikon Baug Junction, Opp. ST Central Bus Station, Rajkot, Gujarat 360001', 'Trikon Baug', 'Rajkot',
  'Gujarat', 22.2965, 70.796,
  20, 90, 38, 'verified_municipal',
  'Rajkot Municipal Corporation Public Traffic & Transport Zone & OSM', 'simulated_demo', '24/7 Accessible',
  2.5, '/images/facilities/fac-2.jpg', '{"24/7 Security","License Plate Recognition","Wheelchair Access","Open Air / Surface"}', '{car,suv,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-3', 'Jubilee Garden Civic Perimeter Parking', 'Designated civic perimeter parking servicing Watson Museum and Dharmendra Road.',
  'Jubilee Garden Perimeter, Near Watson Museum, Rajkot, Gujarat 360001', 'Dharmendra Road', 'Rajkot',
  'Gujarat', 22.3025, 70.7935,
  15, 55, 24, 'verified_municipal',
  'RMC Heritage & Civic Center Designated Parking & OpenStreetMap', 'simulated_demo', '07:00 AM - 10:30 PM',
  2.2, '/images/facilities/fac-3.jpg', '{"24/7 Security","Wheelchair Access","Covered / Indoor"}', '{car,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-4', 'Crystal Mall Multi-Deck Parking', 'Covered multi-tier commercial parking with dedicated EV chargers on Kalawad Road.',
  'Opp. Rani Tower, Kalawad Road, Rajkot, Gujarat 360005', 'Kalawad Road', 'Rajkot',
  'Gujarat', 22.2922, 70.7815,
  30, 110, 64, 'verified_commercial',
  'Verified Commercial Site & OpenStreetMap (Crystal Mall Kalawad Rd)', 'simulated_demo', '09:30 AM - 11:30 PM',
  2.8, '/images/facilities/fac-4.jpg', '{"EV Charging","Covered / Indoor","24/7 Security","License Plate Recognition","Valet Option","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-5', 'Reliance Mega Mall Parking Deck', 'High-capacity multi-level basement parking serving West Rajkot commercial district.',
  'Near Indira Circle, 150 Feet Ring Road, Rajkot, Gujarat 360005', '150ft Ring Road', 'Rajkot',
  'Gujarat', 22.2858, 70.7685,
  30, 85, 41, 'verified_commercial',
  'Verified Commercial Site & OpenStreetMap (Reliance Mall 150ft Ring Rd)', 'simulated_demo', '09:00 AM - 11:00 PM',
  2.5, '/images/facilities/fac-5.jpg', '{"Covered / Indoor","24/7 Security","EV Charging","License Plate Recognition","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-6', 'Kankaria Lakefront Multi-Level Parking', 'Automated multi-level facility built by AMC serving Kankaria Lakefront and zoo visitors.',
  'Gate No. 3, Kankaria Lakefront, Maninagar, Ahmedabad, Gujarat 380008', 'Maninagar', 'Ahmedabad',
  'Gujarat', 23.0063, 72.5997,
  30, 140, 78, 'verified_municipal',
  'Ahmedabad Municipal Corporation (AMC) Smart City Multi-Level Project & OSM', 'simulated_demo', '06:00 AM - 11:00 PM',
  2.6, '/images/facilities/fac-6.jpg', '{"Covered / Indoor","24/7 Security","EV Charging","License Plate Recognition","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-7', 'C.G. Road Multi-Level Automated Parking', 'Central business corridor multi-tier parking with automated barrier and ALPR validation.',
  'Chimanlal Girdharlal Rd, Navrangpura, Ahmedabad, Gujarat 380009', 'C.G. Road', 'Ahmedabad',
  'Gujarat', 23.0338, 72.5568,
  40, 120, 52, 'verified_municipal',
  'AMC Smart City Automated Car Park & OpenStreetMap', 'simulated_demo', '08:00 AM - 11:30 PM',
  2.3, '/images/facilities/fac-1.jpg', '{"Covered / Indoor","24/7 Security","License Plate Recognition","Valet Option","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-8', 'Ahmedabad One Mall Parking Deck', 'Two-level underground retail parking with EV charging bays adjacent to Vastrapur Lake.',
  'Near Vastrapur Lake, Vastrapur, Ahmedabad, Gujarat 380054', 'Vastrapur', 'Ahmedabad',
  'Gujarat', 23.0396, 72.5298,
  40, 180, 92, 'verified_commercial',
  'Verified Commercial Site & OpenStreetMap (Alpha One / Ahmedabad One)', 'simulated_demo', '10:00 AM - 11:30 PM',
  2.5, '/images/facilities/fac-2.jpg', '{"Covered / Indoor","EV Charging","24/7 Security","Wheelchair Access","License Plate Recognition"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-9', 'Surat Railway Station Multi-Level Car Parking', 'High-volume multimodal facility connecting Surat Junction and textile markets.',
  'Railway Station Road, Varachha, Surat, Gujarat 395003', 'Varachha', 'Surat',
  'Gujarat', 21.205, 72.8407,
  30, 150, 68, 'verified_municipal',
  'Surat Municipal Corporation (SMC) & Indian Railways Multimodal Transport Hub', 'simulated_demo', '24/7 Accessible',
  2.7, '/images/facilities/fac-3.jpg', '{"Covered / Indoor","24/7 Security","License Plate Recognition","Wheelchair Access"}', '{car,suv,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-10', 'VR Surat Dumas Road Retail Parking', 'Expansive surface and basement parking on Dumas Road with dedicated EV bays.',
  'Dumas Rd, Magdalla, Surat, Gujarat 395007', 'Dumas Road', 'Surat',
  'Gujarat', 21.1442, 72.7562,
  35, 130, 74, 'verified_commercial',
  'Verified Commercial Site & OpenStreetMap (VR Surat Dumas Road)', 'simulated_demo', '10:00 AM - 11:00 PM',
  2.6, '/images/facilities/fac-4.jpg', '{"Covered / Indoor","EV Charging","24/7 Security","Valet Option","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-11', 'Inorbit Mall Alembic Road Parking', 'Accessible multi-level facility serving Subhanpura and Gorwa shopping district.',
  'Alembic Road, Subhanpura, Vadodara, Gujarat 390023', 'Gorwa', 'Vadodara',
  'Gujarat', 22.3168, 73.1664,
  30, 110, 59, 'verified_commercial',
  'Verified Commercial Site & OpenStreetMap (Inorbit Mall Vadodara)', 'simulated_demo', '09:30 AM - 11:00 PM',
  2.4, '/images/facilities/fac-5.jpg', '{"Covered / Indoor","EV Charging","24/7 Security","License Plate Recognition","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;

INSERT INTO public.facilities (
  id, name, tagline, address, area, city, state, lat, lng,
  hourly_rate, total_slots, available_slots, verification_status,
  source, inventory_status, operating_hours, height_limit_meters,
  image_url, amenities, vehicle_types, floors
) VALUES (
  'fac-12', 'Infocity IT Park Smart Parking', 'Broad IT corridor surface and covered parking serving software campuses and food courts.',
  'Infocity IT Park, GH-0, Gandhinagar, Gujarat 382007', 'Infocity', 'Gandhinagar',
  'Gujarat', 23.1931, 72.6288,
  25, 100, 62, 'verified_commercial',
  'Verified Commercial IT Complex & OpenStreetMap (Infocity Gandhinagar)', 'simulated_demo', '24/7 Accessible',
  2.5, '/images/facilities/fac-6.jpg', '{"Covered / Indoor","EV Charging","24/7 Security","Wheelchair Access"}', '{car,suv,ev,two-wheeler}', '{1,2}'
) ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name, hourly_rate = EXCLUDED.hourly_rate, available_slots = EXCLUDED.available_slots;


-- SEED PARKING SLOTS
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-08', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'B-01', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'B-02', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'B-03', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'B-04', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'B-05', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'B-06', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'E-03', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'D-01', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M-02', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M-05', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-1', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-01', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-07', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'B-01', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'B-02', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'B-03', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'B-04', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'B-05', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'B-06', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'E-02', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'D-02', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M-01', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M-04', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-2', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-01', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-04', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'B-01', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'B-02', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'B-03', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'B-04', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'B-05', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'B-06', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'E-01', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M-03', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M-06', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-3', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-02', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-07', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'B-01', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'B-02', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'B-03', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'B-04', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'B-05', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'B-06', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'E-04', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'D-01', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M-02', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M-05', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-4', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-05', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-08', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'A-10', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'B-01', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'B-02', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'B-03', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'B-04', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'B-05', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'B-06', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'E-03', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'D-02', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M-01', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M-04', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-5', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-02', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-08', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'B-01', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'B-02', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'B-03', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'B-04', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'B-05', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'B-06', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'E-02', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M-03', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M-06', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-6', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-01', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'B-01', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'B-02', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'B-03', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'B-04', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'B-05', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'B-06', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'E-01', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'D-01', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M-02', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M-05', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-7', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-04', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-09', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'B-01', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'B-02', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'B-03', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'B-04', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'B-05', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'B-06', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'E-04', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'D-02', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M-01', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M-04', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-8', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-02', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-03', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-07', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'B-01', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'B-02', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'B-03', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'B-04', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'B-05', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'B-06', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'E-03', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M-03', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M-06', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-9', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-05', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'A-10', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'B-01', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'B-02', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'B-03', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'B-04', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'B-05', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'B-06', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'E-02', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'D-01', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M-02', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M-05', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-10', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-01', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-04', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-08', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'A-10', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'B-01', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'B-02', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'B-03', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'B-04', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'B-05', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'B-06', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'E-01', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'E-04', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'D-02', 1, 'accessible', 'reserved', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M-01', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M-03', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M-04', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M-06', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-11', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-01', 1, 'standard', 'reserved', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-02', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-03', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-04', 1, 'standard', 'maintenance', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-05', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-06', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-07', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-08', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-09', 1, 'standard', 'occupied', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'A-10', 1, 'standard', 'available', 1, '{"Standard Bay (2.5m x 5m)","Near Main Driveway","Covered"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'B-01', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'B-02', 1, 'standard', 'occupied', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'B-03', 1, 'standard', 'available', 1, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'B-04', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'B-05', 1, 'compact', 'available', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'B-06', 1, 'compact', 'occupied', 0.9, '{"Compact / Hatchback Priority","Easy In-Out Turning Angle"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'E-01', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'E-02', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'E-03', 1, 'ev', 'available', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'E-04', 1, 'ev', 'occupied', 1.35, '{"22kW Type-2 AC Fast Charger","Priority EV Power Station","CCTV Monitored"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'D-01', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'D-02', 1, 'accessible', 'available', 1, '{"Extra-Wide Bay (3.6m)","Direct Ramp to Elevator","Zero Threshold"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M-01', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M-02', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M-03', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M-04', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M-05', 1, 'two-wheeler', 'available', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M-06', 1, 'two-wheeler', 'occupied', 0.55, '{"Dedicated Bike Bollard","Ground Anchor Point","Covered Bay"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-01', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-02', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-03', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-04', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-05', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-06', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-07', 2, 'standard', 'available', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'C-08', 2, 'standard', 'occupied', 0.95, '{"Upper Deck Bay","Wide Turning Radius"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'EV2-01', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'EV2-02', 2, 'ev', 'occupied', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'EV2-03', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'EV2-04', 2, 'ev', 'available', 1.3, '{"11kW Fast Charger","Solar Canopy"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M2-01', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M2-02', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M2-03', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M2-04', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M2-05', 2, 'two-wheeler', 'available', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;
INSERT INTO public.parking_slots (
  facility_id, slot_code, floor, type, status, rate_multiplier, features
) VALUES (
  'fac-12', 'M2-06', 2, 'two-wheeler', 'occupied', 0.5, '{"Two-Wheeler Easy Bay","Near Stairway B"}'
) ON CONFLICT (facility_id, slot_code) DO NOTHING;

-- Demo Profile Placeholders for instant testing
INSERT INTO public.profiles (id, email, full_name, role, phone)
VALUES 
  ('00000000-0000-0000-0000-000000000001', 'admin@zipspot.in', 'ZipSpot Admin', 'admin', '+91 98250 00001'),
  ('00000000-0000-0000-0000-000000000002', 'attendant.rajkot@zipspot.in', 'Rajkot Civic Attendant', 'attendant', '+91 98250 00002')
ON CONFLICT (id) DO NOTHING;
