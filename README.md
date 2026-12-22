# open-ACI — Il parco auto italiano, aperto e interrogabile

[![check](https://github.com/dataciviclab/open-aci/actions/workflows/check.yml/badge.svg)](https://github.com/dataciviclab/open-aci/actions/workflows/check.yml)
[![pipeline](https://github.com/dataciviclab/open-aci/actions/workflows/pipeline.yml/badge.svg)](https://github.com/dataciviclab/open-aci/actions/workflows/pipeline.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Quante auto nuove elettriche vengono immatricolate nel tuo comune? E quante vecchie escono dal parco — e quante cambiano proprietario?**

open-ACI raccoglie i dati pubblici dell’Automobile Club Italia sul parco veicolare e li rende leggibili: flussi comunali, mercato mensile provinciale, stock per alimentazione, categoria, classe Euro, anzianità e natura del proprietario, passaggi di proprietà (usato).

## Perché questi dati

Il PRA è la fonte primaria del parco auto italiano. ACI la pubblica in open data, ma in pezzi sparsi (CSV comunali, ZIP mensili, Excel multi-foglio). Qui i dataset sono puliti, arricchiti e pronti per domande civiche sulla transizione energetica, il rinnovo del parco e il mercato dell’usato.

## Cosa contengono

| | |
|---|---|
| **Fonte** | ACI — Automobile Club Italia · [lod.aci.it](http://lod.aci.it/) · [aci.gov.it](https://aci.gov.it/attivita-e-progetti/studi-e-ricerche/open-data/) |
| **Licenza** | CC-BY 4.0 (dati) · MIT (codice di questo repo) |
| **Dataset** | 10 serie |
| **Periodo** | 2017–2025 (comunale LOD) · 2019–2025 (mensile provinciale) · 2021–2023 (stock regionale) · 2024–2025 (stock comunale e provinciale) |
| **Granularità** | Comune · Provincia · Regione · Nazionale |

| Dataset | Cosa misura | Anni | Granularità |
|---|---|---|---|
| `aci_prime_iscrizioni_autovetture` | Immatricolazioni nuove per alimentazione | 2017–2025 | Comune |
| `aci_radiazioni_classe_euro` | Radiazioni per demolizione per classe euro | 2017–2025 | Comune |
| `aci_autotrend_mensile` | Prime iscrizioni, usato netto, radiazioni | 2019–2025 | Provincia × mese |
| `aci_parco_veicolare` | Stock autovetture per alimentazione (31/12) | 2024–2025 | Nazionale |
| `aci_usato_proprieta` | Passaggi di proprietà e minivolture | 2024–2025 | Nazionale × categoria |
| `aci_parco_comune` | Stock per categoria veicolo, con auto per 1000 abitanti | 2024–2025 | Comune |
| `aci_parco_comune_classe_euro` | Stock autovetture per classe ambientale Euro | 2024–2025 | Comune |
| `aci_parco_regione_alimentazione` | Stock per alimentazione e cilindrata | 2021–2023 | Regione |
| `aci_parco_provincia_soggetto` | Stock per natura del proprietario (famiglie/imprese) | 2024–2025 | Provincia |
| `aci_parco_provincia_eta` | Stock per anno di immatricolazione | 2025 | Provincia |

I dataset comunali sono arricchiti con codice ISTAT, regione e popolazione.

> **Nota sui limiti**: questi dati sono *veicoli registrati al domicilio dell'intestatario*,
> non veicoli circolanti nel territorio. Dove hanno sede società di noleggio o leasing il
> rapporto per abitante è gonfiato (Trento 1.532 auto/1000 abitanti nel dato grezzo, 632
> contando le sole persone fisiche). Per questo `aci_parco_provincia_soggetto` pubblica le
> due letture affiancate.

## Esempi di domande

- **Quante auto elettriche si immatricolano nel mio comune?** E quante ibride?
- **Come cambia la quota di elettrico tra regioni negli ultimi anni?**
- **Quante auto vengono demolite, e di quale classe euro?**
- **Come gira il mercato auto mese per mese in provincia?**
- **Quante auto elettriche ci sono già in circolazione, non solo quelle nuove?**
- **Quante auto usate cambiano proprietario, e quante sono minivolture?**

## Come accedere

### 1. DuckDB (locale o remoto)

```sql
-- Esempio: quota elettrica sulle prime iscrizioni per anno
SELECT anno, SUM(prime_iscrizioni) AS ev
FROM read_parquet('out/data/mart/aci_prime_iscrizioni_autovetture/mart_anno_alimentazione.parquet')
WHERE alimentazione = 'Elettrica'
GROUP BY anno ORDER BY anno;
```

Dopo un run locale (`make run`, o `make run YEARS=latest` per l'ultimo anno configurato), i parquet sono in `out/data/clean/` e `out/data/mart/`.

### 2. Parquet / GCS

Quando il repo è sincronizzato sul bucket del Lab, i clean/mart sono leggibili da `gs://dataciviclab-clean/` con lo slug del dataset (stesso pattern di open-siope).

### 3. MCP del Lab

I dataset esposti nel catalogo Lab sono interrogabili con il server MCP
`dataciviclab` ([dcl-mcp](https://github.com/dataciviclab/dcl-mcp)): `find`, `explore`, `gcs_query`
(tabella `_data`; `layer="mart"` per i mart).

## Approfondimenti

- [Discussions di questo repo](https://github.com/dataciviclab/open-aci/discussions) — domande e spunti
- [DataCivicLab](https://github.com/dataciviclab/dataciviclab) — analisi e findings del Lab
- Fonte ACI: [Open Data istituzionale](https://aci.gov.it/attivita-e-progetti/studi-e-ricerche/open-data/) · [Linked Open Data](http://lod.aci.it/)

## Partecipa

- **Hai una domanda sui dati?** Apri una [Discussion](https://github.com/dataciviclab/open-aci/discussions/new)
- **Hai trovato un errore o vuoi estendere una serie?** Apri un’[Issue](https://github.com/dataciviclab/open-aci/issues)
- **Contributi tecnici:** vedi [CONTRIBUTING.md](CONTRIBUTING.md) — pipeline con `toolkit`, test contract, standard DataCivicLab

Licenza del codice: [MIT](LICENSE).  
Questo progetto fa parte di [DataCivicLab](https://github.com/dataciviclab).
