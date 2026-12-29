// DDC-CWICR-OE: DataDrivenConstruction · OpenConstructionERP
// Copyright (c) 2026 Artem Boiko / DataDrivenConstruction

import { describe, expect, it } from 'vitest';
import en from '../../app/locales/en';
import {
  ALL_CATEGORIES,
  filterModules,
  moduleSearchText,
  type ModuleSearchContext,
  type SearchableModule,
} from './moduleSearch';

function context(bundle: Record<string, string>): ModuleSearchContext {
  return {
    t: (key: string, options: { defaultValue: string }) => bundle[key] ?? options.defaultValue,
    language: 'en',
  };
}

const INDIA_PACK: SearchableModule = {
  name: 'oe_india_pack',
  display_name: 'Regional Pack - India',
  category: 'regional',
};
const ALL_MODULES: SearchableModule[] = [
  INDIA_PACK,
  { name: 'oe_boq', display_name: 'Bill of Quantities', category: 'core' },
];

describe('India is the only selectable regional pack', () => {
  it('finds the India pack by its country name', () => {
    expect(filterModules(ALL_MODULES, 'India', ALL_CATEGORIES, context(en.translation)))
      .toEqual([INDIA_PACK]);
  });

  it('finds the India pack by its module id', () => {
    expect(filterModules(ALL_MODULES, 'oe_india_pack', ALL_CATEGORIES, context(en.translation)))
      .toEqual([INDIA_PACK]);
  });

  it('does not expose removed regional pack names', () => {
    for (const country of ['China', 'DACH', 'United Kingdom', 'United States', 'Latin America']) {
      expect(filterModules(ALL_MODULES, country, ALL_CATEGORIES, context(en.translation))).toEqual([]);
    }
  });

  it('keeps the India pack searchable through the module search text', () => {
    const haystack = moduleSearchText(INDIA_PACK, context(en.translation));
    expect(haystack).toContain('oe_india_pack');
    expect(haystack).toContain('india');
  });
});
