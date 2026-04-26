import { Router } from 'express';
import { prisma } from '../prisma.js';
import { requireUserId } from '../middleware/auth.js';

const router = Router();

router.get('/', async (req, res) => {
  const sport = req.query.sport;
  const where = sport ? { sportType: sport } : undefined;

  const events = await prisma.event.findMany({
    where,
    orderBy: { dateTime: 'asc' },
  });

  return res.json({ items: events });
});

router.get('/:eventId/seats', async (req, res) => {
  const { eventId } = req.params;
  const offsetRaw = Number.parseInt(req.query.offset ?? '0', 10);
  const limitRaw = Number.parseInt(req.query.limit ?? '20', 10);
  const offset = Number.isNaN(offsetRaw) ? 0 : offsetRaw;
  const limit = Number.isNaN(limitRaw) ? 20 : limitRaw;

  const seats = await prisma.stadiumSeat.findMany({
    where: { eventId },
    orderBy: { seatNumber: 'asc' },
    skip: offset,
    take: limit,
  });

  return res.json({ items: seats });
});

router.post('/:eventId/seats/:seatId/book', requireUserId, async (req, res) => {
  const { eventId, seatId } = req.params;

  const seat = await prisma.stadiumSeat.findFirst({
    where: { eventId, seatNumber: Number.parseInt(seatId, 10) },
  });

  if (!seat) {
    return res.status(404).json({ message: 'Seat not found' });
  }

  if (seat.availability !== 'available') {
    return res.status(409).json({ message: 'Seat is not available' });
  }

  const booked = await prisma.stadiumSeat.update({
    where: { id: seat.id },
    data: { availability: 'booked' },
  });

  return res.json(booked);
});

export default router;
