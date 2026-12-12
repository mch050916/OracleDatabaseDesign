-- sqlplus user/password@db @run_all.sql
whenever sqlerror exit failure
set echo off feedback on
@schema.sql
@seed.sql
@tests.sql
@queries.sql
exit
