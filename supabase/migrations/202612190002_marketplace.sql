create table public.agm_ofertas (
 id uuid primary key default gen_random_uuid(),
 vendedor uuid not null default auth.uid() references auth.users(id) on delete cascade,
 produto text not null check(length(trim(produto)) between 1 and 80),
 origem text not null check(length(trim(origem)) between 1 and 120),
 categoria text not null check(length(categoria) between 1 and 40),
 unidade text not null check(length(unidade) between 1 and 25),
 preco numeric(14,2) not null check(preco > 0 and preco < 1e12),
 quantidade numeric(14,2) not null check(quantidade > 0 and quantidade < 1e12),
 ativa boolean not null default true,
 criada timestamptz not null default now()
);
create index agm_vendedor on public.agm_ofertas(vendedor);
alter table public.agm_ofertas enable row level security;
revoke all on public.agm_ofertas from public,anon,authenticated;
grant select on public.agm_ofertas to anon,authenticated;
grant insert(produto,origem,categoria,unidade,preco,quantidade),update(produto,origem,categoria,unidade,preco,quantidade,ativa) on public.agm_ofertas to authenticated;
create policy catalogo on public.agm_ofertas for select using (ativa or vendedor=(select auth.uid()));
create policy publicar on public.agm_ofertas for insert to authenticated with check (vendedor=(select auth.uid()) and not coalesce((auth.jwt()->>'is_anonymous')::boolean,false));
create policy editar on public.agm_ofertas for update to authenticated using (vendedor=(select auth.uid())) with check(vendedor=(select auth.uid()));
create table public.agm_pedidos (
 id uuid primary key default gen_random_uuid(),
 oferta uuid not null references public.agm_ofertas(id) on delete cascade,
 comprador uuid not null default auth.uid() references auth.users(id) on delete cascade,
 quantidade numeric(14,2) not null check(quantidade > 0 and quantidade < 1e12),
 mensagem text not null check(length(trim(mensagem)) between 1 and 500),
 resposta text check(length(trim(resposta)) between 1 and 500),
 criado timestamptz not null default now()
);
create index agm_oferta on public.agm_pedidos(oferta);
create index agm_comprador on public.agm_pedidos(comprador);
alter table public.agm_pedidos enable row level security;
revoke all on public.agm_pedidos from public,anon,authenticated;
grant select,insert(oferta,quantidade,mensagem),update(resposta) on public.agm_pedidos to authenticated;
create policy solicitar on public.agm_pedidos for insert to authenticated with check(
 comprador=(select auth.uid()) and not coalesce((auth.jwt()->>'is_anonymous')::boolean,false) and exists(select 1 from public.agm_ofertas o where o.id=oferta and o.ativa and o.vendedor<>auth.uid() and o.quantidade>=agm_pedidos.quantidade));
create policy participantes on public.agm_pedidos for select to authenticated using (
 comprador=(select auth.uid()) or exists(select 1 from public.agm_ofertas o where o.id=oferta and o.vendedor=auth.uid()));
create policy responder on public.agm_pedidos for update to authenticated using(
 exists(select 1 from public.agm_ofertas o where o.id=oferta and o.vendedor=auth.uid()));
