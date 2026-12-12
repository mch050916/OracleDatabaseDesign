-- Reports over the sample data.
set pagesize 100 linesize 160
column cruise_name   format a16
column ship_name     format a14
column port_name     format a10
column country_name  format a12
column minor         format a14
column guardian      format a14
column operator_name format a24
column passenger     format a14
ALTER SESSION SET nls_date_format = 'DD-Mon HH24:MI';

PROMPT 1. Itinerary for every cruise, in stop order
SELECT c.cruise_name, cp.stop_no, p.port_name, co.country_name, cp.arrive_at, cp.depart_at
FROM cruise c
JOIN cruise_port cp ON cp.cruise_id = c.cruise_id
JOIN port p         ON p.port_code = cp.port_code
JOIN country co     ON co.country_code = p.country_code
ORDER BY c.cruise_id, cp.stop_no;

PROMPT 2. Beds booked against beds available, per cruise
SELECT c.cruise_name, s.ship_name,
       COUNT(m.passenger_id) AS passengers,
       (SELECT SUM(cabin_sleep_capacity) FROM cabin WHERE ship_code = s.ship_code) AS beds
FROM cruise c
JOIN ship s          ON s.ship_code = c.ship_code
LEFT JOIN manifest m ON m.cruise_id = c.cruise_id
GROUP BY c.cruise_name, s.ship_code, s.ship_name
ORDER BY c.cruise_name;

PROMPT 3. Minors on each cruise, and whether their guardian is booked on the same cruise
SELECT c.cruise_name,
       p.passenger_first_name || ' ' || p.passenger_last_name AS minor,
       TRUNC(MONTHS_BETWEEN(dep.depart_at, p.passenger_birth_date) / 12) AS age_at_departure,
       g.passenger_first_name || ' ' || g.passenger_last_name AS guardian,
       CASE WHEN gm.passenger_id IS NULL THEN 'NOT ON BOARD' ELSE 'on board' END AS guardian_status
FROM manifest m
JOIN cruise c       ON c.cruise_id = m.cruise_id
JOIN cruise_port dep ON dep.cruise_id = c.cruise_id AND dep.stop_no = 1
JOIN passenger p    ON p.passenger_id = m.passenger_id
LEFT JOIN passenger g ON g.passenger_id = p.guardian_id
LEFT JOIN manifest gm ON gm.cruise_id = m.cruise_id AND gm.passenger_id = p.guardian_id
WHERE MONTHS_BETWEEN(dep.depart_at, p.passenger_birth_date) < 18 * 12
ORDER BY c.cruise_name, minor;

PROMPT 4. Ticket revenue per operator
SELECT o.operator_name, COUNT(*) AS passengers, SUM(c.cruise_cost_per_person) AS revenue
FROM manifest m
JOIN cruise c   ON c.cruise_id = m.cruise_id
JOIN ship s     ON s.ship_code = c.ship_code
JOIN operator o ON o.operator_id = s.operator_id
GROUP BY o.operator_name
ORDER BY revenue DESC;

PROMPT 5. Repeat passengers
SELECT p.passenger_first_name || ' ' || p.passenger_last_name AS passenger, COUNT(*) AS cruises
FROM manifest m
JOIN passenger p ON p.passenger_id = m.passenger_id
GROUP BY p.passenger_id, p.passenger_first_name, p.passenger_last_name
HAVING COUNT(*) > 1;
