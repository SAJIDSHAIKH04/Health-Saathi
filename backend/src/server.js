// backend/src/server.js
const express = require('express');
const cors = require('cors');
const aiMedicalRoutes = require('./ai-medical-routes');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'health-saathi-backend' });
});

app.use('/api', aiMedicalRoutes);

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Internal server error' });
});

app.listen(PORT, () => {
  console.log(`Health Saathi backend listening on port ${PORT}`);
});