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


