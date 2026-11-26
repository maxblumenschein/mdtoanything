---
title: Rechnung
date: ${1:{{date}}}
reference: ${2:Nr. YY.MM.001}

lang: ${3:de}
custom_author: false

invoice: true
currency: CHF
to: |
  | ${4:Firma}
  | ${5:Strasse Nr.}
  | ${6:PLZ Ort}
items:
  - qty: ${7:1}
    text: ${8:Leistung}
    price: ${9:185.00}
#vat: 8.1
#terms: Zahlbar innert 30 Tagen ohne Abzug.
---
$0

${10:Lieben Gruss}\
${11:Max Ehrengruber}
