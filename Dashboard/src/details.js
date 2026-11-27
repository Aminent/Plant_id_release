import React from "react";
import { 
  Box, Button, Container, TextField, Typography,
  Paper, Table, TableHead, TableRow, TableCell,
  TableBody, InputLabel
} from "@mui/material";

function DetailsPage({ searches, dateFilter, setDateFilter, handleSort, sortConfig }) {
  const getCleanedSolutions = (solutions, precautions) => {
    if (!solutions) return null;

    const precautionParts = precautions
      ? precautions.split(/[.,]/).map((p) => p.trim().toLowerCase()).filter(Boolean)
      : [];

    const parts = solutions
      .split(/[.,]/)
      .map((p) => p.trim())
      .filter((p) => p && !p.toLowerCase().startsWith("prevention:"))
      .filter((p) => {
        const clean = p.replace(/^prevention:\s*/i, "").trim().toLowerCase();
        return !precautionParts.includes(clean) && !precautionParts.includes(p.toLowerCase());
      });

    return parts.length ? parts : null;
  };



  return (
    <Container maxWidth="lg" sx={{ mt: 4 }}>
      <Paper sx={{ p: 3 }}>
        <Typography variant="h6" gutterBottom>
          📋 Détails des recherches
        </Typography>

        <Box mb={2}>
          <InputLabel>📅 Filtrer par date :</InputLabel>
          <TextField
            type="date"
            value={dateFilter}
            onChange={(e) => setDateFilter(e.target.value)}
            size="small"
          />
          {dateFilter && (
            <Button
              onClick={() => setDateFilter("")}
              variant="outlined"
              sx={{ ml: 2 }}
            >
              Réinitialiser
            </Button>
          )}
        </Box>

        <Table size="small" sx={{ borderCollapse: 'separate', borderSpacing: 0, border: '1px solid', borderColor: 'divider', borderRadius: 1, overflow: 'hidden' }}>
          <TableHead>
            <TableRow
              sx={{
                backgroundColor: 'background.accent',
                borderBottom: (theme) => `2px solid ${theme.palette.primary.main}`,
                '& th': {
                  fontWeight: 'bold',
                  color: 'primary.main',
                  cursor: 'pointer',
                  userSelect: 'none',
                  paddingY: 1.5,
                  paddingX: 2,
                  borderRight: '1px solid',
                  borderColor: 'divider',
                  '&:last-child': {
                    borderRight: 'none',
                  },
                },
              }}
            >
              <TableCell onClick={() => handleSort("plantName")}>
                Maladie {sortConfig.key === "plantName" ? (sortConfig.direction === "asc" ? "▲" : "▼") : ""}
              </TableCell>
              <TableCell onClick={() => handleSort("dateTime")}>
                Date {sortConfig.key === "dateTime" ? (sortConfig.direction === "asc" ? "▲" : "▼") : ""}
              </TableCell>
              <TableCell onClick={() => handleSort("region")}>
                Région {sortConfig.key === "region" ? (sortConfig.direction === "asc" ? "▲" : "▼") : ""}
              </TableCell>
              <TableCell>État</TableCell>
              <TableCell>Image</TableCell>
              <TableCell sx={{ borderRight: 'none' }}>Détails</TableCell>
            </TableRow>
          </TableHead>

          <TableBody>
            {searches.map((s) => (
              <TableRow
                key={s.id}
                sx={{
                  '&:hover': { backgroundColor: 'action.hover' },
                  '& td': {
                    paddingY: 1.25,
                    paddingX: 2,
                    borderRight: '1px solid',
                    borderColor: 'divider',
                    '&:last-child': {
                      borderRight: 'none',
                    },
                  },
                }}
              >
                <TableCell>{s.plantName}</TableCell>
                <TableCell>{s.dateTime?.substring(0, 16)}</TableCell>
                <TableCell>{s.region}</TableCell>
                <TableCell sx={{ color: s.isHealthy ? "success.main" : "error.main" }}>
                  {s.isHealthy ? "Saine" : "Malade"}
                </TableCell>
                <TableCell>
                  {s.downloadUrl ? (
                    // If we have a Firebase Storage download URL, show the image
                    <Box 
                      component="img" 
                      src={s.downloadUrl}
                      alt={`Image de ${s.plantName}`}
                      sx={{ 
                        width: 80, 
                        height: 80, 
                        objectFit: 'cover',
                        borderRadius: 1,
                        cursor: 'pointer',
                        border: '1px solid',
                        borderColor: 'divider',
                        '&:hover': { 
                          transform: 'scale(1.05)',
                          boxShadow: (theme) => `0 0 8px ${theme.palette.mode === 'dark' ? 'rgba(255,255,255,0.2)' : 'rgba(0,0,0,0.2)'}` 
                        }
                      }}
                      onClick={() => window.open(s.downloadUrl, '_blank')}
                      onError={(e) => {
                        e.target.onerror = null;
                        e.target.src = '/placeholder-plant.png';
                      }}
                    />
                  ) : s.imageUrl ? (
                    // If we only have the local path reference but no downloadUrl
                    <Box sx={{ 
                      display: 'flex', 
                      flexDirection: 'column', 
                      alignItems: 'center',
                      gap: 1
                    }}>
                      <Box 
                        sx={{
                          width: 80,
                          height: 80,
                          bgcolor: 'background.accent',
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          borderRadius: 1,
                          border: '1px solid',
                          borderColor: 'divider',
                          fontSize: '12px',
                          color: 'text.secondary',
                          flexDirection: 'column',
                          gap: 1,
                          padding: 1
                        }}
                      >
                        📷
                        <Typography variant="caption" sx={{ fontSize: '10px', textAlign: 'center' }}>
                          {s.imageFilename || s.imageUrl.split('/').pop() || 'Image'}
                        </Typography>
                      </Box>
                    </Box>
                  ) : (
                    <Typography variant="body2" color="text.secondary">
                      Pas d'image
                    </Typography>
                  )}
                </TableCell>
                <TableCell>
                  {!s.isHealthy ? (
                    <Box sx={{ fontSize: 13 }}>
                      <strong>🛡️ Préventions:</strong> {s.precautions || "N/A"}<br />
                      <strong>💊 Solutions:</strong>{" "}
                      {(() => {
                        const parts = getCleanedSolutions(s.solutions, s.precautions);
                        if (!parts) return "N/A";
                        return parts.map((part, i) => {
                          const isChemical = /chemical/i.test(part);
                          const isBiological = /biological/i.test(part);
                          return (
                            <span key={i}>
                              {i > 0 && ", "}
                              {isChemical || isBiological ? (
                                <strong style={{
                                  backgroundColor: isChemical ? "#e6ff7e" : "#abfff4",
                                  padding: "2px 4px",
                                  borderRadius: 3,
                                }}>{part}</strong>
                              ) : part}
                            </span>
                          );
                        });
                      })()}
                    </Box>
                  ) : (
                    <em>Plante saine</em>
                  )}
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
    </Container>
  );
}

export default DetailsPage;