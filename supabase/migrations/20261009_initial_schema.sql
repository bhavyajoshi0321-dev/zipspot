-- ==============================================================================
-- PARKWISE PRODUCTION SCHEMA — TECHNOPLANET 2026 ROUND 2
-- Relational PostgreSQL schema with RLS, Constraints, Atomic RPCs, and Audit Logs
-- ==============================================================================

-- Enable UUID extension if needed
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

-- 2. FACILITIES TABLE (Gujarat Smart Mobility Hubs)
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

-- 3. PARKING SLOTS TABLE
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

-- 4. RESERVATIONS TABLE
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
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT fk_reservation_slot FOREIGN KEY (facility_id, slot_code) 
    REFERENCES public.parking_slots(facility_id, slot_code) ON DELETE CASCADE
);

-- 5. PAYMENTS TABLE
CREATE TABLE IF NOT EXISTS public.payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reservation_id UUID NOT NULL REFERENCES public.reservations(id) ON DELETE CASCADE,
  amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
  currency TEXT NOT NULL DEFAULT 'INR',
  status TEXT NOT NULL DEFAULT 'completed' 
    CHECK (status IN ('pending', 'completed', 'refunded', 'failed')),
  provider TEXT NOT NULL DEFAULT 'DEMO_RAZORPAY',
  provider_reference TEXT NOT NULL,
  refund_amount NUMERIC(10, 2) DEFAULT 0.00,
  refund_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. PARKING SESSIONS TABLE (Real entry / exit tracking)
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

-- 7. QR TOKENS TABLE (Secure, opaque verification credentials)
CREATE TABLE IF NOT EXISTS public.qr_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reservation_id UUID UNIQUE NOT NULL REFERENCES public.reservations(id) ON DELETE CASCADE,
  token TEXT UNIQUE NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  is_used BOOLEAN NOT NULL DEFAULT FALSE,
  used_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. AUDIT LOGS TABLE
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

-- ==============================================================================
-- INDEXES FOR HIGH-CONCURRENCY PERFORMANCE
-- ==============================================================================
CREATE INDEX IF NOT EXISTS idx_slots_facility ON public.parking_slots(facility_id);
CREATE INDEX IF NOT EXISTS idx_slots_status ON public.parking_slots(facility_id, status);
CREATE INDEX IF NOT EXISTS idx_reservations_facility_date ON public.reservations(facility_id, date, status);
CREATE INDEX IF NOT EXISTS idx_reservations_user ON public.reservations(user_id);
CREATE INDEX IF NOT EXISTS idx_reservations_ref ON public.reservations(booking_reference);
CREATE INDEX IF NOT EXISTS idx_payments_reservation ON public.payments(reservation_id);
CREATE INDEX IF NOT EXISTS idx_qr_token ON public.qr_tokens(token);
CREATE INDEX IF NOT EXISTS idx_sessions_active ON public.parking_sessions(facility_id, status);

-- ==============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.facilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qr_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Helper function to safely fetch current user's role
CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS TEXT AS $$
  SELECT COALESCE((SELECT role FROM public.profiles WHERE id = auth.uid()), 'user');
$$ LANGUAGE SQL STABLE SECURITY DEFINER;

-- Profiles Policies
DROP POLICY IF EXISTS "Public profiles are readable by owner or admin" ON public.profiles;
CREATE POLICY "Public profiles are readable by owner or admin" ON public.profiles
  FOR SELECT USING (auth.uid() = id OR public.current_user_role() IN ('admin', 'attendant'));

DROP POLICY IF EXISTS "Users can update own profile except role" ON public.profiles;
CREATE POLICY "Users can update own profile except role" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Prevent unauthorized role escalation via trigger
CREATE OR REPLACE FUNCTION public.protect_profile_role()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.role <> OLD.role AND public.current_user_role() <> 'admin' THEN
    RAISE EXCEPTION 'Unauthorized: Only administrators can modify user roles.';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_protect_profile_role ON public.profiles;
CREATE TRIGGER trg_protect_profile_role
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.protect_profile_role();

-- Facilities Policies (Everyone can view; only admins can edit)
DROP POLICY IF EXISTS "Anyone can view facilities" ON public.facilities;
CREATE POLICY "Anyone can view facilities" ON public.facilities
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Admins can manage facilities" ON public.facilities;
CREATE POLICY "Admins can manage facilities" ON public.facilities
  FOR ALL USING (public.current_user_role() = 'admin');

-- Parking Slots Policies (Everyone can view; attendants/admins can update)
DROP POLICY IF EXISTS "Anyone can view slots" ON public.parking_slots;
CREATE POLICY "Anyone can view slots" ON public.parking_slots
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Attendants and admins can update slots" ON public.parking_slots;
CREATE POLICY "Attendants and admins can update slots" ON public.parking_slots
  FOR UPDATE USING (public.current_user_role() IN ('admin', 'attendant'));

DROP POLICY IF EXISTS "Admins can insert or delete slots" ON public.parking_slots;
CREATE POLICY "Admins can insert or delete slots" ON public.parking_slots
  FOR ALL USING (public.current_user_role() = 'admin');

-- Reservations Policies
DROP POLICY IF EXISTS "Users can view own reservations or staff" ON public.reservations;
CREATE POLICY "Users can view own reservations or staff" ON public.reservations
  FOR SELECT USING (
    auth.uid() = user_id 
    OR user_id IS NULL -- Guest demo reservations
    OR public.current_user_role() IN ('admin', 'attendant')
  );

DROP POLICY IF EXISTS "Anyone can create a reservation via RPC or authenticated" ON public.reservations;
CREATE POLICY "Anyone can create a reservation via RPC or authenticated" ON public.reservations
  FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Users can cancel own reservation or admin" ON public.reservations;
CREATE POLICY "Users can cancel own reservation or admin" ON public.reservations
  FOR UPDATE USING (auth.uid() = user_id OR public.current_user_role() = 'admin');

-- Payments Policies
DROP POLICY IF EXISTS "Users can view own payments or admin" ON public.payments;
CREATE POLICY "Users can view own payments or admin" ON public.payments
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.reservations r 
      WHERE r.id = payments.reservation_id AND (r.user_id = auth.uid() OR r.user_id IS NULL)
    )
    OR public.current_user_role() = 'admin'
  );

DROP POLICY IF EXISTS "System or users can insert payments" ON public.payments;
CREATE POLICY "System or users can insert payments" ON public.payments
  FOR INSERT WITH CHECK (true);

-- Parking Sessions Policies
DROP POLICY IF EXISTS "Staff can view all sessions" ON public.parking_sessions;
CREATE POLICY "Staff can view all sessions" ON public.parking_sessions
  FOR SELECT USING (
    public.current_user_role() IN ('admin', 'attendant')
    OR EXISTS (
      SELECT 1 FROM public.reservations r 
      WHERE r.id = parking_sessions.reservation_id AND r.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "Attendants and admins can manage sessions" ON public.parking_sessions;
CREATE POLICY "Attendants and admins can manage sessions" ON public.parking_sessions
  FOR ALL USING (public.current_user_role() IN ('admin', 'attendant'));

-- QR Tokens Policies
DROP POLICY IF EXISTS "Users can view own QR tokens or attendants can read" ON public.qr_tokens;
CREATE POLICY "Users can view own QR tokens or attendants can read" ON public.qr_tokens
  FOR SELECT USING (
    public.current_user_role() IN ('admin', 'attendant')
    OR EXISTS (
      SELECT 1 FROM public.reservations r 
      WHERE r.id = qr_tokens.reservation_id AND (r.user_id = auth.uid() OR r.user_id IS NULL)
    )
  );

DROP POLICY IF EXISTS "Insert QR tokens" ON public.qr_tokens;
CREATE POLICY "Insert QR tokens" ON public.qr_tokens
  FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Attendants can update QR tokens" ON public.qr_tokens;
CREATE POLICY "Attendants can update QR tokens" ON public.qr_tokens
  FOR UPDATE USING (public.current_user_role() IN ('admin', 'attendant'));

-- Audit Logs Policies
DROP POLICY IF EXISTS "Only admins can view audit logs" ON public.audit_logs;
CREATE POLICY "Only admins can view audit logs" ON public.audit_logs
  FOR SELECT USING (public.current_user_role() = 'admin');

DROP POLICY IF EXISTS "System can insert audit logs" ON public.audit_logs;
CREATE POLICY "System can insert audit logs" ON public.audit_logs
  FOR INSERT WITH CHECK (true);

-- ==============================================================================
-- DATABASE FUNCTIONS / ATOMIC TRANSACTION ENGINE
-- ==============================================================================

-- Time conversion helper: '10:30' -> 630 minutes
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
  p_user_id UUID DEFAULT NULL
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
BEGIN
  -- Validate times
  v_new_start := public.time_to_minutes(p_start_time);
  v_new_end := public.time_to_minutes(p_end_time);

  IF v_new_end <= v_new_start THEN
    RAISE EXCEPTION 'Departure time must be later than arrival time.';
  END IF;

  v_duration := ROUND(((v_new_end - v_new_start)::NUMERIC / 60.0), 2);
  IF v_duration < 0.5 THEN
    RAISE EXCEPTION 'Minimum reservation duration is 30 minutes.';
  END IF;

  -- 1. Lock slot row and verify existence and status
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
    RAISE EXCEPTION 'Bay % is currently undergoing maintenance and cannot be reserved.', p_slot_code;
  END IF;

  -- 2. Check for overlapping active reservations (ATOMIC TRANSACTION CONCURRENCY CHECK)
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

  -- 3. Calculate authoritative server-side pricing
  v_total_amount := ROUND((v_hourly_rate * v_multiplier * v_duration), 2);

  -- 4. Generate unique booking reference & opaque QR token
  v_booking_ref := 'PW-' || TO_CHAR(NOW(), 'YYYY') || '-' || LPAD(FLOOR(RANDOM() * 9000 + 1000)::TEXT, 4, '0');
  v_qr_token := 'PW-QR-' || MD5(gen_random_uuid()::TEXT || NOW()::TEXT);

  -- 5. Insert Reservation
  INSERT INTO public.reservations (
    booking_reference, user_id, user_name, user_phone, facility_id, slot_code,
    floor, vehicle_plate, vehicle_type, date, start_time, end_time,
    duration_hours, base_rate, rate_multiplier, total_amount, currency, status
  ) VALUES (
    v_booking_ref, p_user_id, p_user_name, p_user_phone, p_facility_id, p_slot_code,
    v_floor, UPPER(TRIM(p_vehicle_plate)), p_vehicle_type, p_date, p_start_time, p_end_time,
    v_duration, v_hourly_rate, v_multiplier, v_total_amount, 'INR', 'active'
  ) RETURNING id INTO v_reservation_id;

  -- 6. Insert Payment Record (DEMO RAZORPAY / SIMULATED SUCCESS)
  INSERT INTO public.payments (
    reservation_id, amount, currency, status, provider, provider_reference
  ) VALUES (
    v_reservation_id, v_total_amount, 'INR', 'completed', 'DEMO_RAZORPAY', 'pay_demo_' || v_reservation_id
  );

  -- 7. Insert Secure QR Token
  INSERT INTO public.qr_tokens (
    reservation_id, token, expires_at
  ) VALUES (
    v_reservation_id, v_qr_token, (p_date::TEXT || ' ' || p_end_time || ':00')::TIMESTAMPTZ + INTERVAL '1 hour'
  );

  -- 8. Audit Log
  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_user_id, 'CREATE_RESERVATION', 'reservations', v_reservation_id::TEXT,
    jsonb_build_object(
      'ref', v_booking_ref, 'facility', p_facility_id, 'slot', p_slot_code,
      'amount', v_total_amount, 'plate', p_vehicle_plate
    )
  );

  -- Return confirmed response object
  RETURN jsonb_build_object(
    'success', true,
    'reservation_id', v_reservation_id,
    'booking_reference', v_booking_ref,
    'qr_token', v_qr_token,
    'total_amount', v_total_amount,
    'status', 'active',
    'slot_code', p_slot_code,
    'floor', v_floor
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. CANCEL RESERVATION RPC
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

  -- Update reservation status
  UPDATE public.reservations
  SET status = 'cancelled', updated_at = NOW()
  WHERE id = v_res.id;

  -- Update payment to refunded
  UPDATE public.payments
  SET status = 'refunded', refund_amount = v_res.total_amount, refund_reason = 'User cancelled before arrival', updated_at = NOW()
  WHERE reservation_id = v_res.id;

  -- Audit log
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

-- 3. QR CODE ENTRY PROCESSING RPC (Attendant Entry Barrier Scanner)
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
  -- 1. Validate token
  SELECT id, reservation_id, is_used, expires_at
  INTO v_token_rec
  FROM public.qr_tokens
  WHERE token = p_qr_token
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid QR credential: token does not exist.';
  END IF;

  IF v_token_rec.is_used THEN
    RAISE EXCEPTION 'Duplicate Entry: This QR pass has already been scanned for entry.';
  END IF;

  IF NOW() > v_token_rec.expires_at THEN
    RAISE EXCEPTION 'Expired QR pass: Reservation time window has passed.';
  END IF;

  -- 2. Fetch reservation
  SELECT id, booking_reference, facility_id, slot_code, vehicle_plate, status
  INTO v_res
  FROM public.reservations
  WHERE id = v_token_rec.reservation_id;

  IF v_res.facility_id <> p_facility_id THEN
    RAISE EXCEPTION 'Facility mismatch: This pass is valid for facility %, not %.', v_res.facility_id, p_facility_id;
  END IF;

  IF v_res.status <> 'active' THEN
    RAISE EXCEPTION 'Cannot admit vehicle: Reservation status is %.', v_res.status;
  END IF;

  -- 3. Mark token as used
  UPDATE public.qr_tokens
  SET is_used = TRUE, used_at = NOW()
  WHERE id = v_token_rec.id;

  -- 4. Update parking slot status to 'occupied'
  UPDATE public.parking_slots
  SET status = 'occupied', updated_at = NOW()
  WHERE facility_id = v_res.facility_id AND slot_code = v_res.slot_code;

  -- 5. Create Parking Session
  INSERT INTO public.parking_sessions (
    reservation_id, facility_id, slot_code, vehicle_plate,
    entry_time, entry_attendant_id, status
  ) VALUES (
    v_res.id, v_res.facility_id, v_res.slot_code, v_res.vehicle_plate,
    NOW(), p_attendant_id, 'active'
  ) RETURNING id INTO v_session_id;

  -- 6. Audit log
  INSERT INTO public.audit_logs (user_id, action, entity, entity_id, details)
  VALUES (
    p_attendant_id, 'QR_ENTRY_SUCCESS', 'parking_sessions', v_session_id::TEXT,
    jsonb_build_object('ref', v_res.booking_reference, 'plate', v_res.vehicle_plate, 'bay', v_res.slot_code)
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

-- 4. PARKING EXIT PROCESSING RPC (Attendant Exit Barrier Scanner)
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

  -- Fetch reservation
  SELECT id, booking_reference, total_amount, base_rate, end_time, date
  INTO v_res
  FROM public.reservations
  WHERE id = v_session.reservation_id;

  -- Calculate overtime if past planned departure
  IF v_res.id IS NOT NULL THEN
    DECLARE
      v_planned_end TIMESTAMPTZ;
      v_diff_mins INT;
    BEGIN
      v_planned_end := (v_res.date::TEXT || ' ' || v_res.end_time || ':00')::TIMESTAMPTZ;
      IF v_exit_time > v_planned_end THEN
        v_diff_mins := EXTRACT(EPOCH FROM (v_exit_time - v_planned_end)) / 60;
        IF v_diff_mins > 15 THEN -- 15 minute grace period
          v_overtime_mins := v_diff_mins - 15;
          v_overtime_fee := ROUND((v_overtime_mins::NUMERIC / 60.0 * v_res.base_rate), 2);
        END IF;
      END IF;
    END;
  END IF;

  v_final_fee := COALESCE(v_res.total_amount, 0.00) + v_overtime_fee;

  -- Update session
  UPDATE public.parking_sessions
  SET exit_time = v_exit_time,
      exit_attendant_id = p_attendant_id,
      overtime_minutes = v_overtime_mins,
      overtime_amount = v_overtime_fee,
      final_charge = v_final_fee,
      status = 'completed',
      updated_at = NOW()
  WHERE id = p_session.id;

  -- Release slot back to 'available'
  UPDATE public.parking_slots
  SET status = 'available', updated_at = NOW()
  WHERE facility_id = v_session.facility_id AND slot_code = v_session.slot_code;

  -- Complete reservation
  IF v_res.id IS NOT NULL THEN
    UPDATE public.reservations
    SET status = 'completed', updated_at = NOW()
    WHERE id = v_res.id;
  END IF;

  -- Audit log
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

-- 5. REALTIME PUBLICATION SETUP
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' AND tablename = 'parking_slots'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.parking_slots;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' AND tablename = 'reservations'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.reservations;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' AND tablename = 'parking_sessions'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.parking_sessions;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    NULL; -- Skip if already in publication
END $$;
