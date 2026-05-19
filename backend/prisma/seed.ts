import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  // Create users
  const password = await bcrypt.hash('password123', 10);

  const user1 = await prisma.user.upsert({
    where: { email: 'pishimweaime7+77@gmail.com' },
    update: {},
    create: {
      email: 'pishimweaime7@gmail.com',
      password,
      name: 'Ami Paradis',
      bio: 'Helping reunite lost items in Kigali',
      location: 'Kigali, Rwanda',
      verified: true,
    },
  });

  const user2 = await prisma.user.upsert({
    where: { email: 'ishimweamiparadis26@gmail.com' },
    update: {},
    create: {
      email: 'ishimweamiparadis26@gmail.com',
      password,
      name: 'Jean-Claude Ishimwe',
      bio: 'Good samaritan in Kigali',
      location: 'Kimironko, Kigali',
      verified: true,
    },
  });

  // User 1 lost items
  const lostWallet = await prisma.item.create({
    data: {
      type: 'LOST',
      name: 'Black Leather Wallet',
      description: 'Lost my black bifold wallet near Amahoro Stadium. Contains UR student ID, BK bank card, and about 5000 RWF cash. Has a small coffee stain inside.',
      category: 'PERSONAL_ITEMS',
      photos: ['https://images.unsplash.com/photo-1627123424574-724758594e93?w=600&h=400&fit=crop'],
      latitude: -1.9403,
      longitude: 29.8739,
      locationName: 'Amahoro Stadium, Remera',
      reward: 5000,
      contactPref: 'IN_APP',
      lostDate: new Date('2024-03-15'),
      lostTime: '14:30',
      userId: user1.id,
    },
  });

  const lostPhone = await prisma.item.create({
    data: {
      type: 'LOST',
      name: 'iPhone 13 Pro (Blue)',
      description: 'Lost my blue iPhone 13 Pro at Kigali Heights food court. Has a clear case with a small crack on the corner. Lock screen is a photo of Mount Kigali.',
      category: 'ELECTRONICS',
      photos: ['https://images.unsplash.com/photo-1632633173522-47456de71b76?w=600&h=400&fit=crop'],
      latitude: -1.9536,
      longitude: 29.8728,
      locationName: 'Kigali Heights, Kacyiru',
      reward: 20000,
      contactPref: 'IN_APP',
      lostDate: new Date('2024-03-14'),
      lostTime: '12:00',
      userId: user1.id,
    },
  });

  // User 1 found items
  await prisma.item.create({
    data: {
      type: 'FOUND',
      name: 'Toyota Car Key',
      description: 'Found a Toyota car key with a black remote fob near Kimironko Market entrance. Has a small keychain with letter "M".',
      category: 'KEYS',
      photos: ['https://images.unsplash.com/photo-1553440569-bcc63803a83d?w=600&h=400&fit=crop'],
      latitude: -1.9320,
      longitude: 29.8950,
      locationName: 'Kimironko Market',
      userId: user1.id,
    },
  });

  // User 2 lost items
  await prisma.item.create({
    data: {
      type: 'LOST',
      name: 'Silver MacBook Air',
      description: 'Left my MacBook Air at the reception desk in Kigali Heights. Silver color, has stickers on the back - one says "Code Rwanda".',
      category: 'ELECTRONICS',
      photos: ['https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600&h=400&fit=crop'],
      latitude: -1.9536,
      longitude: 29.8728,
      locationName: 'Kigali Heights, Level 2',
      reward: 30000,
      contactPref: 'IN_APP',
      lostDate: new Date('2024-03-13'),
      lostTime: '16:00',
      userId: user2.id,
    },
  });

  await prisma.item.create({
    data: {
      type: 'LOST',
      name: 'Blue Backpack',
      description: 'Lost my blue Jansport backpack on a bus from Nyabugogo to Kimironko. Contains notebooks, charger, and a water bottle.',
      category: 'PERSONAL_ITEMS',
      photos: ['https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600&h=400&fit=crop'],
      latitude: -1.9400,
      longitude: 29.8600,
      locationName: 'Nyabugogo Bus Station',
      userId: user2.id,
    },
  });

  // User 2 found items
  const foundWallet = await prisma.item.create({
    data: {
      type: 'FOUND',
      name: 'Brown Leather Wallet',
      description: 'Found a brown leather wallet near Amahoro Stadium gate. Contains some ID cards and cash. The leather has wear on the edges.',
      category: 'PERSONAL_ITEMS',
      photos: ['https://images.unsplash.com/photo-1627123424574-724758594e93?w=600&h=400&fit=crop'],
      latitude: -1.9410,
      longitude: 29.8745,
      locationName: 'Amahoro Stadium, Gate 4',
      userId: user2.id,
    },
  });

  await prisma.item.create({
    data: {
      type: 'FOUND',
      name: 'Silver Watch',
      description: 'Found a silver analog watch on the bench near Kigali Convention Centre. Brand looks like Casio. Still working.',
      category: 'PERSONAL_ITEMS',
      photos: ['https://images.unsplash.com/photo-1524592094714-0f0654e20314?w=600&h=400&fit=crop'],
      latitude: -1.9500,
      longitude: 29.8700,
      locationName: 'Kigali Convention Centre',
      userId: user2.id,
    },
  });

  // Create a match between lost wallet and found wallet
  await prisma.match.create({
    data: {
      sourceItemId: lostWallet.id,
      matchedItemId: foundWallet.id,
      confidence: 91,
    },
  });

  // Chat messages between users
  await prisma.message.createMany({
    data: [
      { senderId: user2.id, receiverId: user1.id, content: 'Hi! I found a wallet near Amahoro Stadium. Could it be yours?', createdAt: new Date('2024-03-15T15:00:00Z') },
      { senderId: user1.id, receiverId: user2.id, content: 'Yes! I lost mine there today. Can you describe it?', createdAt: new Date('2024-03-15T15:02:00Z') },
      { senderId: user2.id, receiverId: user1.id, content: 'It\'s a black leather bifold wallet. Has some cards inside.', createdAt: new Date('2024-03-15T15:03:00Z') },
      { senderId: user1.id, receiverId: user2.id, content: 'That sounds like mine! Does it have a UR student ID?', createdAt: new Date('2024-03-15T15:05:00Z') },
      { senderId: user2.id, receiverId: user1.id, content: 'Yes! There\'s a student ID for Ami Paradis.', createdAt: new Date('2024-03-15T15:06:00Z') },
      { senderId: user1.id, receiverId: user2.id, content: 'That\'s me! Thank you so much. Where can I pick it up?', createdAt: new Date('2024-03-15T15:07:00Z') },
      { senderId: user2.id, receiverId: user1.id, content: 'I\'m at Kimironko. We can meet at the market entrance tomorrow at 10 AM?', createdAt: new Date('2024-03-15T15:10:00Z') },
      { senderId: user1.id, receiverId: user2.id, content: 'Perfect! I\'ll be there. Thank you for being honest 🙏', createdAt: new Date('2024-03-15T15:12:00Z') },
    ],
  });

  // Notifications
  await prisma.notification.createMany({
    data: [
      { type: 'MATCH_FOUND', title: 'Potential match found!', body: 'A found item "Brown Leather Wallet" matches your lost wallet (91% confidence).', userId: user1.id },
      { type: 'MESSAGE', title: 'New message', body: 'Jean-Claude sent you a message about a found wallet.', userId: user1.id },
      { type: 'MATCH_FOUND', title: 'Potential match found!', body: 'A lost item "Black Leather Wallet" matches your found wallet (91% confidence).', userId: user2.id },
      { type: 'CLAIM_RECEIVED', title: 'New claim on your item', body: 'Someone claims the "Brown Leather Wallet" belongs to them.', userId: user2.id },
    ],
  });

  console.log('✅ Seed completed!');
  console.log(`   User 1: ${user1.email} (${user1.id})`);
  console.log(`   User 2: ${user2.email} (${user2.id})`);
  console.log('   Items: 7 created (3 lost by user1, 2 lost by user2, 1 found by user1, 2 found by user2)');
  console.log('   Messages: 8 chat messages between users');
  console.log('   Match: 1 (91% confidence)');
  console.log('   Notifications: 4');
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(() => prisma.$disconnect());
