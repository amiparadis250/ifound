import prisma from '../config/db';
import { createAndPushNotification } from '../controllers/notification.controller';

export async function runMatching(newItemId: string) {
  const newItem = await prisma.item.findUnique({ where: { id: newItemId } });
  if (!newItem) return;

  const oppositeType = newItem.type === 'LOST' ? 'FOUND' : 'LOST';
  const candidates = await prisma.item.findMany({
    where: { type: oppositeType, status: 'ACTIVE' },
  });

  const matches: { itemId: string; confidence: number }[] = [];

  for (const candidate of candidates) {
    let score = 0;

    // Category match (30pts)
    if (candidate.category === newItem.category) score += 30;

    // Name similarity (25pts)
    score += wordOverlap(newItem.name, candidate.name) * 25;

    // Location proximity (25pts)
    const dist = haversine(newItem.latitude, newItem.longitude, candidate.latitude, candidate.longitude);
    if (dist <= 0.5) score += 25;
    else if (dist <= 1) score += 20;
    else if (dist <= 2) score += 15;
    else if (dist <= 5) score += 10;

    // Description similarity (15pts)
    score += wordOverlap(newItem.description, candidate.description) * 15;

    // Time proximity (5pts)
    const hours = Math.abs(newItem.createdAt.getTime() - candidate.createdAt.getTime()) / 3600000;
    if (hours <= 6) score += 5;
    else if (hours <= 24) score += 3;
    else if (hours <= 72) score += 1;

    if (score >= 40) matches.push({ itemId: candidate.id, confidence: Math.min(score, 100) });
  }

  // Save top 5 matches
  matches.sort((a, b) => b.confidence - a.confidence);
  for (const match of matches.slice(0, 5)) {
    await prisma.match.upsert({
      where: { sourceItemId_matchedItemId: { sourceItemId: newItemId, matchedItemId: match.itemId } },
      create: { sourceItemId: newItemId, matchedItemId: match.itemId, confidence: match.confidence },
      update: { confidence: match.confidence },
    });

    const otherItem = await prisma.item.findUnique({ where: { id: match.itemId } });
    if (otherItem) {
      await createAndPushNotification(
        otherItem.userId, 'MATCH_FOUND', 'Potential match found!',
        `"${newItem.name}" matches your report (${match.confidence}%).`,
        { matchedItemId: newItemId }
      );
    }
  }

  if (matches.length > 0) {
    await createAndPushNotification(
      newItem.userId, 'MATCH_FOUND', `${matches.length} match${matches.length > 1 ? 'es' : ''} found!`,
      `We found items matching your "${newItem.name}" report.`,
      { itemId: newItemId }
    );
  }
}

function wordOverlap(a: string, b: string): number {
  const stop = ['the', 'a', 'an', 'is', 'it', 'in', 'on', 'at', 'to', 'for', 'of', 'with', 'and', 'my', 'was', 'near'];
  const wordsA = a.toLowerCase().replace(/[^a-z0-9\s]/g, '').split(/\s+/).filter(w => w.length > 2 && !stop.includes(w));
  const wordsB = b.toLowerCase().replace(/[^a-z0-9\s]/g, '').split(/\s+/).filter(w => w.length > 2 && !stop.includes(w));
  if (!wordsA.length || !wordsB.length) return 0;
  return wordsA.filter(w => wordsB.includes(w)).length / Math.max(wordsA.length, wordsB.length);
}

function haversine(lat1: number, lon1: number, lat2: number, lon2: number): number {
  const R = 6371;
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * Math.sin(dLon / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}
