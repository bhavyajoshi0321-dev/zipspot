import React, { useState } from 'react';
import { Building2 } from 'lucide-react';

interface ImageWithFallbackProps {
  src: string;
  fallbackSrc?: string;
  alt: string;
  aspectRatio?: string;
  style?: React.CSSProperties;
  className?: string;
  loading?: 'lazy' | 'eager';
}

export const ImageWithFallback: React.FC<ImageWithFallbackProps> = ({
  src,
  fallbackSrc,
  alt,
  aspectRatio = '16/9',
  style,
  className,
  loading = 'lazy',
}) => {
  const [prevSrc, setPrevSrc] = useState(src);
  const [currentSrc, setCurrentSrc] = useState(src);
  const [hasError, setHasError] = useState(false);
  const [isLoaded, setIsLoaded] = useState(false);

  if (src !== prevSrc) {
    setPrevSrc(src);
    setCurrentSrc(src);
    setHasError(false);
    setIsLoaded(false);
  }

  const handleError = () => {
    if (fallbackSrc && currentSrc !== fallbackSrc) {
      setCurrentSrc(fallbackSrc);
    } else {
      setHasError(true);
    }
  };

  return (
    <div
      style={{
        position: 'relative',
        width: '100%',
        height: '100%',
        aspectRatio,
        overflow: 'hidden',
        backgroundColor: '#0F172A',
        ...style,
      }}
      className={className}
    >
      {/* Loading Skeleton Shimmer */}
      {!isLoaded && !hasError && (
        <div
          style={{
            position: 'absolute',
            inset: 0,
            background: 'linear-gradient(90deg, #1E293B 25%, #334155 50%, #1E293B 75%)',
            backgroundSize: '200% 100%',
            animation: 'shimmer 1.5s infinite',
            zIndex: 1,
          }}
        />
      )}

      {/* Actual Image */}
      {!hasError ? (
        <img
          src={currentSrc}
          alt={alt}
          loading={loading}
          onLoad={() => setIsLoaded(true)}
          onError={handleError}
          style={{
            width: '100%',
            height: '100%',
            objectFit: 'cover',
            display: 'block',
            transition: 'opacity 0.3s ease, transform 0.4s ease',
            opacity: isLoaded ? 1 : 0,
          }}
        />
      ) : (
        /* Meaningful Fallback Container */
        <div
          style={{
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            background: 'linear-gradient(135deg, #0F172A 0%, #064E3B 100%)',
            color: '#FFFFFF',
            padding: '16px',
            textAlign: 'center',
          }}
        >
          <div
            style={{
              width: 44,
              height: 44,
              borderRadius: '12px',
              background: 'rgba(16, 185, 129, 0.2)',
              border: '1px solid #10B981',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              marginBottom: '8px',
            }}
          >
            <Building2 size={24} color="#34D399" />
          </div>
          <span style={{ fontSize: '0.85rem', fontWeight: 700, color: '#F8FAFC' }}>
            {alt}
          </span>
          <span style={{ fontSize: '0.75rem', color: '#94A3B8', marginTop: '2px' }}>
            Verified Smart Facility
          </span>
        </div>
      )}
    </div>
  );
};
