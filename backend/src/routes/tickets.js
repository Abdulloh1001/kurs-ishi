import { Router } from 'express';
import PDFDocument from 'pdfkit';
import { prisma } from '../prisma.js';
import { requireUserId } from '../middleware/auth.js';

const router = Router();

router.post('/', requireUserId, async (req, res) => {
  const payload = req.body;
  if (!payload.eventId || !payload.seatNumber || !payload.matchName) {
    return res.status(400).json({ message: 'eventId, seatNumber and matchName are required' });
  }

  const event = await prisma.event.findUnique({ where: { id: payload.eventId } });

  const seat = await prisma.stadiumSeat.findFirst({
    where: {
      eventId: payload.eventId,
      seatNumber: payload.seatNumber,
    },
  });

  if (!event || !seat) {
    return res.status(400).json({ message: 'Invalid event or seat for ticket' });
  }

  const exists = await prisma.ticket.findFirst({
    where: { eventId: event.id, seatId: seat.id },
  });
  if (exists) {
    return res.status(409).json({ message: 'Ticket already exists for this seat' });
  }

  const created = await prisma.ticket.create({
    data: {
      userId: req.userId,
      eventId: event.id,
      seatId: seat.id,
      matchName: payload.matchName,
      stadium: payload.stadiumName,
      section: payload.section ?? 'unknown',
      seatLabel: payload.seatLabel ?? `R${seat.row}-C${seat.column}`,
      seatNumber: payload.seatNumber,
      pricePaid: Number(payload.pricePaid ?? 0),
      city: payload.city ?? event.city,
      sportType: payload.sportType ?? event.sportType,
      dateTime: new Date(payload.dateTime),
    },
  });

  return res.status(201).json(created);
});

router.get('/', requireUserId, async (req, res) => {
  const tickets = await prisma.ticket.findMany({
    where: { userId: req.userId },
    orderBy: { createdAt: 'desc' },
  });
  return res.json({ items: tickets });
});

function formatDate(date) {
  const d = new Date(date);
  return d.toLocaleString('en-GB', {
    weekday: 'short',
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
}

function sectionLabel(section) {
  switch (section) {
    case 'section.aVip':
    case 'aVip':
      return 'Section A (VIP)';
    case 'section.bStandard':
    case 'bStandard':
      return 'Section B (Standard)';
    case 'section.cEconomy':
    case 'cEconomy':
      return 'Section C (Economy)';
    default:
      return section || 'General';
  }
}

router.get('/:id/pdf', async (req, res) => {
  const { id } = req.params;
  const ticket = await prisma.ticket.findUnique({ where: { id } });
  if (!ticket) {
    return res.status(404).json({ message: 'Ticket not found' });
  }

  res.setHeader('Content-Type', 'application/pdf');
  res.setHeader(
    'Content-Disposition',
    `attachment; filename="sport-arena-ticket-${ticket.id.slice(0, 8)}.pdf"`,
  );

  const doc = new PDFDocument({ size: 'A4', margin: 50 });
  doc.pipe(res);

  // Header
  doc
    .fillColor('#4F46E5')
    .fontSize(28)
    .font('Helvetica-Bold')
    .text('SPORT ARENA', { align: 'center' });
  doc
    .moveDown(0.2)
    .fillColor('#F97316')
    .fontSize(13)
    .font('Helvetica')
    .text('E-TICKET CONFIRMATION', { align: 'center' });

  // Divider
  doc.moveDown(0.8);
  doc.strokeColor('#E5E7EB').lineWidth(1.5);
  doc.moveTo(50, doc.y).lineTo(545, doc.y).stroke();
  doc.moveDown(1);

  // Event block
  doc
    .fillColor('#0F172A')
    .fontSize(22)
    .font('Helvetica-Bold')
    .text(ticket.matchName, { align: 'left' });
  doc
    .moveDown(0.15)
    .fillColor('#475569')
    .fontSize(12)
    .font('Helvetica')
    .text(`${ticket.stadium}${ticket.city ? ` • ${ticket.city}` : ''}`);
  doc.moveDown(0.15);
  doc
    .fillColor('#475569')
    .fontSize(12)
    .text(formatDate(ticket.dateTime));
  doc.moveDown(1);

  // Ticket details box
  const boxTop = doc.y;
  doc.roundedRect(50, boxTop, 495, 130, 10)
    .fillAndStroke('#EEF2FF', '#C7D2FE');

  const col1 = 70;
  const col2 = 220;
  const col3 = 380;
  const rowTop = boxTop + 18;
  const labelStyle = () => doc.fillColor('#6366F1').fontSize(9).font('Helvetica-Bold');
  const valueStyle = () => doc.fillColor('#0F172A').fontSize(14).font('Helvetica-Bold');

  labelStyle().text('SEAT', col1, rowTop);
  valueStyle().text(ticket.seatLabel || `#${ticket.seatNumber}`, col1, rowTop + 12);

  labelStyle().text('SECTION', col2, rowTop);
  valueStyle().text(sectionLabel(ticket.section), col2, rowTop + 12, { width: 150 });

  labelStyle().text('SPORT', col3, rowTop);
  valueStyle().text((ticket.sportType || '').toUpperCase(), col3, rowTop + 12);

  const row2Top = rowTop + 55;
  labelStyle().text('TICKET ID', col1, row2Top);
  valueStyle().fontSize(10).text(ticket.id, col1, row2Top + 12, { width: 180 });

  labelStyle().text('PRICE PAID', col2, row2Top);
  valueStyle().text(`$${Number(ticket.pricePaid || 0).toFixed(2)}`, col2, row2Top + 12);

  labelStyle().text('ISSUED', col3, row2Top);
  valueStyle().fontSize(10).text(formatDate(ticket.createdAt), col3, row2Top + 12, { width: 150 });

  // Move cursor below the box
  doc.y = boxTop + 150;

  // Footer note
  doc.moveDown(1);
  doc
    .fillColor('#64748B')
    .fontSize(10)
    .font('Helvetica')
    .text(
      'Show this ticket at the entry gate. Valid only for the date and seat listed above. Non-transferable.',
      { align: 'center' },
    );

  doc.moveDown(2);
  doc
    .fillColor('#94A3B8')
    .fontSize(9)
    .text('Powered by SPORT ARENA • sportarena.example', { align: 'center' });

  doc.end();
});

export default router;
