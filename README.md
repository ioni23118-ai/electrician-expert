# Electrician Expert

Platformă educațională în limba română pentru studiul conceptelor de electricitate, simbolurilor, documentației și siguranței.

## Profesorul AI

Interfața publică este disponibilă din meniul principal. Backend-ul rulează ca Supabase Edge Function `ai-tutor`, iar cheia furnizorului AI nu este inclusă în codul public.

### Activarea răspunsurilor AI

1. Deschide [Supabase Edge Function Secrets](https://supabase.com/dashboard/project/qqwcoasgagonxkrcxpds/functions/secrets).
2. Adaugă un secret numit `GEMINI_API_KEY` cu cheia API pentru Google Gemini.
3. Nu introduce cheia în GitHub, în `index.html`, în `config.js`, în mesaje sau în fișiere publice.
4. Funcția `ai-tutor` citește cheia numai din mediul serverului. Nu este necesară redeployarea după adăugarea secretului.
5. Verifică funcția din interfața aplicației și urmărește logurile Edge Function dacă apar erori.

Funcția permite accesul fără cont, verifică originea browserului, limitează cererile la 8 per adresă IP în fiecare interval de 10 minute și folosește un hash al adresei pentru contorizare. Limita este o protecție de bază; utilizarea publică la scară mare va necesita monitorizare și ajustarea pragurilor.

### Arhitectura AI

- Frontend: `index.html`
- Edge Function: `supabase/functions/ai-tutor/index.ts`
- Migrare pentru limitarea solicitărilor: `supabase/migrations/202612180001_ai_tutor_rate_limit.sql`
- Furnizor: Google Gemini, model `gemini-2.5-flash`
- Cheia API este păstrată exclusiv în Supabase Edge Function Secrets.

Profesorul AI este destinat explicațiilor teoretice și învățării. Nu oferă instrucțiuni pentru instalare, cablare, măsurători, reparații sau intervenții electrice.

## Publicare

Aplicația statică este publicată prin GitHub Pages. Backend-ul AI este publicat separat în Supabase Edge Functions.
