// Tri de la liste des crédits clients : uniquement l'ordre d'affichage.
// Aucun calcul métier ici ; les soldes sont déjà calculés par l'écran.
const day = row => String(row?.sold_at || '');
const num = row => String(row?.number || '');
const balance = row => Number(row?.balance) || 0;
const customer = row => String(row?.customer || '');

export const CREDIT_SORTS = ['balance', 'date_desc', 'date_asc', 'customer'];

// « balance » (défaut) : la plus grande dette d'abord, puis la plus récente.
export function sortCreditRows(rows, order = 'balance') {
  const list = [...(rows || [])];
  switch (order) {
    case 'date_asc':
      return list.sort((a, b) => day(a).localeCompare(day(b)) || balance(b) - balance(a) || num(a).localeCompare(num(b)));
    case 'date_desc':
      return list.sort((a, b) => day(b).localeCompare(day(a)) || balance(b) - balance(a) || num(a).localeCompare(num(b)));
    case 'customer':
      return list.sort((a, b) => customer(a).localeCompare(customer(b), 'fr') || balance(b) - balance(a) || day(b).localeCompare(day(a)));
    case 'balance':
    default:
      return list.sort((a, b) => balance(b) - balance(a) || day(b).localeCompare(day(a)) || num(a).localeCompare(num(b)));
  }
}
