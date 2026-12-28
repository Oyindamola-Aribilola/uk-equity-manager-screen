# UK Equity Manager Screen

A pension scheme wants to appoint an active UK equity manager. Which managers have added value over the FTSE All-Share after fees, with acceptable risk and consistency?

This self-directed project screens 14 UK equity investment trusts over the 10 years to 30 November 2026, using Python, SQL and Excel. The client is illustrative.

## Recommendation

Take **Law Debenture** and **Fidelity Special Values** to further due diligence, and widen the search rather than fill a third place. Neither is a proven outperformer yet. See the [one-page memo](Manager_Shortlist_Memo.pdf).

| Trust | Annual return | Excess a year | Information ratio | Max drawdown | Fee |
|---|---|---|---|---|---|
| Law Debenture | 8.6% | +0.6% | 0.05 | -28.6% | 0.56% |
| Fidelity Special Values | 8.4% | +0.3% | 0.03 | -38.6% | 0.68% |
| Mercantile (3rd on score, not recommended) | 5.2% | -2.9% | -0.20 | -43.1% | 0.49% |
| FTSE All-Share (FTAL ETF) | 8.0% | n/a | n/a | -25.5% | 0.20% |

Excess figures are calculated from unrounded returns.

## Key findings

- **Only 2 of 14 trusts beat the index.**
- **Higher fees did not buy better results.** 5 of the 6 trusts charging above the 0.60% average trailed the index.
- **Most trusts fell further than the market.** 12 of 14 had a deeper maximum drawdown than the index.
- **A ranking is not enough.** Mercantile ranked third on score but trailed the index by 2.9% a year, so I added a "Beat index?" test.
- **The leaders' edge is small.** An information ratio of 0.05 over 10 years cannot separate skill from luck.

## Method

| Step | Tool | What it does |
|---|---|---|
| 1. Data | Python (yfinance) | Downloads prices and converts them to 121 month-ends |
| 2. Metrics | Python (pandas) | Return, volatility, Sharpe ratio, information ratio, drawdown, hit rate, up and down capture |
| 3. Fee screens | SQL (PostgreSQL, run in pgAdmin) | Joins fees to performance, flags expensive underperformers, applies a Pass / Review / Fail screen |
| 4. Scorecard | Excel | Ranks trusts: performance 35%, risk 25%, fees 20%, consistency 20%. Weights can be changed |
| 5. Recommendation | Memo | One-page shortlist with risks and next steps |

## Files

| File | What it is |
|---|---|
| `Manager_Shortlist_Memo.pdf` | One-page recommendation. Start here |
| `UK_Equity_Manager_Screen.xlsx` | Scorecard and dashboard. Prices are rebased to 100 |
| `queries.sql` | SQL queries, each with the question it answers |
| `UK_Equity_Manager_Screen.ipynb` | Python notebook |
| `fund_list.csv` | Trusts, styles, managers and ongoing charges |
| `metrics.csv` | Performance and risk results from the notebook, used in SQL |

## Limitations

- **Share price returns, not NAV.** They include discount movements and gearing.
- **Survivorship bias.** Trusts that closed or merged are missing.
- **One benchmark for all.** Mid and small cap trusts should also be judged against their own indices.
- **Past performance** does not predict future returns. A real search adds meetings and qualitative due diligence.

## Sources and tools

Prices: Yahoo Finance (unaudited). Fees and total assets: the AIC, as at 22 December 2026.

I used Claude, an AI assistant, to help write the Python code, build the Excel template and draft the documents. I collected the fee data, ran the analysis and reviewed the results.

---
Oyin Aribilola, December 2026. Self-directed project. Not investment advice.
