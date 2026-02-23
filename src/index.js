const express = require('express');
const { authMiddleware } = require('./middleware/auth');
const userRoutes = require('./routes/users');
const authRoutes = require('./routes/auth');

const app = express();
app.use(express.json());

app.get('/health', (req, res) => res.json({ status: 'ok' }));
app.use('/api/auth', authRoutes);
app.use('/api/users', authMiddleware, userRoutes);

app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(err.status || 500).json({ error: err.message || 'Something went wrong' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`User Service running on port ${PORT}`));

module.exports = app;
// health check endpoint
// graceful shutdown handler
