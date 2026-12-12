-- Constraint tests: each bad row must be rejected with the expected error,
-- and each good row must be accepted. Any failure raises and stops the run.
set serveroutput on
DECLARE
  failures PLS_INTEGER := 0;

  PROCEDURE expect_error(name VARCHAR2, stmt VARCHAR2, code PLS_INTEGER) IS
  BEGIN
    EXECUTE IMMEDIATE stmt;
    failures := failures + 1;
    DBMS_OUTPUT.PUT_LINE('FAIL ' || name || ': accepted, expected ORA' || code);
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE = code THEN DBMS_OUTPUT.PUT_LINE('ok   ' || name);
    ELSE failures := failures + 1;
         DBMS_OUTPUT.PUT_LINE('FAIL ' || name || ': ' || SQLERRM);
    END IF;
  END;

  PROCEDURE expect_ok(name VARCHAR2, stmt VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE stmt;
    DBMS_OUTPUT.PUT_LINE('ok   ' || name);
  EXCEPTION WHEN OTHERS THEN
    failures := failures + 1;
    DBMS_OUTPUT.PUT_LINE('FAIL ' || name || ': ' || SQLERRM);
  END;
BEGIN
  expect_error('cabin must be on the ship sailing the cruise',
    'INSERT INTO manifest VALUES (2, 6, 1, 101, NULL)', -2291);
  expect_error('passenger booked twice on one cruise',
    'INSERT INTO manifest VALUES (1, 1, 1, 101, NULL)', -1);
  expect_error('latitude outside -90..90',
    'INSERT INTO port (port_name, port_latitude, port_longitude, country_code) VALUES (''Nowhere'', 95, 0, ''AU'')', -2290);
  expect_error('passenger cannot be their own guardian',
    'UPDATE passenger SET guardian_id = passenger_id WHERE passenger_id = 3', -2290);
  expect_error('cruise cannot leave a port before arriving',
    'UPDATE cruise_port SET depart_at = arrive_at - 1 WHERE cruise_id = 1 AND stop_no = 2', -2290);
  expect_error('unknown cabin class',
    'INSERT INTO cabin VALUES (1, 999, 2, ''X'')', -2290);
  expect_error('operator name is text, and required',
    'INSERT INTO operator (operator_name, operator_ceo_name) VALUES (NULL, ''A Person'')', -1400);
  expect_error('ship with cruises cannot be deleted',
    'DELETE FROM ship WHERE ship_code = 1', -2292);

  expect_ok('a passenger can sail more than one cruise',
    'INSERT INTO manifest VALUES (3, 1, 1, 301, NULL)');
  expect_ok('one port can be on many cruises',
    'INSERT INTO cruise_port VALUES (2, 4, 1, TIMESTAMP ''2026-02-12 08:00:00'', NULL)');
  expect_ok('coordinates keep their decimals',
    'INSERT INTO port (port_name, port_latitude, port_longitude, country_code) VALUES (''Lautoka'', -17.6242, 177.4528, ''FJ'')');
  expect_ok('phone numbers keep a leading 0 and +',
    'INSERT INTO passenger (passenger_first_name, passenger_last_name, passenger_gender, passenger_birth_date, passenger_phone_no, address_id) VALUES (''Zoe'', ''Lim'', ''F'', DATE ''2000-01-01'', ''+61 0400 000 000'', 3)');

  ROLLBACK;
  IF failures > 0 THEN
    RAISE_APPLICATION_ERROR(-20000, failures || ' constraint test(s) failed');
  END IF;
  DBMS_OUTPUT.PUT_LINE('All constraint tests passed');
END;
/
