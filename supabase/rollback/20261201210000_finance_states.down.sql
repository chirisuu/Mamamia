-- Deshace 20261201210000_finance_states.sql.
-- OJO: borra la tabla y con ella los datos de todas las personas. Exporta antes.
drop function if exists public.save_finance_state(jsonb, bigint);
drop table if exists public.finance_states;
