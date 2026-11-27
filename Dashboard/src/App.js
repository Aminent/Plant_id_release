import React, { useState, useEffect, useMemo, useCallback } from "react";
import { auth, db } from "./firebase";
import {
  signInWithEmailAndPassword,
  signOut,
  onAuthStateChanged
} from "firebase/auth";
import { collectionGroup, getDocs } from "firebase/firestore";
import { Box, Button, Container, TextField, Typography, Paper, CssBaseline, Dialog, DialogTitle, DialogContent, DialogActions } from "@mui/material";
import Navbar from "./Navbar";
import { BrowserRouter as Router, Routes, Route, Navigate } from "react-router-dom";
import DashboardPage from "./DashboardPage";
import UtilisateursPage from "./UsersPage";
import DetailsPageComponent from "./details"; 
import BackgroundWrapper from "./BackgroundWrapper";
import { ThemeProvider } from "./ThemeContext";

function App() {
  const [email, setEmail] = useState(() => localStorage.getItem("email") || "");
  const [password, setPassword] = useState("");
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [searches, setSearches] = useState([]);
  const [sortConfig, setSortConfig] = useState({ key: null, direction: 'asc' });
  const [dateFilter, setDateFilter] = useState("");
  const [activePage, setActivePage] = useState("Dashboard");
  
  // Inactivity logout states
  const [showWarningDialog, setShowWarningDialog] = useState(false);
  const [warningCountdown, setWarningCountdown] = useState(60);
  
  const INACTIVITY_MS = 15 * 60 * 1000; // 15 minutes
  const WARNING_MS = 60 * 1000;         // 1 minute warning before logout

  // Handle automatic logout
  const handleAutoLogout = useCallback(async () => {
    setShowWarningDialog(false);
    setWarningCountdown(60);
    
    try {
      await signOut(auth);
      localStorage.removeItem("email");
      setIsLoggedIn(false);
      alert("Vous avez été déconnecté pour cause d'inactivité.");
    } catch (_) {}
  }, []);

  const handleLogout = async () => {
    setShowWarningDialog(false);
    setWarningCountdown(60);
    await signOut(auth);
    localStorage.removeItem("email");
    setIsLoggedIn(false);
  };

  const extendSession = () => {
    setShowWarningDialog(false);
    setWarningCountdown(60);
  };

  // Activity event listeners
  useEffect(() => {
    if (!isLoggedIn) return;

    let inactivityTimeout;
    let warningTimeout;
    let countdownInterval;

    const startTimers = () => {
      if (inactivityTimeout) clearTimeout(inactivityTimeout);
      if (warningTimeout) clearTimeout(warningTimeout);
      if (countdownInterval) clearInterval(countdownInterval);

      setShowWarningDialog(false);

      warningTimeout = setTimeout(() => {
        setShowWarningDialog(true);
        setWarningCountdown(60);

        countdownInterval = setInterval(() => {
          setWarningCountdown(prev => {
            if (prev <= 1) {
              handleAutoLogout();
              return 0;
            }
            return prev - 1;
          });
        }, 1000);
      }, INACTIVITY_MS - WARNING_MS);

      inactivityTimeout = setTimeout(() => {
        handleAutoLogout();
      }, INACTIVITY_MS);
    };

    const events = ['mousedown', 'mousemove', 'keypress', 'scroll', 'touchstart', 'click'];
    events.forEach(event => document.addEventListener(event, startTimers, true));

    const initialDelay = setTimeout(startTimers, 2000);

    return () => {
      clearTimeout(initialDelay);
      clearTimeout(inactivityTimeout);
      clearTimeout(warningTimeout);
      clearInterval(countdownInterval);
      events.forEach(event => document.removeEventListener(event, startTimers, true));
    };
  }, [isLoggedIn, handleAutoLogout]);

  // Cleanup timers when component unmounts
  useEffect(() => {
    return () => {
      if (inactivityTimer.current) clearTimeout(inactivityTimer.current);
      if (warningTimer.current) clearTimeout(warningTimer.current);
      if (countdownTimer.current) clearInterval(countdownTimer.current);
    };
  }, []);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, async (user) => {
      if (user) {
        setIsLoggedIn(true);
        // Only load data if user has permissions, handle errors gracefully
        try {
          await loadData();
        } catch (_) {}
      } else {
        setIsLoggedIn(false);
        setSearches([]);
      }
    });
    return () => unsub();
  }, []);
  
  const loadData = async () => {
    try {
      const snapshot = await getDocs(collectionGroup(db, "plant_history"));
      const data = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
        region: doc.data().region || "Non spécifié",
      }));
      setSearches(data);
    } catch (error) {
      setSearches([]);
      throw error;
    }
  };

  const handleLogin = async () => {
    try {
      await signInWithEmailAndPassword(auth, email, password);
      localStorage.setItem("email", email);
    } catch (_) {
      alert("Erreur de connexion !");
    }
  };

  const handleSort = (key) => {
    setSortConfig((prev) => ({
      key,
      direction: prev.key === key && prev.direction === "asc" ? "desc" : "asc",
    }));
  };

  const filteredSearches = useMemo(() => {
    if (!dateFilter) return searches;
    return searches.filter((s) => s.dateTime?.startsWith(dateFilter));
  }, [searches, dateFilter]);

  const sortedSearches = useMemo(() => {
    if (!sortConfig.key) return filteredSearches;
    return [...filteredSearches].sort((a, b) => {
      const aVal = a[sortConfig.key] ?? '';
      const bVal = b[sortConfig.key] ?? '';
      return sortConfig.direction === "asc"
        ? String(aVal).localeCompare(String(bVal))
        : String(bVal).localeCompare(String(aVal));
    });
  }, [filteredSearches, sortConfig]);

  const AppContent = () => {
    if (!isLoggedIn) {
      return (
        <Container maxWidth="xs" sx={{ textAlign: "center" }}>
          <Paper elevation={3} sx={{ mt: 12, p: 4 }}>
            {/* Logo */}
            <Box sx={{ mb: 3 }}>
              <img
                src="/plantproject.png" 
                alt="Plant Project Logo"
                style={{ maxWidth: "150px", height: "auto", margin: "0 auto", display: "block" }}
              />
            </Box>

            <Typography variant="h5" align="center" gutterBottom>
              Connexion admin 🔐
            </Typography>
            <TextField
              fullWidth
              margin="normal"
              label="Email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              autoComplete="email"
              InputLabelProps={{ shrink: true }}
            />
            <TextField
              fullWidth
              margin="normal"
              label="Mot de passe"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              autoComplete="current-password"
              InputLabelProps={{ shrink: true }}
              onKeyDown={(e) => { if (e.key === 'Enter') handleLogin(); }}
            />
            <Button
              fullWidth
              variant="contained"
              sx={{ mt: 2 }}
              onClick={handleLogin}
            >
              Se connecter
            </Button>
          </Paper>
        </Container>
      );
    }

    return (
      <Router>
        <Navbar onLogout={handleLogout} activeItem={activePage} setActiveItem={setActivePage} />
        
        <Routes>
          <Route path="/" element={<Navigate to="/dashboard" />} />
          <Route path="/dashboard" element={<DashboardPage searches={searches} />} />
          <Route path="/statistiques" element={<StatistiquesPage />} />
          <Route path="/utilisateurs" element={<UtilisateursPage />} />
          <Route path="/details" element={<DetailsPageComponent 
            searches={sortedSearches}
            dateFilter={dateFilter}
            setDateFilter={setDateFilter}
            handleSort={handleSort}
            sortConfig={sortConfig}
          />} />
        </Routes>
      </Router>
    );
  };

  return (
    <ThemeProvider>
      <CssBaseline />
      <BackgroundWrapper>
        <AppContent />
        
        {/* Inactivity Warning Dialog */}
        <Dialog 
          open={showWarningDialog} 
          onClose={() => {}} // Prevent closing by clicking outside
          disableEscapeKeyDown // Prevent closing with Escape key
          maxWidth="sm"
          fullWidth
        >
          <DialogTitle>
            ⚠️ Session expirée bientôt
          </DialogTitle>
          <DialogContent>
            <Typography>
              Votre session va expirer dans <strong>{warningCountdown}</strong> secondes par manque d'activité.
            </Typography>
            <Typography sx={{ mt: 1 }}>
              Voulez-vous rester connecté ?
            </Typography>
          </DialogContent>
          <DialogActions>
            <Button onClick={handleAutoLogout} color="secondary">
              Se déconnecter
            </Button>
            <Button onClick={extendSession} variant="contained" color="primary">
              Rester connecté
            </Button>
          </DialogActions>
        </Dialog>
      </BackgroundWrapper>
    </ThemeProvider>
  );
}

// Placeholder component for statistics page
function StatistiquesPage() {
  return (
    <Container maxWidth="lg" sx={{ mt: 4 }}>
      <Paper sx={{ p: 3 }}>
        <Typography variant="h5" gutterBottom>
          📊 Statistiques
        </Typography>
        <Typography>
          Cette page est en cours de développement.
        </Typography>
      </Paper>
    </Container>
  );
}
export default App;