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
