# Indonesian Company Research Methodology

Proven patterns for gathering data on IDX-listed companies when standard sources block you.

## Search & Discovery Stack (Ranked by Reliability)

### 1. DuckDuckGo Lite (BEST for discovery)
```
curl -sL 'https://r.jina.ai/https://lite.duckduckgo.com/lite/?q={search+terms}' | head -200
```
- Returns clean HTML with search result snippets and URLs
- **Google, Bing, Yandex all return CAPTCHAs** — don't waste time on them
- DDG Lite has minimal JS, works reliably via Jina Reader
- Parse the output for URLs, then fetch those URLs individually

### 2. Jina Reader (BEST for content extraction)
```
curl -sL 'https://r.jina.ai/{target_url}' | head -200
```
- Prefix any URL with `https://r.jina.ai/` for clean markdown extraction
- Works on: Wikipedia, Yahoo Finance, Scribd, most news sites
- Does NOT work on: CloudFront-protected sites (Siloam, Kontan), idx.co.id (CAPTCHA), JS-heavy SPAs
- For targeted extraction: pipe through `grep -i 'keyword1\|keyword2'`

### 3. webclaw (GOOD for known URLs with Chrome TLS)
```
webclaw -f llm '{url}'   # LLM-friendly summary
webclaw -f text '{url}'  # Full text
```
- Best for: Google Finance, Bareksa, Kontan (direct)
- NOT a search engine — needs exact URLs
- May fail on JS-heavy SPAs (use `--only-main-content` flag)

### 4. CloakBrowser (LAST RESORT for anti-bot sites)
```python
source ~/.cloakbrowser-venv/bin/activate
python3 -c "
from playwright.sync_api import sync_playwright
import time
with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    page = browser.new_page()
    page.goto('{url}', wait_until='domcontentloaded')
    time.sleep(5)  # Don't use wait_for_load_state('networkidle') — times out
    print(page.inner_text('body')[:5000])
    browser.close()
"
```
- Use `wait_until='domcontentloaded'` + `time.sleep(5)` NOT `wait_for_load_state('networkidle')` (times out on 30s)
- Works on some CloudFront sites that block Jina/webclaw
- Search engines still CAPTCHA even with CloakBrowser

## Annual Report Discovery Pattern

### Step 1: Find the report URL via DDG Lite
```
curl -sL 'https://r.jina.ai/https://lite.duckduckgo.com/lite/?q={Company}+annual+report+2024+laporan+tahunan'
```
- Look for Scribd links: `scribd.com/document/{id}/{slug}`
- Also check: `siloamhospitals.com/tentang-kami/hubungan-investor/laporan-tahunan`

### Step 2: Extract from Scribd
```
curl -sL 'https://r.jina.ai/https://www.scribd.com/document/{id}/{slug}' | grep -i 'keyword'
```
- Scribd pages are accessible via Jina Reader
- Search for operational metrics: `rumah sakit`, `hospital`, `bed`, `tempat tidur`, `pasien`, `karyawan`
- Numbers appear as `grep -E '^\s*[0-9]+'` — context lines reveal what each number represents

### Step 3: Extract operational highlights
Key metrics to search for in annual reports:
- `Jumlah Rumah Sakit` / `Number of Hospitals`
- `Tempat Tidur` / `Beds` / `Available Capacity` / `Operational Beds`
- `Jumlah Pasien` / `Total Patients` / `Pasien Rawat Inap` / `Inpatients`
- `Jumlah Karyawan` / `Total Employees`
- `Jumlah Dokter` / `Number of Doctors`

## Company Overview Sources

### Company Investor Relations Pages (BEST for operational data + milestones)
```
curl -sL 'https://r.jina.ai/https://investor.{company-domain}.com/about-us'
curl -sL 'https://r.jina.ai/https://investor.{company-domain}.com/'
```
- **Mitra Keluarga**: `investor.mitrakeluarga.com` — has milestones, awards, hospital list, vision/mission. Accessible via Jina Reader.
- **Hermina**: `herminahospitals.com/investor-relations` — returns 404 (broken). Use Scribd instead.
- **Siloam**: `siloamhospitals.com` — CloudFront 403. Use Scribd instead.
- These sites are often JS-heavy SPAs. If Jina fails, use CloakBrowser with `wait_until='domcontentloaded'` + `time.sleep(5)`.

### Hospital Branch Pages (for counting locations)
```
# CloakBrowser with tab clicking
source ~/.cloakbrowser-venv/bin/activate
python3 -c "
from playwright.sync_api import sync_playwright
import time
with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    page = browser.new_page()
    page.goto('https://www.mitrakeluarga.com/cabang', wait_until='domcontentloaded')
    time.sleep(5)
    # Click regional tabs
    page.click('text=Jawa Tengah')
    time.sleep(2)
    print(page.inner_text('body'))
    browser.close()
"
```
- Mitra Keluarga: `mitrakeluarga.com/cabang` — tabs for Jabodetabek, Jawa Tengah, Jawa Timur
- Returns actual hospital addresses — count them for accurate branch count

### Wikipedia (English) — BEST for quick profile
```
curl -sL 'https://r.jina.ai/https://en.wikipedia.org/wiki/{Company_Name}'
```
- Reliable for: founding year, headquarters, shareholders, ticker, basic structure
- Indonesian Wikipedia (`id.wikipedia.org`) sometimes has more local detail
- Data may lag 6-12 months behind actuals

### Yahoo Finance — Company description
```
curl -sL 'https://r.jina.ai/https://finance.yahoo.com/quote/{TICKER}.JK/'
```
- Returns business description, sector classification
- Price data requires JS rendering (not available via Jina)

### Google Finance — Quick financials
```
webclaw -f llm 'https://www.google.com/finance/quote/{TICKER}:IDX'
```
- Best for: price, P/E, EPS, dividend, market cap, quarterly financials
- Sometimes returns Wikipedia snippet in sidebar

## Sources That DON'T Work (as of 2026-07)

| Source | Failure Mode |
|--------|-------------|
| idx.co.id | Cloudflare CAPTCHA |
| Google Search | reCAPTCHA |
| Bing Search | Challenge page |
| Yandex Search | Empty results via Jina |
| Reuters | Anti-bot |
| Investing.com | Blocked |
| Tradingeconomics | Navigation only (no content) |
| CNBC Indonesia | Returns loading GIF only |
| Kontan (direct) | CloudFront 403 |
| Siloam Hospitals site | CloudFront 403 |
| Stockbit (JS-heavy) | Login wall, minimal content via Jina |

### Sources That DO Work (often overlooked)
| Source | URL Pattern | Notes |
|--------|-------------|-------|
| Company investor pages | `investor.{domain}.com` | Often JS SPA — use CloakBrowser if Jina fails |
| Hospital branch pages | `{domain}/cabang` or `/locations` | CloakBrowser with tab clicking |
| Scribd sustainability reports | `scribd.com/document/{id}/{slug}` | Often contains operational data not in AR |

## Practical Workflow for Indonesian Company Deep Dive

```
1. Wikipedia (en/id) → company overview, shareholders, ticker
2. DDG Lite → find annual reports, news articles, analysis pieces
3. Scribd → extract operational metrics from annual reports
4. Google Finance (via webclaw) → financial ratios, quarterly data
5. Yahoo Finance (via Jina) → business description
6. Bareksa/Kontan (via webclaw) → macro context, sector view
```

## Example: MIKA vs SILO Brand Research (2026-07-18)

### ⚠️ TICKER CONFUSION LESSON
**MIKA = Mitra Keluarga** (PT Mitra Keluarga Karyasehat Tbk), NOT Hermina (which is HEAL/PT Medikaloka Hermina Tbk). Always verify ticker ↔ company mapping before analysis. See pitfall #11 in SKILL.md.

### Data Successfully Extracted

**Mitra Keluarga (MIKA)**
- Investor page (`investor.mitrakeluarga.com/about-us`): 22 RS Mitra Keluarga + 10 RS Kasih Group = 32 total (per Nov 2025)
- CloakBrowser on `mitrakeluarga.com/cabang`: counted hospitals by region (Jabodetabek 16, Jateng 2, Jatim 5)
- Wikipedia: Founded 1995 (as PT Calida Ekaprana, renamed 2014), IPO Mar 2015. Revenue Rp 4.35T, Laba Rp 1.39T (2021)
- Scribd AR 2023: 3 new hospitals opened, 2 Oncology Centers, MIKA Apps launched
- Scribd Sustainability 2024: Rp 180B medical tech investment, 100% digitization (SAP HIS, ISO 27001), Diamond Award Stroke Care (World Stroke Organization)
- Awards: Forbes Indonesia Best of the Best 2021, Top Brand Award Private Hospital Network

**Siloam (SILO)**
- Scribd AR 2024: 41 hospitals, ~4,490 operational beds, ~10,126 total beds
- 4.19M patient visits, 115,350 employees, 5,253 doctors, 29 clinics
- DDG snippet: 41 rumah sakit + 25 klinik
- Founded: 1996, Lippo Group (Mochtar Riady)

### Data Extraction Pattern Used
1. DDG Lite search → found Scribd annual report links
2. Jina Reader on Scribd → extracted operational numbers via grep
3. Context grep around numbers → mapped to metrics (beds, patients, etc.)
4. Wikipedia → quick profile comparison
5. CloakBrowser → hospital branch page with tab clicking for Mitra Keluarga
6. Investor relations page via Jina → milestones, awards, hospital count

### Key Insight
Scribd is the single best source for Indonesian company annual reports. The URL pattern `scribd.com/document/{id}/{slug}` is stable and content is accessible via Jina Reader without login (first few pages of content visible).
