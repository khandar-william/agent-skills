---
name: idx-stock-analysis
description: "Analyze Indonesian stocks (IDX/BEI) for retail investors — fundamental analysis, eligibility screening, DCA allocation, and adapted value investing strategies. Includes Buffett/Graham/Lynch frameworks tuned for IDX-specific factors: FOL, conglomerate dominance, BI Rate sensitivity, ORI/SBN benchmarks."
version: 1.0.0
tags: [finance, stocks, indonesia, idx, value-investing, dca, fundamental-analysis]
triggers:
  - "saham indonesia"
  - "IDX stock"
  - "nabung saham"
  - "analisis saham"
  - "IHSG"
  - "stock eligibility"
  - "beli saham"
  - "rekomendasi saham"
---

# IDX Stock Analysis Skill

## When to Use
- User asks to analyze Indonesian stocks (IDX/BEI)
- User asks about nabung saham / DCA strategy
- User wants eligibility assessment for specific IDX tickers
- User asks about investment strategy adaptation for Indonesia
- User asks about IHSG, BI Rate, ORI/SBN, FOL, or IDX market structure

## Quick Reference: Key IDX Data Points

### Market Benchmarks (update periodically from Bareksa/Kontan/Google Finance)
- **IHSG historical PER average**: 12-15x. PER <10x = rare buying opportunity
- **Risk-free benchmark**: ORI/SBN coupon (compare stock dividend yield against this)
- **BI Rate**: Check current from Kontan ticker bar or Bareksa articles
- **S&P Indonesia rating**: BBB (stable) as of 2026

### Data Sources (verified working 2026-07)
| Source | URL Pattern | Best For | Method |
|--------|-------------|----------|--------|
| **Google Finance** | `google.com/finance/quote/{TICKER}:IDX` | Price, P/E, EPS, dividend, 52W range, mkt cap, quarterly financials | `webclaw -f llm` or `-f text` |
| **Bareksa** | `bareksa.com/berita` | IHSG level, macro context, ORI/SBN analysis, sector recommendations | `webclaw -f llm` (direct) |
| **Kontan** | `kontan.co.id` | IHSG ticker bar, USD/IDR, sector indices, news | `webclaw -f llm` (direct) |
| **Scribd** | `scribd.com/document/{id}/{slug}` | Annual reports (operational metrics, financials) | `r.jina.ai/` prefix + grep |
| **Wikipedia** | `en.wikipedia.org/wiki/{Company}` | Company overview, shareholders, history | `r.jina.ai/` prefix |
| **DuckDuckGo Lite** | `lite.duckduckgo.com/lite/?q={query}` | Search discovery (find URLs to fetch) | `r.jina.ai/` prefix |

**Sources that DON'T work**: idx.co.id (503), Reuters (CAPTCHA), Investing.com (blocked), Yahoo Finance (JS-rendered), Tradingeconomics (nav only), Google/Bing/Yandex search (CAPTCHA), CNBC Indonesia (loading GIF), Kontan direct (CloudFront 403), Siloam site (CloudFront 403).

> **Full methodology for deep company research**: See `references/indonesian-company-research-methodology.md` — covers search stack, annual report extraction, and proven workflows for IDX companies.

### IDX Sector Indices
| Code | Sector | Key Metrics |
|------|--------|-------------|
| SIXB | Materials | Commodity prices, export volume |
| SIXC | Communications | ARPU, subscriber growth |
| SIXE | Energy | Coal/oil price, production cost |
| SIXI | Industrials | Order book, FDI, capacity utilization |
| SIXM | Financials | NIM, credit growth, NPL, CAR, BI Rate |
| SIXR | Consumer Staples | Consumer confidence, sales volume |
| SIXRE | Real Estate | Take-up rate, pre-sales, FDI |
| SIXT | Technology | GMV, user growth, take rate |
| SIXU | Utilities | Tariff regulation, demand |
| SIXV | Healthcare | BPJS enrollment, INA-CBG tariffs, bed occupancy |
| SIXY | Consumer Discretionary | Same-store sales, margin |

---

## Analysis Framework: Macro → Sector → Stock

Always follow this order:

### Step 1: Macro Check
- BI Rate direction (naik → bank bagus, growth stock tertekan)
- IHSG PER vs historis (<12x = beli, >15x = waspada)
- USD/IDR trend (melemah → eksportir untung, importir rugi)
- Foreign flow (net buy = bullish, net sell = bearish)
- ORI/SBN yield (benchmark for risk-free return)
- Inflasi (tinggi → konsumer tertekan, bank diuntungkan)

### Step 2: Sector Selection
- Sektor mana yang undervalued relatif terhadap historis?
- Sektor mana yang punya katalis positif (kebijakan, demografi)?
- Sektor mana yang asing masih net buy?

### Step 3: Individual Stock Screening
Apply the 6-layer eligibility checklist (see below).

---

## 6-Layer Eligibility Checklist

A stock MUST pass all layers before being recommended for purchase.

### Layer 1: Technical Prerequisites (Non-Negotiable)
- [ ] Terdaftar di IDX (bukan OTC/pasar abu-abu)
- [ ] Avg volume >500K/hari (likuiditas untuk jual-beli)
- [ ] Market cap >Rp 1T (hindari saham gorengan/manipulasi)
- [ ] Tidak dalam status UMA (Unusual Market Activity)
- [ ] Tidak dalam suspensi perdagangan
- [ ] Bukan saham dengan FOL penuh

### Layer 2: Valuation (minimal 3 dari 5)
- [ ] P/E < rata-rata sektoral
- [ ] P/B < 2x (<1,5x untuk bank)
- [ ] Dividend Yield > BI Rate ATAU growth rate justified
- [ ] PEG < 1 (untuk growth stock)
- [ ] FCF Yield > 5%

### Layer 3: Financial Health (wajib lolos SEMUA)
- [ ] ROE > 15% konsisten 3-5 tahun
- [ ] D/E ratio < 1x (<0,5x lebih baik)
- [ ] Interest Coverage > 3x
- [ ] Current Ratio > 1,5x
- [ ] Net Profit Margin stabil atau meningkat
- [ ] FCF positif 3 tahun berturut-turut
- [ ] Beban bunga triwulanan stabil/turun

### Layer 4: Business Quality (minimal 2 dari 3)
- [ ] Economic moat (brand, switching cost, network effect, cost advantage)
- [ ] Market share #1 atau #2 di industrinya
- [ ] Recurring revenue (bukan proyek one-off)

### Layer 5: Governance & Transparency
- [ ] Pemegang saham mayoritas jelas (bukan shell company)
- [ ] Insider buying > selling
- [ ] Tidak ada kasus hukum material
- [ ] Audit opinion WTP (Wajar Tanpa Pengecualian)
- [ ] Komisaris independen minimal 1/3 dari dewan

### Layer 6: Macro Alignment
- [ ] Sektor tidak sedang tertekan kebijakan
- [ ] Foreign flow tidak net sell besar-besaran di saham tersebut
- [ ] Harga tidak di all-time high tanpa katalis

---

## Fundamental Metrics Reference

### Valuation Ratios
| Metric | Formula | IDX Target | Notes |
|--------|---------|------------|-------|
| P/E | Price / EPS | <12x value, <8x deep value | Compare to sector avg & IHSG historical (12-15x) |
| P/B | Price / BVPS | <1,5x value, <1x net-net | Bank BUMN typically 1-2x |
| PEG | P/E / Growth Rate | <1,0 = very attractive | Lynch's primary metric |
| EV/EBITDA | EV / EBITDA | <8x = cheap in IDX | Better for different capital structures |
| Div Yield | Dividend / Price | >BI Rate or >ORI yield | Risk-free comparison essential |

### Profitability
| Metric | Target | Why |
|--------|--------|-----|
| ROE | >15% consistent 5yr | Buffett's favorite — management quality |
| ROA | >5% bank, >10% non-bank | Asset efficiency |
| Net Margin | >10% non-bank, >20% excellent | Profit conversion |
| Operating Margin | >15% = strong moat | Operational efficiency |
| Gross Margin | >30% = moat indication | Pricing power |

### Balance Sheet
| Metric | Target | IDX Notes |
|--------|--------|-----------|
| D/E | <0,5x conservative, <1x ok | Many IDX companies leverage-heavy (property, infra) |
| Current Ratio | >1,5x | <1x = red flag |
| Interest Coverage | >5x safe | CRITICAL in high BI Rate era |
| Quick Ratio | >1x | Stricter than current ratio |

### Cash Flow
| Metric | Target | Why |
|--------|--------|-----|
| FCF | Positive & growing 5yr | Real cash generation |
| FCF Yield | >5% | Attractive |
| CF Coverage (OCF/NI) | >1x | Earnings quality |

### Advanced Scoring
**Piotroski F-Score (0-9)**: Profitability (ROA>0, FCF>0, ROA improving, CFO>NI) + Leverage (D/E improving, CR improving, no dilution) + Efficiency (margin improving, turnover improving). 8-9 = strong buy, 0-2 = avoid.

**Altman Z-Score**: Z = 1.2(X1) + 1.4(X2) + 3.3(X3) + 0.6(X4) + 1.0(X5). >2.99 = safe, <1.81 = distress.

**Graham Number**: √(22.5 × EPS × BVPS). If market price < Graham Number → undervalued.

---

## Classic Investment Strategies — IDX Adaptation

### Warren Buffett: Value + Economic Moat
- **Core**: Buy great businesses at fair prices with margin of safety (30% discount to intrinsic value)
- **4 Filters**: Circle of competence → Economic moat → Management integrity → Margin of safety
- **Key metric**: ROE >15% consistent
- **IDX adaptation**: Konglomerats are hard to "understand" — focus on subsidiaries with clear business lines. ROE can be inflated by leverage — always check D/E. "Holding forever" is risky due to minority oppression in family-controlled companies.

### Benjamin Graham: The Intelligent Investor
- **Core**: Mr. Market analogy, margin of safety (30%), defensive vs enterprising investor
- **Graham Number**: √(22.5 × EPS × BVPS) — buy below this
- **Net-Net**: Buy if price < (Current Assets - Total Liabilities) — very rare in modern IDX
- **IDX adaptation**: Net-net stocks in IDX are usually illiquid and risky (gorengan). Graham avoids growth stocks, but many IDX wealth creators ARE growth stocks.

### Peter Lynch: One Up on Wall Street
- **Core**: Invest in what you know, PEG ratio <1, categorize companies
- **Categories**: Slow Growers (2-5%), Stalwarts (10-12%), Fast Growers (20-25%), Cyclicals, Turnarounds, Asset Plays
- **Key ratios**: PEG <1, D/E <33%, inventory growth < revenue growth, LT debt < net working capital
- **IDX adaptation**: "Invest in what you know" has familiarity bias risk — buying Indomaret doesn't mean ICBP is a good investment. Fast growers in IDX often burn cash (BUKA, GOTO).

### Philip Fisher: Growth at Reasonable Price
- **Core**: Scuttlebutt method (informal research), 15 quality points
- **IDX adaptation**: Scuttlebutt is HIGHLY relevant in Indonesia's tight-knit business environment. Talk to employees, customers, suppliers. Fisher suits finding undervalued growth stocks before the market discovers them.

### Joel Greenblatt: Magic Formula
- **Core**: Rank by Earnings Yield (EBIT/EV) + Return on Capital (EBIT/(NWC+NFC)), buy top 20-30
- **IDX adaptation**: Data often insufficient for accurate ROIC calculation. Konglomerates with multiple segments make ROIC misleading.

---

## IDX-Specific Factors (Why US Strategies Need Adaptation)

### Foreign Ownership Limit (FOL)
- **What**: Cap on % of shares foreign investors can own per stock
- **Bank**: 30-40% FOL (POJK regulation)
- **Telco**: 49% FOL (some)
- **Impact**: When foreign ownership approaches FOL, price can be suppressed despite good fundamentals. Stocks at full FOL may trade at a discount.
- **Check**: IDX website → Daftar Efek FOL

### Conglomerate Dominance
Major family groups control many IDX blue chips:
- **Djarum (Hartono)**: BBCA ~54% ownership
- **Sinar Mas**: Financial, pulp, real estate
- **Lippo**: SILO, malls, media (watch related-party transactions)
- **Griyainsani (Oen family)**: MIKA (Mitra Keluarga) ~62% ownership — family-controlled, not conglomerate
- **Salim**: ICBP (Indofood), diversified
- **Bakrie**: BUMI, infrastructure

**Implications**: Agency problems, related-party transactions, transfer pricing, minority shareholder disadvantage, conglomerate discount.

### Liquidity Constraints
- IHSG daily volume: ~Rp 10-15T ($600M-$1B) vs NYSE $20-30B+
- Only ~300 stocks are truly liquid (LQ45 = top 45)
- Small-cap avg volume can be <100K/day — very risky for DCA
- Bid-ask spread: 1-3% for small-cap vs <0.01% in NYSE

### Transaction Costs
| Component | Buy | Sell |
|-----------|-----|------|
| Brokerage fee | 0.10-0.25% | 0.10-0.25% |
| PPN (on brokerage) | 11% of fee | 11% of fee |
| Sales tax | 0% | 0.10% |
| Levies (KPEI/KSEI) | ~0.04% | ~0.04% |
| **Total round-trip** | | **~0.30-0.70%** |

vs ~0.01-0.05% in US modern brokers. Buy-and-hold is fine; frequent trading erodes returns.

### Sector Composition Differences
- IDX: 35% Financials, 20% Materials/Energy, 5% Tech
- S&P: 13% Financials, 5% Materials, 30% Tech
- IDX is bank-heavy and commodity-exposed; tech underrepresented

### Currency Risk (IDR)
- IDR depreciates ~3-5%/year vs USD over 20 years
- Crisis drops: 20-30% in months (2013, 2018, 2020)
- BI Rate hikes to defend IDR → pressure on growth stocks
- Prefer companies with natural hedge (USD revenue, IDR cost) or domestic-only revenue

---

## DCA / Nabung Saham Strategy for IDX

### Rules
1. Pick 5-8 stocks across sectors (diversification)
2. Allocate 10-20% per stock from monthly budget
3. Buy same date each month (eliminate timing)
4. Minimum: Rp 500K-1M/month (1 lot = 100 shares)
5. Rebalance every 6 months against eligibility checklist
6. Double DCA amount when IHSG drops >20%

### ORI/SBN Benchmark Decision Framework
```
If stock dividend yield < ORI yield:
  → Is growth rate > (ORI yield - dividend yield)?
  → If yes, buy stock. If no, buy ORI.

If stock dividend yield > ORI yield:
  → Is dividend stable and growing?
  → If yes, stock more attractive than ORI (with higher risk)
```

### Stocks to AVOID for DCA
- Avg volume <500K (hard to buy consistently)
- IPO <2 years ago (no track record)
- P/E >30 without clear growth story
- Frequently hit by UMA/trading suspensions

### Allocation Template (value + dividend focus)
| Category | Weight | Example Tickers |
|----------|--------|-----------------|
| Bank BUMN deep value | 25-30% | BBRI, BMRI |
| Bank premium quality | 15-20% | BBCA |
| Conglomerat value | 15-20% | ASII |
| Consumer staple | 10-15% | ICBP |
| Telco/dividend | 10-15% | TLKM |
| Sector rotation | 5-10% | Varies by macro |

---

## Per-Sector Analysis Guide

### Perbankan (SIXM)
Key metrics: NIM, credit growth, NPL, CAR, BI Rate sensitivity
- Higher BI Rate → wider NIM → generally good for banks
- Watch NPL triwulanan — rising NPL = deteriorating asset quality
- CAR >12% = well-capitalized

### Healthcare (SIXV)
Key metrics: Bed occupancy rate, revenue per bed, INA-CBG tariffs, BPJS enrollment
- BPJS covers ~250M people → growing demand
- INA-CBG tariff revisions can significantly impact revenue
- Watch beban bunga: MIKA (3-6M/qtr) vs HEAL (55-68M/qtr) is night and day
- ⚠️ **MIKA = Mitra Keluarga, HEAL = Hermina** — do NOT confuse tickers
- **MIKA vs SILO brand comparison data**: See `references/idx-healthcare-mika-silo-2026-07.md`

### Consumer Staples (SIXR)
Key metrics: Consumer confidence, daya beli, sales volume, margin
- Defensive during downturns
- Middle class growth = secular tailwind
- Watch raw material cost (CPO, sugar, wheat)

### Energy/Materials (SIXE/SIXB)
Key metrics: Commodity prices, production cost, DMO obligations
- Highly cyclical — buy low, sell high
- Coal DMO (Domestic Market Obligation) can cap revenue
- IDR weak = good for USD-earning exporters

### Technology (SIXT)
Key metrics: GMV, user growth, take rate, path to profitability
- Most IDX tech companies are NOT profitable (GOTO, BUKA)
- High cash burn → dilution risk
- Only invest if clear path to profitability visible

### Real Estate (SIXRE)
Key metrics: Take-up rate, pre-sales, FDI, industrial estate demand
- BI Rate sensitive (mortgage rates)
- Industrial estate (DMAS, KIJA) has secular FDI tailwind
- Residential can be cyclical

---

## IHSG Historical PER Guide

| PER Range | Interpretation | Historical 5Y Return |
|-----------|---------------|---------------------|
| <10x | Deep undervalue — rare buying opportunity | 80-150% |
| 10-12x | Undervalue — good buying opportunity | 40-80% |
| 12-14x | Fair value — normal | 20-40% |
| 14-16x | Slightly overvalued — be cautious | 5-20% |
| >16x | Overvalued — consider taking profit | -10 to +10% |

---

## How to Fetch Stock Data

### Google Finance (primary source for individual stocks)
```
# LLM summary (quick orientation)
webclaw -f llm 'https://www.google.com/finance/quote/{TICKER}:IDX'

# Full text with quarterly financials (detailed analysis)
webclaw -f text 'https://www.google.com/finance/quote/{TICKER}:IDX'
```

Returns: Price, P/E, EPS, dividend yield, ex-div date, 52W range, market cap, avg volume, quarterly revenue/COGS/operating income/net income/margin/interest expense/tax rate/EBITDA.

### Bareksa (macro/IHSG/SBN data)
```
webclaw -f llm 'https://www.bareksa.com/berita'
```
Returns: IHSG level, ORI/SBN analysis, sector recommendations, BI Rate commentary.

### Kontan (market ticker bar)
```
webclaw -f llm 'https://www.kontan.co.id/'
```
Returns: IHSG, USD/IDR, LQ45, IDX30, gold price in ticker bar.

---

## Pitfalls & Common Mistakes

1. **Don't trust P/E alone** — a P/E of 5x might mean earnings are about to collapse (value trap). Always check earnings trend.
2. **High dividend yield can be a trap** — yield spikes when price drops. Check if dividend is sustainable (payout ratio, FCF coverage).
3. **"Invest in what you know" ≠ buy what you consume** — familiarity bias. ICBP (Indomaret maker) may be fairly priced despite daily product use.
4. **Ignore FOL at your peril** — a stock at full FOL has limited foreign buying pressure, capping upside.
5. **Conglomerate discount is real** — family-controlled companies trade at 10-30% discount to sum-of-parts. This can be opportunity OR justified risk.
6. **BI Rate is the master variable** — it affects bank NIM, growth stock valuations, property demand, IDR stability, and ORI attractiveness all at once.
7. **Volume matters for DCA** — you can't consistently buy a stock with 50K avg daily volume without moving the price.
8. **Don't ignore beban bunga** — in high-rate environments, interest expense can eat 30-50% of operating income for leveraged companies.
9. **Net Income ≠ Cash** — always check FCF. A company with high Net Income but negative FCF may have aggressive accounting.
10. **52-week range isn't support/resistance** — it's just context. A stock at its 52W low can always go lower.
11. **NEVER assume ticker-to-company mapping** — verify before writing. Common traps: MIKA = Mitra Keluarga (NOT Hermina, which is HEAL). ASSA = Adi Sarana Armada (NOT Assa Transport). When the user says "MIKA", confirm which company they mean if ambiguous. Always cross-check ticker ↔ company name before analysis.
