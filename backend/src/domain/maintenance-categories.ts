import type { MaintenanceCategoryDoc } from '../types/models';

/**
 * System maintenance categories. The suggested intervals are *general starting points*
 * shown to the user when creating a plan; the user must confirm or change them. They are
 * not manufacturer schedules and are labelled as such in the app.
 */
type Row = [key: string, tr: string, en: string, icon: string, km: number | null, months: number | null];

const ROWS: Row[] = [
  ['engine_oil', 'Motor yağı', 'Engine oil', 'oil', 10_000, 12],
  ['oil_filter', 'Yağ filtresi', 'Oil filter', 'filter', 10_000, 12],
  ['air_filter', 'Hava filtresi', 'Air filter', 'air', 20_000, 24],
  ['cabin_filter', 'Polen filtresi', 'Cabin filter', 'cabin', 15_000, 12],
  ['fuel_filter', 'Yakıt filtresi', 'Fuel filter', 'fuel', 40_000, 48],
  ['brake_pads', 'Fren balataları', 'Brake pads', 'brake', 30_000, null],
  ['brake_discs', 'Fren diskleri', 'Brake discs', 'disc', 60_000, null],
  ['brake_fluid', 'Fren hidroliği', 'Brake fluid', 'drop', null, 24],
  ['tires', 'Lastikler', 'Tires', 'tire', 40_000, 60],
  ['alignment', 'Rot ve balans', 'Wheel alignment & balance', 'align', 15_000, 12],
  ['battery', 'Akü', 'Battery', 'battery', null, 48],
  ['timing_belt', 'Triger sistemi', 'Timing belt / chain', 'belt', 90_000, 60],
  ['spark_plugs', 'Buji', 'Spark plugs', 'spark', 40_000, 48],
  ['transmission', 'Şanzıman bakımı', 'Transmission service', 'gear', 60_000, 60],
  ['coolant', 'Soğutma sıvısı', 'Coolant', 'coolant', 60_000, 48],
  ['ac_service', 'Klima bakımı', 'A/C service', 'snow', null, 24],
  ['periodic', 'Periyodik bakım', 'Periodic service', 'wrench', 15_000, 12],
  ['inspection', 'Araç muayenesi', 'Vehicle inspection', 'shield', null, 24],
];

export const SYSTEM_CATEGORIES: Array<MaintenanceCategoryDoc & { id: string }> = ROWS.map(([key, tr, en, icon, km, months]) => ({
  id: `sys_${key}`,
  key,
  label: { tr, en },
  icon,
  system: true,
  ownerId: null,
  suggestedIntervalKm: km,
  suggestedIntervalMonths: months,
  createdAt: '2026-01-01T00:00:00.000Z',
}));
