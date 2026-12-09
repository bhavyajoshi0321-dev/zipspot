import React from 'react';

interface QRCodeDisplayProps {
  value: string;
  size?: number;
}

export const QRCodeDisplay: React.FC<QRCodeDisplayProps> = ({ value, size = 160 }) => {
  // Generate deterministic 21x21 grid based on value hash
  const gridSize = 21;
  const grid: boolean[][] = Array.from({ length: gridSize }, () => Array(gridSize).fill(false));

  // Finder pattern helper (7x7 with 3x3 solid center)
  const drawFinder = (startX: number, startY: number) => {
    for (let r = 0; r < 7; r++) {
      for (let c = 0; c < 7; c++) {
        const isBorder = r === 0 || r === 6 || c === 0 || c === 6;
        const isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
        grid[startY + r][startX + c] = isBorder || isCenter;
      }
    }
  };

  // Top-left, Top-right, Bottom-left finders
  drawFinder(0, 0);
  drawFinder(gridSize - 7, 0);
  drawFinder(0, gridSize - 7);

  // Simple hash for deterministic inner modules
  let hash = 0;
  for (let i = 0; i < value.length; i++) {
    hash = (hash * 31 + value.charCodeAt(i)) % 1000000007;
  }

  for (let r = 0; r < gridSize; r++) {
    for (let c = 0; c < gridSize; c++) {
      // Skip finder pattern zones
      const inTL = r < 8 && c < 8;
      const inTR = r < 8 && c >= gridSize - 8;
      const inBL = r >= gridSize - 8 && c < 8;
      if (inTL || inTR || inBL) continue;

      // Timing tracks
      if (r === 6 || c === 6) {
        grid[r][c] = (r + c) % 2 === 0;
        continue;
      }

      // Hash-derived fill
      const pseudoVal = (hash ^ (r * 37 + c * 43)) % 100;
      grid[r][c] = pseudoVal < 48;
    }
  }

  const cellSize = size / gridSize;

  return (
    <svg
      width={size}
      height={size}
      viewBox={`0 0 ${size} ${size}`}
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      style={{ display: 'block', borderRadius: '8px', background: '#ffffff', padding: '6px' }}
      aria-label={`QR Code for ${value}`}
    >
      <rect width={size} height={size} fill="#ffffff" />
      {grid.map((row, rIdx) =>
        row.map((cell, cIdx) => {
          if (!cell) return null;
          return (
            <rect
              key={`${rIdx}-${cIdx}`}
              x={cIdx * cellSize}
              y={rIdx * cellSize}
              width={cellSize + 0.3}
              height={cellSize + 0.3}
              fill="#0A192F"
              rx={0.8}
            />
          );
        })
      )}
    </svg>
  );
};
