import React, { useState, useEffect, useMemo } from "react";
import { auth, db } from "./firebase";
import {
  signInWithEmailAndPassword,
  signOut,
  onAuthStateChanged,
} from "firebase/auth";
import { collectionGroup, getDocs } from "firebase/firestore";
import {
  BarChart, Bar, XAxis, YAxis, Tooltip,
  ResponsiveContainer, CartesianGrid, Legend, Cell
} from "recharts";
import _ from "lodash";

const COLORS = [
  "#0088FE", "#00C49F", "#FFBB28", "#FF8042", "#B620E0",
  "#FF4560", "#4CAF50", "#9C27B0", "#00ACC1", "#FF5722",
];


function App() {
  const [email, setEmail] = useState(() => localStorage.getItem("email") || "");
  const [password, setPassword] = useState("");
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [searches, setSearches] = useState([]);
  const [selectedRegion, setSelectedRegion] = useState(null);
  const [sortConfig, setSortConfig] = useState({ key: null, direction: 'asc' });
  const [dateFilter, setDateFilter] = useState("");

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, async (user) => {
      if (user) {
        setIsLoggedIn(true);
        await loadData();
      } else {
        setIsLoggedIn(false);
        setSearches([]);
      }
    });
    return () => unsub();
  }, []);

  const loadData = async () => {
    const snapshot = await getDocs(collectionGroup(db, "plant_history"));
    const data = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
      region: doc.data().region || "Non spécifié",
    }));
    setSearches(data);
  };

  const handleLogin = async () => {
    try {
      await signInWithEmailAndPassword(auth, email, password);
      localStorage.setItem("email", email);
    } catch (_) {
      alert("Erreur de connexion !");
    }
  };

  const handleLogout = async () => {
    await signOut(auth);
    localStorage.removeItem("email");
    setIsLoggedIn(false);
  };

  const groupedByRegion = _.groupBy(searches, "region");
  const filteredSearches = selectedRegion
    ? searches.filter((s) => s.region === selectedRegion)
    : searches;

  const regionData = Object.entries(groupedByRegion).map(([region, list]) => ({
    region,
    recherches: list.length,
  }));

  const topMaladies = useMemo(() => {
    const counts = {};
    searches.forEach((s) => {
      if (!s.isHealthy) counts[s.plantName] = (counts[s.plantName] || 0) + 1;
    });
    return Object.entries(counts).map(([name, value]) => ({ name, value }));
  }, [searches]);

  const handleSort = (key) => {
    setSortConfig((prev) => ({
      key,
      direction: prev.key === key && prev.direction === "asc" ? "desc" : "asc",
    }));
  };

  const sortedSearches = [...filteredSearches].sort((a, b) => {
    if (!sortConfig.key) return 0;
    const aVal = a[sortConfig.key] ?? '';
    const bVal = b[sortConfig.key] ?? '';
    return sortConfig.direction === "asc"
      ? String(aVal).localeCompare(String(bVal))
      : String(bVal).localeCompare(String(aVal));
  });

  if (!isLoggedIn) {
    return (
      <div style={{ padding: 40 }}>
        <h2>Connexion admin 🔐</h2>
        <input
          type="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          placeholder="Email"
          style={{ padding: 10, width: 250 }}
        /><br /><br />
        <input
          type="password"
          onChange={(e) => setPassword(e.target.value)}
          placeholder="Mot de passe"
          style={{ padding: 10, width: 250 }}
        /><br /><br />
        <button onClick={handleLogin} style={{ padding: "10px 20px" }}>
          Se connecter
        </button>
      </div>
    );
  }

  return (
    <div style={{ padding: 40 }}>
      <header style={{ display: "flex", alignItems: "center", marginBottom: 30 }}>
        <img src="/logo.png" alt="Logo" style={{ height: 50, marginRight: 20 }} />
        <h1 style={{ flexGrow: 1 }}>Dashboard Admin</h1>
        <button
          onClick={handleLogout}
          style={{
            padding: "8px 16px",
            backgroundColor: "#d32f2f",
            color: "white",
            border: "none",
            borderRadius: 4
          }}
        >
          Déconnexion
        </button>
      </header>

      <section>
  <h3>📍 Recherches par région</h3>
  <ResponsiveContainer width="100%" height={300}>
    <BarChart data={regionData} layout="vertical">
      <CartesianGrid strokeDasharray="3 3" />
      <XAxis type="number" allowDecimals={false} />
      <YAxis dataKey="region" type="category" />
      <Tooltip />
      <Legend />
      <Bar
        dataKey="recherches"
        fill="#82ca9d"
        onClick={(d) => setSelectedRegion(d.region)}
      />
    </BarChart>
  </ResponsiveContainer>
  {selectedRegion && (
    <div style={{ marginTop: 10 }}>
      <button onClick={() => setSelectedRegion(null)}>🔁 Réinitialiser filtre</button>
    </div>
  )}
</section>


 <section style={{ marginTop: 40 }}>
  <h3>📊 Maladies détectées</h3>
  <ResponsiveContainer width="100%" height={350}>
    <BarChart
      data={topMaladies}
      margin={{ top: 20, right: 30, left: 20, bottom: 5 }}
    >
      <CartesianGrid strokeDasharray="3 3" />
      <XAxis dataKey="name" />
      <YAxis allowDecimals={false} />
      <Tooltip />
      <Legend />
      <Bar dataKey="value" label={{ position: 'top' }}>
        {topMaladies.map((entry, index) => (
          <Cell
            key={`cell-${index}`}
            fill={COLORS[index % COLORS.length]}
          />
        ))}
      </Bar>
    </BarChart>
  </ResponsiveContainer>
</section>



      <section style={{ marginTop: 40 }}>
  <h2>📋 Détails des recherches</h2>

  {/* 📅 Filtres */}
  <div style={{ marginBottom: 10 }}>
    <label>📅 Filtrer par date : </label>
    <input
      type="date"
      value={dateFilter}
      onChange={(e) => setDateFilter(e.target.value)}
      style={{ padding: 5 }}
    />
    {dateFilter && (
      <button
        onClick={() => setDateFilter("")}
        style={{ marginLeft: 10, padding: "5px 10px" }}
      >
        Réinitialiser
      </button>
    )}
  </div>

  {/* 📋 Tableau */}
  <table border="1" cellPadding="8" style={{ width: "100%", marginTop: 10 }}>
    <thead style={{ backgroundColor: "#eee", cursor: "pointer" }}>
      <tr>
        <th onClick={() => handleSort("plantName")}>
          Maladie {sortConfig.key === "plantName" ? (sortConfig.direction === "asc" ? "▲" : "▼") : ""}
        </th>
        <th onClick={() => handleSort("dateTime")}>
          Date {sortConfig.key === "dateTime" ? (sortConfig.direction === "asc" ? "▲" : "▼") : ""}
        </th>
        <th onClick={() => handleSort("region")}>
          Région {sortConfig.key === "region" ? (sortConfig.direction === "asc" ? "▲" : "▼") : ""}
        </th>
        <th>État</th>
        <th>Détails</th>
      </tr>
    </thead>
    <tbody>
      {sortedSearches
        .filter((s) => dateFilter ? s.dateTime?.startsWith(dateFilter) : true)
        .map((search) => (
          <tr key={search.id}>
            <td>{search.plantName}</td>
            <td>{search.dateTime?.substring(0, 16)}</td>
            <td>{search.region}</td>
            <td style={{ color: search.isHealthy ? "green" : "red" }}>
              {search.isHealthy ? "Saine" : "Malade"}
            </td>
            <td>
              {!search.isHealthy ? (
                <div style={{ fontSize: 13, lineHeight: 1.6 }}>
                  <strong>🌿 Symptômes:</strong> {search.symptoms || "N/A"} <br />
                  <strong>🛡️ Préventions:</strong> {search.precautions || "N/A"} <br />
                  <strong>💊 Solutions:</strong> {search.solutions || "N/A"}
                </div>
              ) : (
                <em>Plante saine</em>
              )}
            </td>
          </tr>
        ))}
    </tbody>
  </table>
</section>


   
    </div>
  );
}

export default App;
