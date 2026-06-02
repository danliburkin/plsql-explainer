-- Example: Monthly credit exposure aggregation package
-- Used in examples/ to demonstrate plsql-explainer output

CREATE OR REPLACE PACKAGE BODY credit_exposure_pkg AS

  PROCEDURE calculate_monthly_exposure(
    p_month      IN DATE,
    p_portfolio  IN VARCHAR2,
    p_status     OUT VARCHAR2
  ) IS
    v_total_exposure  NUMBER := 0;
    v_counterparty_id NUMBER;
    v_limit           NUMBER;

    CURSOR c_positions IS
      SELECT counterparty_id, SUM(notional_amount * risk_weight) AS weighted_exposure
      FROM   credit_positions
      WHERE  portfolio_code = p_portfolio
        AND  position_date  = TRUNC(p_month, 'MM')
        AND  status         = 'ACTIVE'
      GROUP BY counterparty_id;

  BEGIN
    FOR rec IN c_positions LOOP
      -- Fetch approved credit limit for this counterparty
      SELECT approved_limit
      INTO   v_limit
      FROM   counterparty_limits
      WHERE  counterparty_id = rec.counterparty_id
        AND  ROWNUM = 1;

      -- Flag breach if exposure exceeds limit
      IF rec.weighted_exposure > v_limit THEN
        INSERT INTO limit_breaches (counterparty_id, breach_date, exposure_amount, limit_amount)
        VALUES (rec.counterparty_id, SYSDATE, rec.weighted_exposure, v_limit);
      END IF;

      v_total_exposure := v_total_exposure + rec.weighted_exposure;
    END LOOP;

    -- Write summary record
    MERGE INTO exposure_summary s
    USING (SELECT p_portfolio AS portfolio_code, TRUNC(p_month, 'MM') AS report_month,
                  v_total_exposure AS total_exposure FROM DUAL) src
    ON (s.portfolio_code = src.portfolio_code AND s.report_month = src.report_month)
    WHEN MATCHED THEN
      UPDATE SET s.total_exposure = src.total_exposure, s.updated_at = SYSDATE
    WHEN NOT MATCHED THEN
      INSERT (portfolio_code, report_month, total_exposure, created_at)
      VALUES (src.portfolio_code, src.report_month, src.total_exposure, SYSDATE);

    COMMIT;
    p_status := 'OK';

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK;
      p_status := 'ERROR: Missing counterparty limit data';
    WHEN OTHERS THEN
      ROLLBACK;
      p_status := 'ERROR: ' || SQLERRM;
  END calculate_monthly_exposure;

END credit_exposure_pkg;
