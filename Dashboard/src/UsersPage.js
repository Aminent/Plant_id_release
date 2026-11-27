import React, { useState, useEffect } from "react";
import { auth, db } from "./firebase";
import {
  EmailAuthProvider,
  reauthenticateWithCredential,
  updatePassword,
  createUserWithEmailAndPassword
} from "firebase/auth";
import { setDoc, doc } from "firebase/firestore";
import {
  Box, Button, Container, TextField, Typography,
  Paper, Tabs, Tab, FormControl, InputLabel,
  Select, MenuItem, Divider, Alert
} from "@mui/material";

function UtilisateursPage() {
  // Tab state
  const [tabValue, setTabValue] = useState(0);
  
  // Password change states
  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState({ text: "", type: "" });
  const [showPassword, setShowPassword] = useState({
    current: false,
    new: false,
    confirm: false,
    newUser: false
  });
  const [userEmail, setUserEmail] = useState("");
  
  // New user creation states
  const [newUserEmail, setNewUserEmail] = useState("");
  const [newUserPassword, setNewUserPassword] = useState("");
  const [newUserRole, setNewUserRole] = useState("user");
  const [createUserLoading, setCreateUserLoading] = useState(false);
  const [createUserMessage, setCreateUserMessage] = useState({ text: "", type: "" });

  useEffect(() => {
    // Get current user's email
    const user = auth.currentUser;
    if (user) {
      setUserEmail(user.email);
    }
  }, []);

  const handleTabChange = (event, newValue) => {
    setTabValue(newValue);
  };

  const handleTogglePasswordVisibility = (field) => {
  // Use the functional update pattern to ensure latest state
  setShowPassword(prev => ({
    ...prev,
    [field]: !prev[field]
  }));
  
  // Apply a timeout to refocus on the input field
  setTimeout(() => {
    // Find the correct input field and focus it
    const inputFields = document.querySelectorAll('input[type="text"], input[type="password"]');
    for (let input of inputFields) {
      if (input.labels && input.labels[0] && 
         (input.labels[0].textContent.includes("actuel") && field === "current") ||
         (input.labels[0].textContent.includes("Nouveau") && field === "new") ||
         (input.labels[0].textContent.includes("Confirmer") && field === "confirm") ||
         (field === "newUser" && input.value === newUserPassword)) {
        input.focus();
        break;
      }
    }
  }, 10);
};

  const handleChangePassword = async () => {
    // Clear previous messages
    setMessage({ text: "", type: "" });
    
    // Validation
    if (!currentPassword || !newPassword || !confirmPassword) {
      setMessage({ text: "Veuillez remplir tous les champs", type: "error" });
      return;
    }
    
    if (newPassword !== confirmPassword) {
      setMessage({ text: "Les nouveaux mots de passe ne correspondent pas", type: "error" });
      return;
    }
    
    if (newPassword.length < 6) {
      setMessage({ text: "Le nouveau mot de passe doit contenir au moins 6 caractères", type: "error" });
      return;
    }
    
    setLoading(true);
    
    try {
      // Get current user
      const user = auth.currentUser;
      if (!user) {
        setMessage({ text: "Vous devez être connecté pour effectuer cette action", type: "error" });
        setLoading(false);
        return;
      }
      
      // Create credential with email and current password
      const credential = EmailAuthProvider.credential(
        user.email,
        currentPassword
      );
      
      // Reauthenticate
      await reauthenticateWithCredential(user, credential);
      
      // Change password
      await updatePassword(user, newPassword);
      
      // Success
      setMessage({ text: "Mot de passe modifié avec succès", type: "success" });
      
      // Clear form
      setCurrentPassword("");
      setNewPassword("");
      setConfirmPassword("");
    } catch (error) {
      // Handle specific errors
      if (error.code === 'auth/wrong-password') {
        setMessage({ text: "Le mot de passe actuel est incorrect", type: "error" });
      } else {
        setMessage({ text: `Erreur: ${error.message}`, type: "error" });
      }
    } finally {
      setLoading(false);
    }
  };

  const handleCreateNewUser = async () => {
    // Clear previous messages
    setCreateUserMessage({ text: "", type: "" });
    
    // Validation
    if (!newUserEmail || !newUserPassword) {
      setCreateUserMessage({ text: "Veuillez remplir tous les champs obligatoires", type: "error" });
      return;
    }
    
    if (newUserPassword.length < 6) {
      setCreateUserMessage({ text: "Le mot de passe doit contenir au moins 6 caractères", type: "error" });
      return;
    }
    
    setCreateUserLoading(true);
    
    try {
      // Create new user with email and password
      const userCredential = await createUserWithEmailAndPassword(
        auth,
        newUserEmail,
        newUserPassword
      );
      
      const user = userCredential.user;
      
      // Store user role in Firestore
      await setDoc(doc(db, "users", user.uid), {
        email: newUserEmail,
        role: newUserRole,
        createdAt: new Date()
      });
      
      // Success
      setCreateUserMessage({ 
        text: `Nouvel utilisateur ${newUserRole} créé avec succès: ${newUserEmail}`, 
        type: "success" 
      });
      
      // Clear form
      setNewUserEmail("");
      setNewUserPassword("");
      setNewUserRole("user");
    } catch (error) {
      // Handle specific errors
      if (error.code === 'auth/email-already-in-use') {
        setCreateUserMessage({ text: "Cet email est déjà utilisé", type: "error" });
      } else {
        setCreateUserMessage({ text: `Erreur: ${error.message}`, type: "error" });
      }
    } finally {
      setCreateUserLoading(false);
    }
  };

  const renderPasswordTab = () => (
    <Box sx={{ maxWidth: 500, mx: "auto" }}>
      <Typography variant="subtitle1" sx={{ mb: 3, textAlign: "center" }}>
        Connecté en tant que: <strong>{userEmail}</strong>
      </Typography>
      
      {message.text && (
        <Box 
          sx={{ 
            p: 2, 
            mb: 3, 
            borderRadius: 1,
            backgroundColor: message.type === "success" ? "#e8f5e9" : "#ffebee",
            color: message.type === "success" ? "#2e7d32" : "#c62828"
          }}
        >
          {message.type === "success" ? "✅ " : "❌ "}
          {message.text}
        </Box>
      )}
      
      <Typography variant="h6" gutterBottom>
        Changer votre mot de passe
      </Typography>
      
      <Box sx={{ mb: 3 }}>
        <TextField
          fullWidth
          margin="normal"
          label="Mot de passe actuel"
          type={showPassword.current ? "text" : "password"}
          value={currentPassword}
          onChange={(e) => setCurrentPassword(e.target.value)}
          InputProps={{
  endAdornment: (
    <Box component="span" onClick={(e) => {
      // Stop the event from bubbling up and causing the TextField to lose focus
      e.preventDefault();
      e.stopPropagation();
      handleTogglePasswordVisibility("current");
    }}>
      <Button 
        type="button" 
        tabIndex={-1} // Prevent button from receiving focus
        sx={{ minWidth: "auto", color: "text.secondary" }}
      >
        {showPassword.current ? "🙈" : "👁️"}
      </Button>
    </Box>
  ),
}}
        />
        
        <TextField
          fullWidth
          margin="normal"
          label="Nouveau mot de passe"
          type={showPassword.new ? "text" : "password"}
          value={newPassword}
          onChange={(e) => setNewPassword(e.target.value)}
          InputProps={{
  endAdornment: (
    <Box component="span" onClick={(e) => {
      e.preventDefault();
      e.stopPropagation();
      handleTogglePasswordVisibility("new");
    }}>
      <Button type="button" tabIndex={-1} sx={{ minWidth: "auto", color: "text.secondary" }}>
        {showPassword.new ? "🙈" : "👁️"}
      </Button>
    </Box>
  ),
}}
        />

        <TextField
          fullWidth
          margin="normal"
          label="Confirmer nouveau mot de passe"
          type={showPassword.confirm ? "text" : "password"}
          value={confirmPassword}
          onChange={(e) => setConfirmPassword(e.target.value)}
          InputProps={{
  endAdornment: (
    <Box component="span" onClick={(e) => {
      e.preventDefault();
      e.stopPropagation();
      handleTogglePasswordVisibility("confirm");
    }}>
      <Button type="button" tabIndex={-1} sx={{ minWidth: "auto", color: "text.secondary" }}>
        {showPassword.confirm ? "🙈" : "👁️"}
      </Button>
    </Box>
  ),
}}
        />
        
        <Button
          fullWidth
          variant="contained"
          sx={{ 
            mt: 3,
            backgroundColor: "#2e7d32",
            '&:hover': {
              backgroundColor: "#1b5e20",
            }
          }}
          onClick={handleChangePassword}
          disabled={loading}
        >
          {loading ? "Traitement en cours..." : "Mettre à jour le mot de passe"}
        </Button>
      </Box>
      
      <Typography variant="body2" sx={{ mt: 2, color: "text.secondary" }}>
        ℹ️ Pour des raisons de sécurité, vous devez saisir votre mot de passe actuel pour confirmer votre identité avant de pouvoir le modifier.
      </Typography>
    </Box>
  );

  const renderCreateUserTab = () => (
    <Box sx={{ maxWidth: 500, mx: "auto" }}>
      {createUserMessage.text && (
        <Box 
          sx={{ 
            p: 2, 
            mb: 3, 
            borderRadius: 1,
            backgroundColor: createUserMessage.type === "success" ? "#e8f5e9" : "#ffebee",
            color: createUserMessage.type === "success" ? "#2e7d32" : "#c62828"
          }}
        >
          {createUserMessage.type === "success" ? "✅ " : "❌ "}
          {createUserMessage.text}
        </Box>
      )}
      
      <Typography variant="h6" gutterBottom>
        Créer un nouveau compte
      </Typography>
      
      <Box sx={{ mb: 3 }}>
        <TextField
          fullWidth
          required
          margin="normal"
          label="Email"
          type="email"
          value={newUserEmail}
          onChange={(e) => setNewUserEmail(e.target.value)}
        />
        
        <TextField
          fullWidth
          required
          margin="normal"
          label="Mot de passe"
          type={showPassword.newUser ? "text" : "password"}
          value={newUserPassword}
          onChange={(e) => setNewUserPassword(e.target.value)}
         InputProps={{
  endAdornment: (
    <Box component="span" onClick={(e) => {
      e.preventDefault();
      e.stopPropagation();
      handleTogglePasswordVisibility("newUser");
    }}>
      <Button type="button" tabIndex={-1} sx={{ minWidth: "auto", color: "text.secondary" }}>
        {showPassword.newUser ? "🙈" : "👁️"}
      </Button>
    </Box>
  ),
}}
          helperText="Le mot de passe doit contenir au moins 6 caractères"
        />
        
        <FormControl fullWidth margin="normal">
          <InputLabel id="user-role-label">Type de compte</InputLabel>
          <Select
            labelId="user-role-label"
            value={newUserRole}
            label="Type de compte"
            onChange={(e) => setNewUserRole(e.target.value)}
          >
            <MenuItem value="admin">👑 Administrateur</MenuItem>
            <MenuItem value="user">👤 Utilisateur standard</MenuItem>
          </Select>
        </FormControl>
        
        <Button
          fullWidth
          variant="contained"
          sx={{ 
            mt: 3,
            backgroundColor: "#2e7d32",
            '&:hover': {
              backgroundColor: "#1b5e20",
            }
          }}
          onClick={handleCreateNewUser}
          disabled={createUserLoading}
        >
          {createUserLoading ? "Création en cours..." : "Créer le compte"}
        </Button>
      </Box>
      
      <Alert severity="info" sx={{ mt: 2 }}>
        <Typography variant="body2">
          ℹ️ Les administrateurs ont accès à toutes les fonctionnalités de gestion, tandis que les utilisateurs standard ont des accès limités.
        </Typography>
      </Alert>
    </Box>
  );

  return (
    <Container maxWidth="md" sx={{ mt: 4 }}>
      <Paper sx={{ p: 4 }}>
        <Typography variant="h5" gutterBottom sx={{ mb: 3, color: "#2e7d32" }}>
          👤 Gestion du profil administrateur
        </Typography>
        
        <Tabs
          value={tabValue}
          onChange={handleTabChange}
          indicatorColor="primary"
          textColor="primary"
          variant="fullWidth"
          aria-label="admin tabs"
          sx={{ mb: 3 }}
        >
          <Tab label="Mon profil" />
          <Tab label="Créer un compte" />
        </Tabs>
        
        <Divider sx={{ mb: 3 }} />
        
        {tabValue === 0 && renderPasswordTab()}
        {tabValue === 1 && renderCreateUserTab()}
      </Paper>
    </Container>
  );
}

export default UtilisateursPage;