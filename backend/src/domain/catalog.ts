import type { CatalogModelDoc, FuelType, Transmission } from '../types/models';
import { keyOf } from './text';

/**
 * Starter vehicle catalogue (seed data for `vehicle_catalog`).
 *
 * Scope: a hand-picked list of passenger cars that are common on Turkish roads, intended to
 * make vehicle entry faster. Engine lists are simplified descriptions, not verified
 * manufacturer specifications, and the list is far from complete — any vehicle that is not
 * listed can be entered manually in the app.
 */
type Row = [make: string, model: string, yearFrom: number, yearTo: number | null, engines: string[], fuels: FuelType[], trans: Transmission[], body: string];

const ROWS: Row[] = [
  ['Renault', 'Clio', 2012, null, ['1.0 TCe', '1.2', '1.5 dCi', '1.6 E-Tech Hybrid'], ['gasoline', 'diesel', 'hybrid', 'lpg'], ['manual', 'automatic', 'dct'], 'hatchback'],
  ['Renault', 'Megane', 2016, null, ['1.3 TCe', '1.5 dCi', '1.6'], ['gasoline', 'diesel', 'lpg'], ['manual', 'dct'], 'sedan'],
  ['Renault', 'Taliant', 2021, null, ['1.0 TCe', '1.0 SCe'], ['gasoline', 'lpg'], ['manual', 'cvt'], 'sedan'],
  ['Renault', 'Captur', 2019, null, ['1.0 TCe', '1.3 TCe', '1.6 E-Tech Hybrid'], ['gasoline', 'hybrid'], ['manual', 'dct', 'automatic'], 'suv'],
  ['Dacia', 'Duster', 2018, null, ['1.0 TCe', '1.3 TCe', '1.5 dCi'], ['gasoline', 'diesel', 'lpg'], ['manual', 'dct'], 'suv'],
  ['Dacia', 'Sandero', 2021, null, ['1.0 TCe', '1.0 SCe'], ['gasoline', 'lpg'], ['manual', 'cvt'], 'hatchback'],
  ['Fiat', 'Egea', 2015, null, ['1.3 MultiJet', '1.4 Fire', '1.6 MultiJet', '1.5 Hybrid'], ['gasoline', 'diesel', 'lpg', 'hybrid'], ['manual', 'dct'], 'sedan'],
  ['Fiat', 'Doblo', 2010, null, ['1.3 MultiJet', '1.6 MultiJet', '1.4 Fire'], ['diesel', 'gasoline'], ['manual'], 'van'],
  ['Volkswagen', 'Golf', 2013, null, ['1.0 TSI', '1.2 TSI', '1.4 TSI', '1.5 eTSI', '1.6 TDI', '2.0 TDI'], ['gasoline', 'diesel', 'hybrid'], ['manual', 'dct'], 'hatchback'],
  ['Volkswagen', 'Passat', 2015, null, ['1.4 TSI', '1.5 TSI', '1.6 TDI', '2.0 TDI'], ['gasoline', 'diesel'], ['manual', 'dct'], 'sedan'],
  ['Volkswagen', 'Polo', 2017, null, ['1.0 MPI', '1.0 TSI', '1.6 TDI'], ['gasoline', 'diesel'], ['manual', 'dct'], 'hatchback'],
  ['Volkswagen', 'Tiguan', 2016, null, ['1.4 TSI', '1.5 TSI', '2.0 TDI'], ['gasoline', 'diesel'], ['dct'], 'suv'],
  ['BMW', '3 Serisi (320i)', 2012, null, ['320i 1.6', '320i 2.0', '320d 2.0'], ['gasoline', 'diesel'], ['automatic', 'manual'], 'sedan'],
  ['BMW', '5 Serisi', 2017, null, ['520i 2.0', '520d 2.0'], ['gasoline', 'diesel'], ['automatic'], 'sedan'],
  ['BMW', '1 Serisi', 2015, null, ['116i', '118i', '116d'], ['gasoline', 'diesel'], ['automatic', 'dct'], 'hatchback'],
  ['Mercedes-Benz', 'C 200', 2014, null, ['C 200 1.5 EQ Boost', 'C 200 2.0', 'C 200 d 1.6'], ['gasoline', 'diesel', 'hybrid'], ['automatic'], 'sedan'],
  ['Mercedes-Benz', 'A 180', 2018, null, ['A 180 1.3', 'A 180 d 1.5'], ['gasoline', 'diesel'], ['dct'], 'hatchback'],
  ['Mercedes-Benz', 'E 200', 2016, null, ['E 200 2.0', 'E 220 d 2.0'], ['gasoline', 'diesel'], ['automatic'], 'sedan'],
  ['Toyota', 'Corolla', 2013, null, ['1.33', '1.6', '1.5', '1.8 Hybrid'], ['gasoline', 'hybrid', 'lpg'], ['manual', 'cvt'], 'sedan'],
  ['Toyota', 'C-HR', 2017, null, ['1.2 Turbo', '1.8 Hybrid'], ['gasoline', 'hybrid'], ['cvt'], 'suv'],
  ['Toyota', 'Yaris', 2014, null, ['1.0', '1.33', '1.5 Hybrid'], ['gasoline', 'hybrid'], ['manual', 'cvt'], 'hatchback'],
  ['Hyundai', 'i20', 2014, null, ['1.2 MPI', '1.4 MPI', '1.0 T-GDI'], ['gasoline', 'lpg'], ['manual', 'automatic', 'dct'], 'hatchback'],
  ['Hyundai', 'Tucson', 2015, null, ['1.6 GDI', '1.6 T-GDI', '1.6 CRDi'], ['gasoline', 'diesel', 'hybrid'], ['manual', 'dct', 'automatic'], 'suv'],
  ['Hyundai', 'Elantra', 2016, null, ['1.6 MPI'], ['gasoline', 'lpg'], ['manual', 'cvt'], 'sedan'],
  ['Honda', 'Civic', 2012, null, ['1.5 VTEC Turbo', '1.6 i-VTEC', '1.6 i-DTEC', '2.0 e:HEV'], ['gasoline', 'diesel', 'hybrid', 'lpg'], ['manual', 'cvt', 'automatic'], 'sedan'],
  ['Honda', 'City', 2014, null, ['1.5 i-VTEC'], ['gasoline', 'lpg'], ['manual', 'cvt'], 'sedan'],
  ['Ford', 'Focus', 2011, null, ['1.0 EcoBoost', '1.5 TDCi', '1.6 Ti-VCT'], ['gasoline', 'diesel', 'lpg'], ['manual', 'automatic', 'dct'], 'hatchback'],
  ['Ford', 'Fiesta', 2013, 2023, ['1.0 EcoBoost', '1.4', '1.5 TDCi'], ['gasoline', 'diesel'], ['manual', 'dct'], 'hatchback'],
  ['Ford', 'Puma', 2020, null, ['1.0 EcoBoost Hybrid'], ['hybrid', 'gasoline'], ['manual', 'dct'], 'suv'],
  ['Opel', 'Astra', 2015, null, ['1.2 Turbo', '1.4 Turbo', '1.5 Dizel', '1.6 CDTI'], ['gasoline', 'diesel'], ['manual', 'automatic'], 'hatchback'],
  ['Opel', 'Corsa', 2015, null, ['1.2', '1.4', '1.2 Turbo', 'e-Corsa'], ['gasoline', 'electric', 'lpg'], ['manual', 'automatic'], 'hatchback'],
  ['Peugeot', '208', 2019, null, ['1.2 PureTech', '1.5 BlueHDi', 'e-208'], ['gasoline', 'diesel', 'electric'], ['manual', 'automatic'], 'hatchback'],
  ['Peugeot', '3008', 2016, null, ['1.2 PureTech', '1.5 BlueHDi', '1.6 PureTech'], ['gasoline', 'diesel', 'hybrid'], ['automatic'], 'suv'],
  ['Skoda', 'Octavia', 2013, null, ['1.0 TSI', '1.4 TSI', '1.5 TSI', '1.6 TDI', '2.0 TDI'], ['gasoline', 'diesel'], ['manual', 'dct'], 'sedan'],
  ['Skoda', 'Superb', 2015, null, ['1.4 TSI', '1.5 TSI', '2.0 TDI'], ['gasoline', 'diesel'], ['dct'], 'sedan'],
  ['Kia', 'Sportage', 2016, null, ['1.6 GDI', '1.6 T-GDI', '1.6 CRDi'], ['gasoline', 'diesel', 'hybrid'], ['manual', 'dct', 'automatic'], 'suv'],
  ['Kia', 'Ceed', 2018, null, ['1.0 T-GDI', '1.4 MPI', '1.6 CRDi'], ['gasoline', 'diesel'], ['manual', 'dct'], 'hatchback'],
  ['Audi', 'A3', 2013, null, ['1.0 TFSI', '1.4 TFSI', '1.5 TFSI', '1.6 TDI'], ['gasoline', 'diesel'], ['dct', 'manual'], 'sedan'],
  ['Audi', 'A4', 2015, null, ['1.4 TFSI', '2.0 TFSI', '2.0 TDI'], ['gasoline', 'diesel'], ['dct', 'automatic'], 'sedan'],
  ['Togg', 'T10X', 2023, null, ['V1 RWD', 'V2 RWD Uzun Menzil'], ['electric'], ['automatic'], 'suv'],
  ['Tesla', 'Model Y', 2022, null, ['RWD', 'Long Range AWD'], ['electric'], ['automatic'], 'suv'],
  ['Nissan', 'Qashqai', 2014, null, ['1.2 DIG-T', '1.3 DIG-T', '1.5 dCi'], ['gasoline', 'diesel', 'hybrid'], ['manual', 'cvt'], 'suv'],
  ['Citroen', 'C3', 2017, null, ['1.2 PureTech', '1.5 BlueHDi'], ['gasoline', 'diesel'], ['manual', 'automatic'], 'hatchback'],
  ['Seat', 'Leon', 2013, null, ['1.0 TSI', '1.4 TSI', '1.5 TSI', '1.6 TDI'], ['gasoline', 'diesel'], ['manual', 'dct'], 'hatchback'],
];

export const CATALOG_SCOPE_NOTE =
  'Starter catalogue of common passenger cars in Turkey; simplified engine descriptions, not verified manufacturer data. Vehicles that are not listed can be entered manually.';

export function catalogId(make: string, model: string): string {
  return `${keyOf(make)}_${keyOf(model)}`;
}

export const VEHICLE_CATALOG: Array<CatalogModelDoc & { id: string }> = ROWS.map(([make, model, yearFrom, yearTo, engines, fuelTypes, transmissions, bodyType]) => ({
  id: catalogId(make, model),
  make,
  makeKey: keyOf(make),
  model,
  modelKey: keyOf(model),
  yearFrom,
  yearTo,
  engines,
  fuelTypes,
  transmissions,
  bodyType,
}));
