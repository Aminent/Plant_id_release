import { createTheme } from '@mui/material/styles';

// Define light theme
export const lightTheme = createTheme({
  palette: {
    mode: 'light',
    primary: {
      main: '#5c9b5c',
      light: '#5c9b5c',
      dark: '#1b5e20',
      contrastText: '#ffffff',
    },
    secondary: {
      main: '#558b2f',
      light: '#85bb5c',
      dark: '#33691e',
      contrastText: '#ffffff',
    },
    background: {
      default: '#f5f8f5',
      paper: '#ffffff',
      drawer: '#f9fdf7',
      accent: '#e6f5e6',
      accentHover: '#d7ebd7',
      highlight: '#e9f5e9',
    },
    text: {
      primary: '#3e4840',
      secondary: '#5c6b60',
      accent: '#2e7d32',
    },
    divider: '#c8e6c9',
  },
});

// Define dark theme
export const darkTheme = createTheme({
  palette: {
    mode: 'dark',
    primary: {
      main: '#43a047',
      light: '#76d275',
      dark: '#2e7d32',
      contrastText: '#ffffff',
    },
    secondary: {
      main: '#689f38',
      light: '#99d066',
      dark: '#558b2f',
      contrastText: '#ffffff',
    },
    background: {
      default: '#1c2521',
      paper: '#263238',
      drawer: '#1f2d26',
      accent: '#2d3e35',
      accentHover: '#324a3d',
      highlight: '#2a3b31',
    },
    text: {
      primary: '#e0e0e0',
      secondary: '#b0bec5',
      accent: '#81c784',
    },
    divider: '#385241',
  },
});