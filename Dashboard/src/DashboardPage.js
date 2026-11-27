import React, { useState, useMemo } from "react";
import {
  BarChart, Bar, XAxis, YAxis, Tooltip,
  ResponsiveContainer, CartesianGrid, Legend, Cell
} from "recharts";
import {
  Box, Container, Typography, Paper, useTheme
} from "@mui/material";
import _ from "lodash";

const COLORS = [
  "#0088FE", "#00C49F", "#FFBB28", "#FF8042", "#B620E0",
  "#FF4560", "#4CAF50", "#9C27B0", "#00ACC1", "#FF5722",
];

function DashboardPage({ searches }) {
  const [selectedRegion, setSelectedRegion] = useState(null);
  const theme = useTheme();
  const isDarkMode = theme.palette.mode === 'dark';

  const groupedByRegion = _.groupBy(searches, "region");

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

  return (
    <Container maxWidth="lg" sx={{ mt: 4 }}>
      <Paper 
        elevation={3} 
        sx={{ 
          p: 4, 
          borderRadius: 4, 
          bgcolor: 'background.paper'
        }}
      >
        <Typography variant="h5" gutterBottom sx={{ fontWeight: 600, mb: 3 }}>
          📍 Recherches par région
        </Typography>

        <ResponsiveContainer width="100%" height={300}>
          <BarChart
            data={regionData}
            layout="vertical"
            margin={{ top: 20, right: 30, left: 30, bottom: 10 }}
          >
            <CartesianGrid 
              strokeDasharray="3 3" 
              stroke={isDarkMode ? "rgba(255,255,255,0.1)" : "rgba(0,0,0,0.1)"} 
            />
            <XAxis 
              type="number" 
              allowDecimals={false} 
              axisLine={false} 
              tickLine={false} 
              stroke={isDarkMode ? "rgba(255,255,255,0.7)" : "rgba(0,0,0,0.7)"} 
            />
            <YAxis
              dataKey="region"
              type="category"
              width={120}
              stroke={isDarkMode ? "rgba(255,255,255,0.7)" : "rgba(0,0,0,0.7)"}
              tick={{ fontSize: 13, fontWeight: 500 }}
              tickFormatter={(value) =>
                value.length > 14 ? `${value.substring(0, 14)}...` : value
              }
            />
            <Tooltip
              contentStyle={{ 
                backgroundColor: isDarkMode ? "#424242" : "#ffffff", 
                borderRadius: 8, 
                borderColor: isDarkMode ? "#555" : "#ddd",
                color: isDarkMode ? "#fff" : "inherit"
              }}
              formatter={(value) => [value, 'Recherches']}
              labelFormatter={(label) => `📍 Région : ${label}`}
            />
            <Legend wrapperStyle={{ fontSize: 13 }} />
            <Bar
              dataKey="recherches"
              fill="url(#barGradient)"
              name="Recherches"
              radius={[0, 10, 10, 0]}
              onClick={(d) => setSelectedRegion(d.region)}
            >
              {regionData.map((_, index) => (
                <Cell key={index} cursor="pointer" />
              ))}
            </Bar>
            <defs>
              <linearGradient id="barGradient" x1="0" y1="0" x2="1" y2="0">
                <stop offset="0%" stopColor={isDarkMode ? "#1976d2" : "#42a5f5"} />
                <stop offset="100%" stopColor={isDarkMode ? "#388e3c" : "#66bb6a"} />
              </linearGradient>
            </defs>
          </BarChart>
        </ResponsiveContainer>

        <Box mt={6}>
          <Typography variant="h5" gutterBottom sx={{ fontWeight: 600, mb: 3 }}>
            📊 Maladies détectées
          </Typography>

          <ResponsiveContainer width="100%" height={350}>
            <BarChart data={topMaladies}>
              <CartesianGrid 
                strokeDasharray="3 3" 
                stroke={isDarkMode ? "rgba(255,255,255,0.1)" : "rgba(0,0,0,0.1)"} 
              />
              <XAxis 
                dataKey="name" 
                tick={{ fontSize: 12 }} 
                stroke={isDarkMode ? "rgba(255,255,255,0.7)" : "rgba(0,0,0,0.7)"} 
              />
              <YAxis 
                allowDecimals={false} 
                stroke={isDarkMode ? "rgba(255,255,255,0.7)" : "rgba(0,0,0,0.7)"} 
              />
              <Tooltip
                contentStyle={{ 
                  backgroundColor: isDarkMode ? "#424242" : "#ffffff", 
                  borderRadius: 8, 
                  borderColor: isDarkMode ? "#555" : "#ddd",
                  color: isDarkMode ? "#fff" : "inherit"
                }}
              />
              <Legend wrapperStyle={{ fontSize: 13 }} />
              <Bar dataKey="value" radius={[5, 5, 0, 0]}>
                {topMaladies.map((entry, index) => (
                  <Cell
                    key={index}
                    fill={COLORS[index % COLORS.length]}
                    cursor="pointer"
                  />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </Box>
      </Paper>
    </Container>
  );
}

export default DashboardPage;