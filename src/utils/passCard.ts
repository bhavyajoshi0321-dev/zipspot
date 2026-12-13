import type { Booking } from '../types';
import { buildQrMatrix } from './qrMatrix';

/**
 * Renders a crisp printable/shareable PNG Digital Parking Pass card and triggers download
 */
export function downloadParkingPassPng(booking: Booking): boolean {
  if (typeof document === 'undefined') return false;

  const width = 760;
  const height = 980;
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d');
  if (!ctx) return false;

  // Outer card background
  ctx.fillStyle = '#0B111A';
  ctx.fillRect(0, 0, width, height);

  // Inner white ticket card
  const pad = 32;
  ctx.fillStyle = '#FFFFFF';
  ctx.beginPath();
  ctx.roundRect(pad, pad, width - pad * 2, height - pad * 2, 28);
  ctx.fill();

  // Top emerald header banner
  ctx.fillStyle = '#059669';
  ctx.beginPath();
  ctx.roundRect(pad, pad, width - pad * 2, 132, [28, 28, 0, 0]);
  ctx.fill();

  ctx.fillStyle = '#FFFFFF';
  ctx.font = 'bold 34px system-ui, -apple-system, sans-serif';
  ctx.fillText('ZipSpot Entry Pass', pad + 36, pad + 62);

  ctx.fillStyle = '#D1FAE5';
  ctx.font = 'bold 18px monospace';
  ctx.fillText(`REF: ${booking.bookingReference}  •  ${booking.status.toUpperCase()}`, pad + 36, pad + 100);

  // QR Code container
  const qrBoxSize = 310;
  const qrX = (width - qrBoxSize) / 2;
  const qrY = pad + 168;
  ctx.fillStyle = '#F8FAFC';
  ctx.strokeStyle = '#10B981';
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.roundRect(qrX - 18, qrY - 18, qrBoxSize + 36, qrBoxSize + 36, 20);
  ctx.fill();
  ctx.stroke();

  const matrix = buildQrMatrix(booking.qrPayload);
  const cell = qrBoxSize / matrix.length;
  ctx.fillStyle = '#0A192F';
  matrix.forEach((row, rIdx) => {
    row.forEach((filled, cIdx) => {
      if (filled) {
        ctx.fillRect(qrX + cIdx * cell, qrY + rIdx * cell, cell + 0.4, cell + 0.4);
      }
    });
  });

  // Details grid
  const drawField = (label: string, val: string, x: number, y: number) => {
    ctx.fillStyle = '#64748B';
    ctx.font = 'bold 15px system-ui, sans-serif';
    ctx.fillText(label, x, y);
    ctx.fillStyle = '#0F172A';
    ctx.font = 'bold 22px system-ui, sans-serif';
    ctx.fillText(val.slice(0, 34), x, y + 30);
  };

  const baseY = qrY + qrBoxSize + 72;
  drawField('FACILITY', booking.facilityName, pad + 40, baseY);
  drawField('RESERVED BAY', `BAY ${booking.slotId} (Level ${booking.floor})`, pad + 40, baseY + 84);
  drawField('VEHICLE PLATE', booking.vehiclePlate, width / 2 + 20, baseY + 84);
  drawField('DATE & TIME WINDOW', `${booking.date}  |  ${booking.startTime} - ${booking.endTime}`, pad + 40, baseY + 168);
  drawField('TOTAL PAID (INCL. GST)', `INR ${booking.totalAmount.toFixed(2)} (${booking.durationHours} hrs)`, width / 2 + 20, baseY + 168);

  // Footer strip
  ctx.fillStyle = '#059669';
  ctx.font = 'bold 16px monospace';
  ctx.fillText('ZERO-CONTACT ALPR & QR GATE ACCESS • GUJARAT', pad + 40, height - pad - 34);

  const dataUrl = canvas.toDataURL('image/png');
  const link = document.createElement('a');
  link.href = dataUrl;
  link.download = `${booking.bookingReference}-pass.png`;
  link.click();
  return true;
}
