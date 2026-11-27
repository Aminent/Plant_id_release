import React from 'react';
import { Box } from '@mui/material';

// This component wraps your application content and applies a background image
const BackgroundWrapper = ({ children }) => {
  return (
    <Box
      sx={{
        minHeight: '100vh',
        width: '100%',
        backgroundImage: 'url(/bg_plant2.jpg)', // Your specific background image
        backgroundSize: 'cover',
        backgroundPosition: 'center',
        backgroundRepeat: 'no-repeat',
        backgroundAttachment: 'fixed', // This keeps the background fixed while scrolling
        position: 'relative',
        '&::before': {
          content: '""',
          position: 'absolute',
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          backgroundColor: 'rgba(255, 255, 255, 0.6)', // Overlay to improve readability (white with 70% opacity)
          zIndex: 0,
        },
      }}
    >
      <Box
        sx={{
          position: 'relative',
          zIndex: 1, // Place content above the overlay
          minHeight: '100vh',
        }}
      >
        {children}
      </Box>
    </Box>
  );
};

export default BackgroundWrapper;