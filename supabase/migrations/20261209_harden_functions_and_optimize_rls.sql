-- 1. Pin immutable search_path on all public functions
ALTER FUNCTION public.cancel_reservation_atomic(text, uuid) SET search_path = public, pg_temp;
ALTER FUNCTION public.create_reservation_atomic(text, text, date, text, text, text, text, text, text, uuid, text, text) SET search_path = public, pg_temp;
ALTER FUNCTION public.create_reservation_atomic(text, text, date, text, text, text, text, text, text, uuid, text, text, text) SET search_path = public, pg_temp;
ALTER FUNCTION public.current_user_role() SET search_path = public, pg_temp;
ALTER FUNCTION public.get_admin_analytics() SET search_path = public, pg_temp;
ALTER FUNCTION public.process_qr_entry(text, uuid, text) SET search_path = public, pg_temp;
ALTER FUNCTION public.process_qr_entry(text, text, uuid) SET search_path = public, pg_temp;
ALTER FUNCTION public.process_qr_exit(uuid, uuid) SET search_path = public, pg_temp;
ALTER FUNCTION public.protect_profile_role() SET search_path = public, pg_temp;
ALTER FUNCTION public.time_to_minutes(text) SET search_path = public, pg_temp;
ALTER FUNCTION public.verify_payment_utr(uuid, uuid) SET search_path = public, pg_temp;
ALTER FUNCTION public.verify_razorpay_payment(uuid, text, text, text) SET search_path = public, pg_temp;

-- 2. Revoke direct RPC execution on internal trigger function
REVOKE EXECUTE ON FUNCTION public.protect_profile_role() FROM PUBLIC, anon, authenticated;

-- 3. Add covering indexes for unindexed foreign keys
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id ON public.audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_parking_sessions_entry_attendant_id ON public.parking_sessions(entry_attendant_id);
CREATE INDEX IF NOT EXISTS idx_parking_sessions_exit_attendant_id ON public.parking_sessions(exit_attendant_id);
CREATE INDEX IF NOT EXISTS idx_parking_sessions_reservation_id ON public.parking_sessions(reservation_id);
CREATE INDEX IF NOT EXISTS idx_payments_verified_by ON public.payments(verified_by);
CREATE INDEX IF NOT EXISTS idx_reservations_facility_slot ON public.reservations(facility_id, slot_code);
CREATE INDEX IF NOT EXISTS idx_vehicles_user_id ON public.vehicles(user_id);

-- 4. Optimize RLS policies: wrap auth.uid() in (select auth.uid()) & eliminate duplicate SELECT policies

-- public.profiles
DROP POLICY IF EXISTS "Public profiles readable" ON public.profiles;
CREATE POLICY "Public profiles readable" ON public.profiles
  FOR SELECT USING (((select auth.uid()) = id) OR (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text])));

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING ((select auth.uid()) = id);

-- public.facilities (split admin write ops so SELECT isn't duplicated)
DROP POLICY IF EXISTS "Admins can manage facilities" ON public.facilities;
CREATE POLICY "Admins can insert facilities" ON public.facilities
  FOR INSERT WITH CHECK (current_user_role() = 'admin'::text);
CREATE POLICY "Admins can update facilities" ON public.facilities
  FOR UPDATE USING (current_user_role() = 'admin'::text);
CREATE POLICY "Admins can delete facilities" ON public.facilities
  FOR DELETE USING (current_user_role() = 'admin'::text);

-- public.vehicles (split write ops & use select auth.uid())
DROP POLICY IF EXISTS "Users can view own vehicles" ON public.vehicles;
CREATE POLICY "Users can view own vehicles" ON public.vehicles
  FOR SELECT USING (((select auth.uid()) = user_id) OR (user_id IS NULL) OR (current_user_role() = 'admin'::text));

DROP POLICY IF EXISTS "Users can manage own vehicles" ON public.vehicles;
CREATE POLICY "Users can insert own vehicles" ON public.vehicles
  FOR INSERT WITH CHECK (((select auth.uid()) = user_id) OR (user_id IS NULL));
CREATE POLICY "Users can update own vehicles" ON public.vehicles
  FOR UPDATE USING (((select auth.uid()) = user_id) OR (user_id IS NULL));
CREATE POLICY "Users can delete own vehicles" ON public.vehicles
  FOR DELETE USING (((select auth.uid()) = user_id) OR (user_id IS NULL));

-- public.reservations
DROP POLICY IF EXISTS "Users view own reservations or staff" ON public.reservations;
CREATE POLICY "Users view own reservations or staff" ON public.reservations
  FOR SELECT USING (((select auth.uid()) = user_id) OR (user_id IS NULL) OR (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text])));

DROP POLICY IF EXISTS "Users cancel own reservation" ON public.reservations;
CREATE POLICY "Users cancel own reservation" ON public.reservations
  FOR UPDATE USING (((select auth.uid()) = user_id) OR (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text])));

-- public.payments
DROP POLICY IF EXISTS "Users view own payments" ON public.payments;
CREATE POLICY "Users view own payments" ON public.payments
  FOR SELECT USING (
    (EXISTS (
      SELECT 1 FROM public.reservations r
      WHERE r.id = payments.reservation_id
        AND ((r.user_id = (select auth.uid())) OR (r.user_id IS NULL))
    ))
    OR (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text]))
  );

-- public.parking_sessions (split staff write ops & use select auth.uid())
DROP POLICY IF EXISTS "Staff manage sessions" ON public.parking_sessions;
CREATE POLICY "Staff insert sessions" ON public.parking_sessions
  FOR INSERT WITH CHECK (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text]));
CREATE POLICY "Staff update sessions" ON public.parking_sessions
  FOR UPDATE USING (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text]));
CREATE POLICY "Staff delete sessions" ON public.parking_sessions
  FOR DELETE USING (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text]));

DROP POLICY IF EXISTS "Staff view sessions" ON public.parking_sessions;
CREATE POLICY "Staff view sessions" ON public.parking_sessions
  FOR SELECT USING (
    (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text]))
    OR (EXISTS (
      SELECT 1 FROM public.reservations r
      WHERE r.id = parking_sessions.reservation_id
        AND r.user_id = (select auth.uid())
    ))
  );

-- public.qr_tokens
DROP POLICY IF EXISTS "Users view own QR tokens" ON public.qr_tokens;
CREATE POLICY "Users view own QR tokens" ON public.qr_tokens
  FOR SELECT USING (
    (current_user_role() = ANY (ARRAY['admin'::text, 'attendant'::text]))
    OR (EXISTS (
      SELECT 1 FROM public.reservations r
      WHERE r.id = qr_tokens.reservation_id
        AND ((r.user_id = (select auth.uid())) OR (r.user_id IS NULL))
    ))
  );
