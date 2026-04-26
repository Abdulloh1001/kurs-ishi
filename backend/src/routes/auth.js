import { Router } from 'express';
import { prisma } from '../prisma.js';
import { requireUserId } from '../middleware/auth.js';

const router = Router();

router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  const user = await prisma.user.findUnique({ where: { email } });
  if (!user || user.password !== password) {
    return res.status(401).json({ message: 'Invalid credentials' });
  }

  return res.json({ userId: user.id, name: user.name, email: user.email });
});

router.post('/register', async (req, res) => {
  const { name, email, password } = req.body;
  if (!name || !email || !password) {
    return res.status(400).json({ message: 'All fields are required' });
  }

  const existing = await prisma.user.findUnique({ where: { email } });
  if (existing) {
    return res.status(409).json({ message: 'Email already exists' });
  }

  const user = await prisma.user.create({
    data: {
      name,
      email,
      password,
      walletBalance: 200,
    },
  });

  return res.status(201).json({ userId: user.id, name: user.name, email: user.email });
});

router.get('/me', requireUserId, async (req, res) => {
  const user = await prisma.user.findUnique({ where: { id: req.userId } });
  if (!user) {
    return res.status(404).json({ message: 'User not found' });
  }
  return res.json({ userId: user.id, name: user.name, email: user.email });
});

export default router;
