alter table public.agm_ofertas
 add column tipo text not null default 'Venda' check(tipo in ('Venda','Compra','Serviço','Safra futura')),
 add column perfil text not null default 'Anunciante' check(perfil in ('Anunciante','Produtor','Comprador','Indústria','Trader','Intermediário','Logística','Tecnologia')),
 add column empresa text not null default '' check(length(empresa)<=90),
 add column entrega text not null default '' check(length(entrega)<=150),
 add column moeda text not null default 'USD' check(moeda in ('USD','BRL','EUR','CNY')),
 add constraint agm_safra check(tipo <> 'Safra futura' or length(trim(entrega))>0);
grant insert(tipo,perfil,empresa,entrega,moeda),update(tipo,perfil,empresa,entrega,moeda) on public.agm_ofertas to authenticated;
