import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

function buildSeats(eventId) {
  const seats = [];
  let seatNumber = 1;
  for (let row = 1; row <= 30; row += 1) {
    for (let column = 1; column <= 20; column += 1) {
      let section = 'cEconomy';
      if (column <= 6) {
        section = 'aVip';
      } else if (column <= 14) {
        section = 'bStandard';
      }

      const disabled = seatNumber % 37 === 0;
      const booked = seatNumber % 13 === 0;
      let availability = 'available';
      if (disabled) {
        availability = 'disabled';
      } else if (booked) {
        availability = 'booked';
      }

      seats.push({
        eventId,
        seatNumber,
        row,
        column,
        section,
        availability,
      });
      seatNumber += 1;
    }
  }
  return seats;
}

async function main() {
  await prisma.ticket.deleteMany();
  await prisma.favoriteTeam.deleteMany();
  await prisma.stadiumSeat.deleteMany();
  await prisma.event.deleteMany();
  await prisma.user.deleteMany();

  const user = await prisma.user.create({
    data: {
      name: 'Aziz Karimov',
      email: 'fan@sportarena.com',
      password: '123456',
      walletBalance: 540.75,
      favoriteTeams: {
        create: [{ team: 'Manchester Blue' }, { team: 'LA Meteors' }],
      },
    },
  });

  const now = new Date();
  const day = 1000 * 60 * 60 * 24;
  const hour = 1000 * 60 * 60;
  const events = [
    // Football
    {
      sportType: 'football',
      teamA: 'Manchester Blue',
      teamB: 'Madrid Stars',
      dateTime: new Date(now.getTime() + day * 2 + hour * 4),
      stadiumName: 'National Arena',
      city: 'Tashkent',
      basePrice: 120,
    },
    {
      sportType: 'football',
      teamA: 'Tashkent Eagles',
      teamB: 'Samarkand Lions',
      dateTime: new Date(now.getTime() + day * 7 + hour * 1),
      stadiumName: 'Silk Road Stadium',
      city: 'Samarkand',
      basePrice: 80,
    },
    {
      sportType: 'football',
      teamA: 'Paris United',
      teamB: 'Berlin Wolves',
      dateTime: new Date(now.getTime() + day * 10 + hour * 3),
      stadiumName: 'Champions Park',
      city: 'Paris',
      basePrice: 150,
    },
    {
      sportType: 'football',
      teamA: 'Istanbul Hawks',
      teamB: 'Milano Reds',
      dateTime: new Date(now.getTime() + day * 14 + hour * 5),
      stadiumName: 'Bosphorus Arena',
      city: 'Istanbul',
      basePrice: 95,
    },
    // Basketball
    {
      sportType: 'basketball',
      teamA: 'LA Meteors',
      teamB: 'Boston Legacy',
      dateTime: new Date(now.getTime() + day * 1 + hour * 8),
      stadiumName: 'City Arena',
      city: 'Istanbul',
      basePrice: 110,
    },
    {
      sportType: 'basketball',
      teamA: 'Tokyo Titans',
      teamB: 'Seoul Arrows',
      dateTime: new Date(now.getTime() + day * 4 + hour * 3),
      stadiumName: 'Asia Dome',
      city: 'Tokyo',
      basePrice: 105,
    },
    {
      sportType: 'basketball',
      teamA: 'Chicago Storm',
      teamB: 'Miami Heatwave',
      dateTime: new Date(now.getTime() + day * 6 + hour * 2),
      stadiumName: 'Thunder Arena',
      city: 'Chicago',
      basePrice: 130,
    },
    {
      sportType: 'basketball',
      teamA: 'Madrid Sharks',
      teamB: 'Barcelona Flames',
      dateTime: new Date(now.getTime() + day * 9 + hour * 6),
      stadiumName: 'Plaza Court',
      city: 'Madrid',
      basePrice: 115,
    },
    // Hockey
    {
      sportType: 'hockey',
      teamA: 'Ice Kings',
      teamB: 'Polar Bears',
      dateTime: new Date(now.getTime() + day * 3 + hour * 2),
      stadiumName: 'Winter Dome',
      city: 'Almaty',
      basePrice: 95,
    },
    {
      sportType: 'hockey',
      teamA: 'Moscow Frost',
      teamB: 'Helsinki Vikings',
      dateTime: new Date(now.getTime() + day * 5 + hour * 7),
      stadiumName: 'Red Ice Palace',
      city: 'Moscow',
      basePrice: 100,
    },
    {
      sportType: 'hockey',
      teamA: 'Toronto Blades',
      teamB: 'Montreal Storm',
      dateTime: new Date(now.getTime() + day * 8 + hour * 4),
      stadiumName: 'Maple Arena',
      city: 'Toronto',
      basePrice: 120,
    },
    {
      sportType: 'hockey',
      teamA: 'Stockholm Glaciers',
      teamB: 'Oslo Vipers',
      dateTime: new Date(now.getTime() + day * 12 + hour * 3),
      stadiumName: 'Nordic Rink',
      city: 'Stockholm',
      basePrice: 88,
    },
    // UFC / MMA
    {
      sportType: 'ufc',
      teamA: 'A. Nurmagomedov',
      teamB: 'J. Holloway',
      dateTime: new Date(now.getTime() + day * 5 + hour * 6),
      stadiumName: 'Combat Hall',
      city: 'Dubai',
      basePrice: 180,
    },
    {
      sportType: 'ufc',
      teamA: 'K. Silva',
      teamB: 'M. Rodriguez',
      dateTime: new Date(now.getTime() + day * 11 + hour * 5),
      stadiumName: 'Octagon Dome',
      city: 'Las Vegas',
      basePrice: 220,
    },
    {
      sportType: 'ufc',
      teamA: 'H. Yamamoto',
      teamB: 'D. Ivanov',
      dateTime: new Date(now.getTime() + day * 15 + hour * 8),
      stadiumName: 'Fight Arena',
      city: 'Tokyo',
      basePrice: 165,
    },
    {
      sportType: 'ufc',
      teamA: 'C. Reyes',
      teamB: 'O. Bauer',
      dateTime: new Date(now.getTime() + day * 18 + hour * 2),
      stadiumName: 'Iron Cage',
      city: 'Berlin',
      basePrice: 140,
    },
  ];

  for (const eventData of events) {
    const event = await prisma.event.create({ data: eventData });
    await prisma.stadiumSeat.createMany({ data: buildSeats(event.id) });
  }

  // Keep at least one starter ticket history row.
  const firstEvent = await prisma.event.findFirst({
    orderBy: { dateTime: 'asc' },
    include: {
      seats: {
        where: { availability: 'booked' },
        orderBy: { seatNumber: 'asc' },
        take: 1,
      },
    },
  });

  if (firstEvent && firstEvent.seats.length > 0) {
    const seat = firstEvent.seats[0];
    await prisma.ticket.create({
      data: {
        userId: user.id,
        eventId: firstEvent.id,
        seatId: seat.id,
        matchName: `${firstEvent.teamA} vs ${firstEvent.teamB}`,
        stadium: firstEvent.stadiumName,
        section: seat.section,
        seatLabel: `R${seat.row}-C${seat.column}`,
        seatNumber: seat.seatNumber,
        pricePaid: firstEvent.basePrice,
        city: firstEvent.city,
        sportType: firstEvent.sportType,
        dateTime: firstEvent.dateTime,
      },
    });
  }
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });
