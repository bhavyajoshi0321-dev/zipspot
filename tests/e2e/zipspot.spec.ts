import { test, expect } from '@playwright/test';

test.describe('ZipSpot Smart Parking E2E Suite', () => {
  test.beforeEach(async ({ page }) => {
    // Deterministic mocks for backend payment & atomic RPC calls so E2E tests
    // run cleanly against `vite preview` without mutating live production DBs.
    await page.route('**/api/razorpay/create-order', async (route) => {
      const body = route.request().postDataJSON() as { amount?: number } | null;
      const amount = Number(body?.amount ?? 40);
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          success: true,
          orderId: 'order_test_e2e_1001',
          amount: Math.round(amount * 100),
          amountInRupees: amount,
          currency: 'INR',
          keyId: 'rzp_test_zipspot2026',
        }),
      });
    });

    await page.route('**/api/razorpay/sign-test-payment', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          success: true,
          signature: 'sig_test_e2e_hmac_verified',
        }),
      });
    });

    await page.route('**/api/razorpay/verify-payment', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({ success: true }),
      });
    });

    await page.route('**/rest/v1/rpc/create_reservation_atomic', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          success: true,
          reservation_id: 'e2e-res-1001',
          booking_reference: 'ZIP-2026-E2E1',
          qr_token: 'ZIPSPOT:PASS:ZIP-2026-E2E1:fac-01:A-01:GJ-03-ER-8842',
          payment_status: 'pending_verification',
        }),
      });
    });

    await page.route('**/rest/v1/rpc/verify_razorpay_payment', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({ success: true }),
      });
    });
  });

  test('renders home discovery, filters by city with map marker sync, toggles Night-Drive theme, i18n, and favorites', async ({
    page,
  }) => {
    const pageErrors: string[] = [];
    page.on('pageerror', (err) => pageErrors.push(err.message));

    await page.goto('/');

    await expect(page.getByRole('heading', { name: 'Explore Gujarat Smart Parking Hubs' })).toBeVisible();

    const cards = page.locator('[data-testid^="facility-card-"]');
    const initialCardCount = await cards.count();
    expect(initialCardCount).toBeGreaterThanOrEqual(6);

    // Wait for Leaflet markers to mount matching all visible facilities
    const mapMarkers = page.locator('.leaflet-marker-icon');
    await expect(mapMarkers).toHaveCount(initialCardCount);

    // City filter: Rajkot -> map markers stay strictly synchronized
    await page.getByRole('button', { name: /Rajkot/i }).click();
    const rajkotCount = await cards.count();
    expect(rajkotCount).toBeGreaterThan(0);
    expect(rajkotCount).toBeLessThan(initialCardCount);
    await expect(mapMarkers).toHaveCount(rajkotCount);

    // Restore All Cities
    await page.getByRole('button', { name: /All Cities/i }).click();
    await expect(cards).toHaveCount(initialCardCount);
    await expect(mapMarkers).toHaveCount(initialCardCount);

    // Night-Drive dark theme toggle
    await page.getByRole('button', { name: 'Switch to Night-Drive dark mode' }).click();
    await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
    await page.getByRole('button', { name: 'Switch to light mode' }).click();
    await expect(page.locator('html')).toHaveAttribute('data-theme', 'light');

    // Multilingual switcher: EN -> GU -> EN
    await page.getByRole('button', { name: 'ગુજ', exact: true }).click();
    await expect(page.getByRole('heading', { name: 'ગુજરાત સ્માર્ટ પાર્કિંગ હબ્સ જુઓ' })).toBeVisible();
    await page.getByRole('button', { name: 'EN', exact: true }).click();
    await expect(page.getByRole('heading', { name: 'Explore Gujarat Smart Parking Hubs' })).toBeVisible();

    // Saved hub heart toggle & Saved filter
    await page.getByRole('button', { name: /Save .* to favorites/i }).first().click();
    await expect(page.getByText('Saved (1)')).toBeVisible();
    await page.locator('#discovery-only-favorites').check();
    await expect(cards).toHaveCount(1);
    await page.locator('#discovery-only-favorites').uncheck();
    await expect(cards).toHaveCount(initialCardCount);

    expect(pageErrors).toEqual([]);
  });

  test('completes end-to-end bay selection, Gujarat RTO check, Razorpay sandbox checkout, Digital Pass, and +1 hr extension', async ({
    page,
  }) => {
    const pageErrors: string[] = [];
    page.on('pageerror', (err) => pageErrors.push(err.message));

    await page.goto('/');

    // 1. Open SlotSelector from first facility card
    await page.getByRole('button', { name: 'Select Bay' }).first().click();

    // 2. Select first available parking bay
    const availableBay = page.locator('button[aria-label*="status available"]').first();
    await expect(availableBay).toBeVisible();
    await availableBay.click();
    await page.getByRole('button', { name: 'Proceed to Reservation' }).click();

    // 3. Enter Gujarat RTO plate and confirm RTO lookup badge renders
    const plateInput = page.locator('#res-license-plate');
    await plateInput.fill('GJ-03-ER-8842');
    await expect(page.getByText(/Verified Gujarat RTO \(GJ-03/i)).toBeVisible();

    await page.getByRole('button', { name: 'Proceed to Payment Options' }).click();

    // 4. Launch Razorpay Test Sandbox Simulator & authorize payment
    await page.getByRole('button', { name: /Pay ₹.* in Test Mode/i }).click();
    await expect(page.getByText('Razorpay Checkout', { exact: true })).toBeVisible();
    await page.getByRole('button', { name: /Authorize & Pay ₹/i }).click();

    // 5. Verify Digital Parking Pass confirmation
    await expect(page.getByText('ZIPSPOT PASS', { exact: true })).toBeVisible();
    await expect(page.getByText('ACTIVE PASS', { exact: true })).toBeVisible();

    // 6. Open My Reservations & extend pass by +1 hr
    await page.getByRole('button', { name: 'View in My Bookings' }).click();
    await expect(page.getByRole('button', { name: '+1 hr' }).first()).toBeVisible();
    await page.getByRole('button', { name: '+1 hr' }).first().click();
    await expect(page.getByText(/Extended to /i).first()).toBeVisible();

    expect(pageErrors).toEqual([]);
  });
});
