create table public.agroderi_precos_demo (
 produto text primary key,
 usd numeric(14,2) not null check (usd > 0)
);
alter table public.agroderi_precos_demo enable row level security;
revoke all on public.agroderi_precos_demo from anon, authenticated;
grant select on public.agroderi_precos_demo to anon, authenticated;
create policy leitura_precos on public.agroderi_precos_demo for select to anon, authenticated using (true);
insert into public.agroderi_precos_demo values
('Soja em grãos',435),('Café arábica',325),('Milho amarelo',212),('Trigo panificável',268),
('Tomate',1.2),('Ureia granulada',385),('Petróleo bruto',78),('Cobre refinado',9400),
('Boi gordo',63),('Algodão',1850);
