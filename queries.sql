-- =====================================================================
-- UK Equity Manager Screen: SQL queries
-- Written for PostgreSQL and run in pgAdmin
-- =====================================================================
-- SETUP
--   1. Run the two CREATE TABLE statements below.
--   2. Import fund_list.csv into funds, and metrics.csv into metrics
--      (pgAdmin: right-click the table > Import/Export Data, format csv, Header on).
--   3. Run the queries one at a time.
--
-- UNITS: fees and returns are stored as decimals (0.0056 means 0.56%).
--        The queries multiply by 100 to show them as percentages.
-- =====================================================================

CREATE TABLE IF NOT EXISTS funds (
    ticker TEXT PRIMARY KEY, name TEXT, role TEXT, style TEXT,
    fee_ocf_pct NUMERIC, fund_size_gbp_m NUMERIC, launch_year INTEGER, manager TEXT
);

CREATE TABLE IF NOT EXISTS metrics (
    ticker TEXT PRIMARY KEY, name TEXT, ann_return NUMERIC, ann_volatility NUMERIC,
    sharpe NUMERIC, max_drawdown NUMERIC, beta NUMERIC, excess_return NUMERIC,
    tracking_error NUMERIC, info_ratio NUMERIC, hit_rate NUMERIC, up_capture NUMERIC,
    down_capture NUMERIC, pct_3y_windows_ahead NUMERIC
);


-- ---------------------------------------------------------------------
-- QUERY 1  (SELECT, ORDER BY)
-- Business question: Which funds charge the most?
-- ---------------------------------------------------------------------
SELECT ticker,
       name,
       ROUND(CAST(fee_ocf_pct AS NUMERIC) * 100, 2) AS fee_pct          -- the fee as a number
FROM funds
WHERE role = 'Fund'                                    -- leave out the benchmark
ORDER BY fee_pct DESC;                                 -- DESC = highest first


-- ---------------------------------------------------------------------
-- QUERY 2  (WHERE)
-- Business question: Which funds charge more than 0.75% a year?
-- ---------------------------------------------------------------------
SELECT ticker,
       name,
       ROUND(CAST(fee_ocf_pct AS NUMERIC) * 100, 2) AS fee_pct
FROM funds
WHERE role = 'Fund'
  AND CAST(fee_ocf_pct AS NUMERIC) > 0.0075                 -- 0.0075 = 0.75%; both conditions must be true
ORDER BY fee_pct DESC;


-- ---------------------------------------------------------------------
-- QUERY 3  (GROUP BY, COUNT, AVG)
-- Business question: Do some investment styles cost more than others?
-- ---------------------------------------------------------------------
SELECT style,
       COUNT(*)                                   AS number_of_funds,
       ROUND(AVG(CAST(fee_ocf_pct AS NUMERIC)) * 100, 2)   AS average_fee_pct
FROM funds
WHERE role = 'Fund'
GROUP BY style                                         -- one row per style
ORDER BY average_fee_pct DESC;


-- ---------------------------------------------------------------------
-- QUERY 4  (JOIN)
-- Business question: Show each fund's fee next to its performance.
-- The two tables share the column "ticker", so we join on it.
-- ---------------------------------------------------------------------
SELECT f.ticker,
       f.name,
       ROUND(CAST(f.fee_ocf_pct AS NUMERIC) * 100, 2)                      AS fee_pct,
       ROUND(CAST(m.ann_return AS NUMERIC) * 100, 1)       AS annual_return_pct,
       ROUND(CAST(m.excess_return AS NUMERIC) * 100, 1)    AS excess_return_pct,
       ROUND(CAST(m.info_ratio AS NUMERIC), 4)             AS information_ratio
FROM funds AS f                                        -- "f" is a short nickname
JOIN metrics AS m                                      -- "m" is a short nickname
  ON f.ticker = m.ticker                               -- match rows with the same ticker
WHERE f.role = 'Fund'
ORDER BY information_ratio DESC;


-- ---------------------------------------------------------------------
-- QUERY 5  (JOIN + WHERE) – the "so what" query for the memo
-- Business question: Which funds are expensive AND failed to beat the index?
-- A client is paying for active management here and not getting it.
-- ---------------------------------------------------------------------
SELECT f.ticker,
       f.name,
       ROUND(CAST(f.fee_ocf_pct AS NUMERIC) * 100, 2)                      AS fee_pct,
       ROUND(CAST(m.excess_return AS NUMERIC) * 100, 1)    AS excess_return_pct
FROM funds AS f
JOIN metrics AS m
  ON f.ticker = m.ticker
WHERE f.role = 'Fund'
  AND CAST(f.fee_ocf_pct AS NUMERIC) > (                  -- fee above the average fee...
        SELECT AVG(CAST(fee_ocf_pct AS NUMERIC)) FROM funds WHERE role = 'Fund')
  AND CAST(m.excess_return AS NUMERIC) < 0                -- ...and behind the index
ORDER BY excess_return_pct;


-- ---------------------------------------------------------------------
-- QUERY 6  (CASE WHEN) – a simple screening rule
-- Business question: Label every fund Pass / Review / Fail on three tests.
-- ---------------------------------------------------------------------
SELECT m.ticker,
       m.name,
       ROUND(CAST(m.info_ratio AS NUMERIC), 4)                    AS information_ratio,
       ROUND(CAST(m.down_capture AS NUMERIC) * 100, 0)            AS down_capture_pct,
       ROUND(CAST(m.pct_3y_windows_ahead AS NUMERIC) * 100, 0)    AS pct_3y_periods_ahead,
       CASE
         WHEN CAST(m.info_ratio AS NUMERIC) >= 0.3
          AND CAST(m.down_capture AS NUMERIC) < 1
          AND CAST(m.pct_3y_windows_ahead AS NUMERIC) >= 0.5 THEN 'Pass'
         WHEN CAST(m.info_ratio AS NUMERIC) > 0                 THEN 'Review'
         ELSE 'Fail'
       END AS screen_result
FROM metrics AS m
WHERE m.ticker <> 'FTAL.L'                              -- <> means "not equal to"
ORDER BY information_ratio DESC;

-- ---------------------------------------------------------------------
-- QUERY 7  (subquery)
-- Business question: Which trusts fell further than the index at their worst?
-- ---------------------------------------------------------------------
SELECT ticker,
       name,
       ROUND(CAST(max_drawdown AS NUMERIC) * 100, 1) AS max_drawdown_pct
FROM metrics
WHERE CAST(max_drawdown AS NUMERIC) <
      (SELECT CAST(max_drawdown AS NUMERIC) FROM metrics WHERE ticker = 'FTAL.L')
ORDER BY CAST(max_drawdown AS NUMERIC);
