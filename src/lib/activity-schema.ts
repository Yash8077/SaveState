import { z } from "zod";

export const createPs5DeviceInput = z.object({
  name: z.string().trim().min(1).max(80).optional(),
});

export const activityEventInput = z.object({
  sourceRowid: z.number().int().nonnegative(),
  titleId: z.string().trim().min(1).max(64),
  titleName: z.string().trim().max(200).nullable().optional(),
  createdDate: z.string().trim().min(1).max(64),
  totalFgTime: z.number().int().nonnegative().max(86400 * 30),
});

export const ingestPs5ActivityInput = z.object({
  schemaVersion: z.literal(1),
  deviceId: z.string().uuid(),
  events: z.array(activityEventInput).min(1).max(500),
});

export const linkPs5TitleInput = z.object({
  platform: z.enum(["ps4", "ps5"]),
  titleId: z.string().trim().min(1).max(64),
  titleName: z.string().trim().max(200).nullable().optional(),
  previousCatalogId: z.string().trim().min(1).max(300).nullable().optional(),
  catalogId: z.string().trim().min(1).max(300),
  title: z.string().trim().min(1).max(300),
  coverUrl: z.string().nullable().optional(),
  headerUrl: z.string().nullable().optional(),
});

export type ActivityEventInput = z.infer<typeof activityEventInput>;
export type LinkPs5TitleInput = z.infer<typeof linkPs5TitleInput>;
