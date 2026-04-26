import { Router } from 'express';
import { prisma } from '../prisma.js';
import { requireUserId } from '../middleware/auth.js';

const router = Router();

router.get('/', requireUserId, async (req, res) => {
  const user = await prisma.user.findUnique({
    where: { id: req.userId },
    include: { favoriteTeams: true },
  });

  if (!user) {
    return res.status(404).json({ message: 'User not found' });
  }

  return res.json({
    name: user.name,
    email: user.email,
    avatarUrl: user.avatarUrl,
    walletBalance: user.walletBalance,
    favoriteTeams: user.favoriteTeams.map((t) => t.team),
  });
});

router.patch('/favorites', requireUserId, async (req, res) => {
  const teams = Array.isArray(req.body.teams) ? req.body.teams : [];

  await prisma.favoriteTeam.deleteMany({ where: { userId: req.userId } });
  if (teams.length > 0) {
    await prisma.favoriteTeam.createMany({
      data: teams.map((team) => ({ userId: req.userId, team })),
    });
  }

  return res.json({ ok: true });
});

export default router;
