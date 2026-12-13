# ZipSpot — Smart Parking Reservation & Management System
**Find your spot. Get moving.**

[![ZipSpot CI](https://github.com/bhavyajoshi0321-dev/zipspot/actions/workflows/ci.yml/badge.svg)](https://github.com/bhavyajoshi0321-dev/zipspot/actions/workflows/ci.yml)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-zipspot.vercel.app-059669?style=flat&logo=vercel)](https://zipspot.vercel.app)

> **Live App**: [https://zipspot.vercel.app](https://zipspot.vercel.app)
> Official Submission for **TECHNOPLANET 2026 · Code2Web Round 2**
> Stack: **React 19 + TypeScript + Vite + Leaflet + Supabase PostgreSQL + Vercel Functions**

---

## 🌟 Executive Summary & Product Architecture

**ZipSpot** is an enterprise-grade smart parking reservation and barrier automation system tailored for urban mobility hubs in Gujarat, India. Built with a restrained, editorial-minimal aesthetic (`#121820` obsidian typography, `#FAFAF8` ivory background, `#059669` emerald accents), ZipSpot connects drivers, parking attendants, and central system administrators to a live Supabase PostgreSQL database.

### Core Capabilities
1. **Gujarat Parking Network**: 12 verified facilities and 552 parking bays spanning Rajkot (Sarveshwar Chowk, Trikon Baug, Race Course Ring Road, Dharmendra Road), Ahmedabad (CG Road, Riverfront), Surat (Ghod Dod Road, Textile Market), Vadodara (Sayaji Baug, Alkapuri), and Gandhinagar (Infocity).
2. **Dual Payment Options**:
   - **Razorpay Test Mode**: Integrated official checkout sandbox (`checkout.js`) with server-side order generation and HMAC-SHA256 signature verification.
   - **FamPay UPI Static QR**: Scannable QR asset (`/images/fampay-qr.png`) configured via `VITE_FAMPAY_UPI_ID` and `VITE_FAMPAY_PAYEE_NAME` with manual 12-digit UTR reference recording and attendant/admin settlement approval.
3. **True Server-Side Security**:
   - Hardened administrator gateway powered by **Supabase Auth** with server-enforced role verification.
   - Database trigger `protect_profile_role` preventing non-admin self-promotion.
   - Server-side role checks on all administrative RPCs (`get_admin_analytics`, `verify_payment_utr`) and PostgreSQL Row-Level Security (RLS) policies.
   - Complete audit logging in `public.audit_logs`.
4. **Atomic Concurrency Protection**:
   - `create_reservation_atomic` RPC locks slot rows (`FOR UPDATE`), checks interval overlap collisions, calculates authoritative database pricing, and enforces minimum 30-minute booking rules.
5. **Attendant Gate Operations**:
   - Barrier check-in via QR pass token, live webcam `BarcodeDetector` QR scanner, or QR image upload with duplicate-entry protection, animated gate barrier arm, and mandatory payment verification checks.
   - Barrier check-out with automatic session completion and overtime charge calculations.
6. **Smart Match & Interactive Map**:
   - Multi-variable scoring factoring distance, price, live availability, EV fast charging, and covered canopy protection.
   - Auto-fitting Leaflet map across Gujarat cities with **Night-Drive Dark Mode** (`CartoDB Dark Matter` tiles), saved/favorite hubs, and direct Google Maps navigation.
7. **Driver Experience, Multi-Language & PWA**:
   - **English / ગુજરાતી / हिन्दी** (`EN | ગુજ | हिं`) language switcher.
   - Exportable **PNG Digital Parking Pass** cards, `+1 hr` conflict-checked session extension, and `< 15m` expiry alerts.
   - Installable **PWA** (`192×192` & `512×512` icons + offline service worker cache).

---

## 🔐 Admin Authentication Credentials (Supabase Auth)

The central administrator console is secured via Supabase Auth backend validation:

- **Admin Account**: Configured via Supabase Auth (`public.profiles` with `role = 'admin'`) and optional `VITE_ADMIN_EMAIL` in `.env`
- **Role Enforcement**: Stored in `public.profiles` (`role = 'admin'`) and validated in PostgreSQL functions.

> **Security Note**: No passwords, API keys, or personal credentials are hardcoded in the frontend JavaScript bundles or public repository. All authentication tokens are issued by Supabase GoTrue Auth, and privileged operations require a server-verified session.

---

## 💳 Payment Gateway Architecture

### 1. Razorpay Test Mode
- **Client**: Initiates order via `/api/razorpay/create-order` and renders official Razorpay modal.
- **Server Verification**: Validates `razorpay_signature` using HMAC-SHA256 with `RAZORPAY_KEY_SECRET`.
- **Database Transition**: Calls `verify_razorpay_payment` RPC in Supabase PostgreSQL to atomically mark payment `completed` and reservation `active`.

### 2. FamPay Static UPI QR
- **Merchant Details**: Configured in `.env` (`VITE_FAMPAY_PAYEE_NAME`, `VITE_FAMPAY_UPI_ID`).
- **QR Asset**: Stored at `public/images/fampay-qr.png` (high-resolution asset >100KB).
- **Workflow**: User submits 12-digit UTR reference; payment enters `pending_verification` state; gate barrier remains locked until approved by an administrator or attendant.

---

## 🚀 Getting Started

### Prerequisites
- Node.js 18+ (tested on Node v20/v24)
- npm or yarn

### Installation & Setup

1. **Clone & Install**:
   ```bash
   git clone <repo-url>
   cd web2code
   npm install
   ```

2. **Environment Configuration**:
   Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
   Fill in your Supabase project keys and Razorpay test credentials.

3. **Database Setup**:
   Configure `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in `.env`.
   All migrations are located in `supabase/migrations/`:
   - `01_ddl.sql`: Core schema, RLS policies, and RPC definitions.
   - `02_facilities.sql`: 12 Gujarat facilities data.
   - `03_slots.sql`: 552 parking slot records.

4. **Run Development Server**:
   ```bash
   npm run dev
   ```
   Open `http://localhost:5173/` in your browser.

5. **Run Unit Tests & Automated Integrity / Security Suite**:
   ```bash
   npm run test:unit
   npm test
   ```

6. **Production Build**:
   ```bash
   npm run build
   ```

---

## 🧪 Automated Test Suites

The automated test suite (`test_verification.mjs`) verifies all 8 core dimensions:
1. **Local Image & QR Assets**: Verifies facility images and FamPay static QR asset file integrity.
2. **Reservation Conflict Engine**: Verifies interval collision detection, nested interval rejection, and non-overlapping passes.
3. **Authoritative Pricing**: Validates hourly calculations without NaN or negative values.
4. **Gujarat Geospatial Coordinates**: Ensures all 12 facilities have verified coordinates within Gujarat bounds (20.0-24.8°N, 68.0-74.6°E).
5. **FamPay UPI Credentials**: Confirms environment configuration and merchant identity.
6. **Razorpay Signature Verification**: Validates server HMAC-SHA256 signature generation and tamper detection.
7. **Secret Leakage Audit**: Confirms zero hardcoded passwords or server secrets in client code or production bundles.
8. **Live Supabase Database Security**: Confirms that anonymous users and ordinary users are blocked from admin RPCs, and that triggers prevent self-promotion.

---

## 📦 Package Archive

A clean, production-ready submission ZIP is generated at:
`zipspot_technoplanet_round2_release.zip` (0.95 MB)
- Excludes `node_modules`, `dist`, and real `.env` secret files.
- Includes all source code, public assets, FamPay QR, Supabase SQL migrations, `.env.example`, and test scripts.
