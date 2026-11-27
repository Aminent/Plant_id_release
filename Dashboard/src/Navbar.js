import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AppBar, Toolbar, Typography, Button, IconButton,
  Drawer, List, ListItem, ListItemButton, ListItemIcon,
  ListItemText, Box, Divider, Switch, FormControlLabel
} from '@mui/material';
import MenuIcon from '@mui/icons-material/Menu';
import DashboardIcon from '@mui/icons-material/Dashboard';
import PeopleIcon from '@mui/icons-material/People';
import BarChartIcon from '@mui/icons-material/BarChart';
import ListAltIcon from '@mui/icons-material/ListAlt';
import LogoutIcon from '@mui/icons-material/Logout';
import Brightness4Icon from '@mui/icons-material/Brightness4';
import Brightness7Icon from '@mui/icons-material/Brightness7';
import { useTheme } from './ThemeContext'; 

export default function Navbar({ onLogout, activeItem, setActiveItem }) {
  const [drawerOpen, setDrawerOpen] = useState(false);
  const navigate = useNavigate();
  const { themeMode, toggleTheme } = useTheme(); // Get theme state and toggle function
  const isDarkMode = themeMode === 'dark';

  const toggleDrawer = (open) => () => {
    setDrawerOpen(open);
  };

  const drawerItems = [
    { text: 'Dashboard', icon: <DashboardIcon />, path: '/dashboard' },
    { text: 'Utilisateurs', icon: <PeopleIcon />, path: '/utilisateurs' },
    { text: 'Statistiques', icon: <BarChartIcon />, path: '/statistiques' },
    { text: 'Détails', icon: <ListAltIcon />, path: '/details' },
  ];

  const handleItemClick = (item) => {
    setActiveItem(item.text);
    navigate(item.path);
    setDrawerOpen(false);
  };

  return (
    <>
      {/* Add a placeholder div to prevent content from being hidden under the fixed navbar */}
      <Box sx={{ height: '96px' }} /> {/* Height matches the AppBar height */}
      
      <AppBar 
        position="fixed" 
        sx={{ 
          backgroundColor: 'transparent', // Make background transparent
          backdropFilter: 'blur(5px)', // Add blur effect
          WebkitBackdropFilter: 'blur(5px)', // For Safari support
          boxShadow: 'none', // Remove shadow
          borderBottom: (theme) => `1px solid ${theme.palette.mode === 'dark' ? 'rgba(255, 255, 255, 0.1)' : 'rgba(0, 0, 0, 0.1)'}`, // Subtle border
          zIndex: (theme) => theme.zIndex.drawer + 1,
          width: '100%',
          top: 0
        }}
      >
        <Toolbar sx={{ display: 'flex', justifyContent: 'space-between' }}>
          <Box sx={{ display: 'flex', alignItems: 'center' }}>
            {/* Logo on the left inside navbar */}
            <img 
              src="/plantproject.png" 
              alt="plantproject logo" 
              style={{ 
                height: 80, 
                marginRight: 16, 
                borderRadius: 4, 
                objectFit: 'contain',
                filter: isDarkMode ? 'brightness(1.1)' : 'none' // Slightly brighter in dark mode
              }} 
            />

            {/* Menu button */}
            <IconButton
              edge="start"
              color="inherit"
              aria-label="menu"
              onClick={toggleDrawer(true)}
              sx={{ mr: 1 }}
            >
              <MenuIcon color='primary'/>
            </IconButton>

            {/* Title */}
            <Typography 
              variant="h6" 
              component="div"
              
              color='primary'
              fontFamily={'cursive'}
              fontSize={20}
              fontWeight={400}
            >
              🌿 Dashboard Admin
            </Typography>
          </Box>

          <Box sx={{ display: 'flex', alignItems: 'center' }}>
            {/* Theme Toggle */}
            <IconButton 
              color="inherit" 
              onClick={toggleTheme} 
              aria-label="toggle dark mode"
              sx={{ 
                mr: 1,
                color: (theme) => theme.palette.mode === 'dark' ? '#ffffff' : '#2e7d32',
              }}
            >
              {isDarkMode ? <Brightness7Icon /> : <Brightness4Icon />}
            </IconButton>

            {/* Logout button */}
            <Button 
              onClick={onLogout} 
              startIcon={<LogoutIcon />}
              sx={{ 
                color: (theme) => theme.palette.mode === 'dark' ? '#ffffff' : '#2e7d32',
              }}
            >
              Déconnexion
            </Button>
          </Box>
        </Toolbar>
      </AppBar>

      <Drawer 
        anchor="left" 
        open={drawerOpen} 
        onClose={toggleDrawer(false)}
        PaperProps={{
          sx: {
            backgroundColor: 'background.drawer',
            width: 280,
            borderTopRightRadius: 20,
            borderBottomRightRadius: 20,
            boxShadow: (theme) => `4px 0 12px ${theme.palette.mode === 'dark' ? 'rgba(0, 0, 0, 0.5)' : 'rgba(46, 125, 50, 0.3)'}`,
            marginTop: '76px', // Add top margin to position drawer below AppBar
            height: 'calc(100% - 76px)', // Adjust height to account for AppBar
          }
        }}
        SlideProps={{
          style: { top: '76px' }, // Position the sliding part below AppBar
        }}
        variant="temporary"
      >
        <Box
          sx={{ 
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
          }}
          role="presentation"
        >
          {/* Logo inside drawer at top */}
          <Box
            sx={{ 
              display: 'flex', 
              justifyContent: 'center', 
              alignItems: 'center', 
              padding: 3,
              background: (theme) => theme.palette.mode === 'dark' 
                ? 'linear-gradient(145deg, #2a3b31 0%, #1f2d26 100%)' 
                : 'linear-gradient(145deg, #e6f5e6 0%, #c8e6c9 100%)',
              mb: 2,
            }}
          >
            <img
              src="/plantproject.png"
              alt="plantproject Logo"
              style={{
                height: 70,
                objectFit: 'contain',
                borderRadius: 8,
                filter: isDarkMode ? 'brightness(1.1)' : 'none', // Slightly brighter in dark mode
                boxShadow: isDarkMode ? '0px 2px 3px rgba(0,0,0,0.3)' : '0px 2px 3px rgba(0,0,0,0.2)'
              }}
            />
          </Box>

          <Typography
            variant="subtitle1"
            sx={{
              pl: 3,
              pb: 1,
              fontWeight: 600,
              color: 'text.accent',
              letterSpacing: '0.5px',
              fontSize: '0.9rem',
              textTransform: 'uppercase'
            }}
          >
            Menu Principal
          </Typography>
          
          <Divider sx={{ mx: 2, backgroundColor: 'divider' }} />

          {/* Drawer items list */}
          <List sx={{ flexGrow: 1, pt: 2 }}>
            {drawerItems.map((item) => (
              <ListItem key={item.text} disablePadding sx={{ mb: 1 }}>
                <ListItemButton
                  onClick={() => handleItemClick(item)}
                  sx={{
                    borderRadius: 2,
                    mx: 2,
                    py: 1.5,
                    position: 'relative',
                    backgroundColor: activeItem === item.text ? 'background.accent' : 'transparent',
                    '&:hover': {
                      backgroundColor: activeItem === item.text ? 'background.accentHover' : 'background.highlight',
                    },
                    '&::before': activeItem === item.text ? {
                      content: '""',
                      position: 'absolute',
                      left: 0,
                      top: '50%',
                      height: '60%',
                      width: '4px',
                      backgroundColor: '#8adbb6',
                      transform: 'translateY(-50%)',
                      borderRadius: '0 4px 4px 0'
                    } : {}
                  }}
                >
                  <ListItemIcon 
                    sx={{ 
                      color: activeItem === item.text ? 'primary.main' : 'primary.light',
                      minWidth: '40px'
                    }}
                  >
                    {item.icon}
                  </ListItemIcon>
                  <ListItemText 
                    primary={item.text} 
                    primaryTypographyProps={{
                      fontWeight: activeItem === item.text ? 'bold' : 'medium',
                      fontSize: '0.95rem',
                      color: activeItem === item.text ? 'primary.dark' : 'text.primary',
                    }}
                  />
                </ListItemButton>
              </ListItem>
            ))}
          </List>
          
          <Divider sx={{ mx: 2, mb: 2, backgroundColor: 'divider' }} />
          
          {/* Theme toggle in drawer */}
          <Box sx={{ px: 3, mb: 2 }}>
            <FormControlLabel
              control={
                <Switch 
                  checked={isDarkMode}
                  onChange={toggleTheme}
                  color="primary"
                />
              }
              label={
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                  {isDarkMode ? <Brightness7Icon fontSize="small" /> : <Brightness4Icon fontSize="small" />}
                  <Typography variant="body2">
                    {isDarkMode ? "Mode Clair" : "Mode Sombre"}
                  </Typography>
                </Box>
              }
            />
          </Box>
          
          {/* Bottom logout section */}
          <Box sx={{ p: 2 }}>
            <Button 
              fullWidth
              variant="outlined"
              startIcon={<LogoutIcon />}
              onClick={onLogout}
              sx={{
                borderColor: 'primary.main',
                color: 'primary.main',
                borderRadius: 2,
                textTransform: 'none',
                py: 1,
                '&:hover': {
                  backgroundColor: 'action.hover',
                  borderColor: 'primary.dark',
                }
              }}
            >
              Déconnexion
            </Button>
          </Box>
        </Box>
      </Drawer>
    </>
  );
}