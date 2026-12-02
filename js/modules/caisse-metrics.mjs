const CASH_MOVEMENT_KEYS = [
  'cash_sales',
  'credit_payments',
  'customer_deposits',
  'cash_in',
  'supplier_payments',
  'expenses',
  'cash_out',
];

const cents = value => {
  const numeric = Number(value ?? 0);
  return Number.isFinite(numeric) ? Math.round(numeric * 100) : 0;
};

export function hasNewCashMovements(current, snapshot) {
  if (!snapshot || typeof snapshot !== 'object') return false;
  return CASH_MOVEMENT_KEYS.some(key => cents(current?.[key]) !== cents(snapshot[key]));
}

const round2 = value => Math.round((Number(value) || 0) * 100) / 100;

// Totaux d'une clôture boutique : le fonds initial et le montant compté sont saisis
// en USD et en FC, puis ramenés en USD avec le taux de la journée.
export function shopCashTotals({ openingUsd, openingFc, countedUsd, countedFc, cashIn, rate } = {}) {
  const exchange = Number(rate) || 0;
  const inUsd = value => exchange > 0 ? (Number(value) || 0) / exchange : 0;
  const opening = (Number(openingUsd) || 0) + inUsd(openingFc);
  const counted = (Number(countedUsd) || 0) + inUsd(countedFc);
  const expected = round2(opening + (Number(cashIn) || 0));
  const countedTotal = round2(counted);
  return { expected, counted: countedTotal, difference: round2(countedTotal - expected) };
}
