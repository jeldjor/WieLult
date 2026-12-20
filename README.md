# WieLult 18+

WieLult is een Nederlands imposter spel voor volwassenen. Speel met minimaal drie personen, ieder op een eigen telefoon. Maak een kamer aan en deel de link, kamercode of QR-code.

## Ontwikkelen

```bash
npm ci
npm run dev
npm run build
```

GitHub Pages publiceert de build vanaf `main` op [jeldjor.github.io/WieLult](https://jeldjor.github.io/WieLult/). De frontend gebruikt het WieLult-project in Supabase met anonieme aanmelding. De migratie in `supabase/migrations` bevat het schema en de woordbank voor deze editie.

De server beheert de rollen, stemmen, deadlines en scores. De frontend leest een persoonlijk speloverzicht via `wl18_play`; het overzicht toont pas na de definitieve stemming wie op wie stemde. Spelers kunnen dezelfde kamer hervatten met dezelfde browsersessie.
