// Mise en page commune des tickets de clôture de caisse (80 mm), pour la clôture
// globale de l’entreprise comme pour la clôture d’une boutique.
export function cashTicketDocument(content) {
  return `<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>Clôture de caisse</title><style>
    @page { size: 80mm auto; margin: 2mm; }
    * { box-sizing: border-box; }
    body { width: 72mm; margin: 0 auto; font: 9pt/1.35 Arial, Helvetica, sans-serif; color: #000; }
    header { text-align: center; border-bottom: 1px solid #000; padding-bottom: 2mm; }
    header > b { display: block; font-size: 11pt; text-transform: uppercase; }
    header p { margin: 1mm 0 0; font-size: 8pt; }
    .plogo { display: block; margin: 0 auto 2mm; max-width: 22mm; max-height: 16mm; object-fit: contain; }
    h1 { font-size: 11pt; text-align: center; margin: 3mm 0 1mm; }
    .classic-date { margin: 0 0 2mm; }
    table { width: 100%; border-collapse: collapse; }
    th, td { padding: 1.5mm 0.5mm; border-bottom: 1px dashed #000; text-align: left; vertical-align: top; }
    .r { text-align: right; white-space: nowrap; }
    .classic-total th { border-top: 1px solid #000; font-size: 10pt; }
    p { margin: 2mm 0; font-size: 8pt; }
    footer { margin-top: 3mm; text-align: center; font-size: 8pt; border-top: 1px dashed #000; padding-top: 1mm; }
  </style></head><body>${content}</body></html>`;
}
