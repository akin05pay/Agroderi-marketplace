create table public.agm_compras(
 id uuid primary key,
 comprador uuid not null default auth.uid() references auth.users(id) on delete cascade,
 criado timestamptz not null default now(),
 produto text not null check(length(produto)<=80),
 resumo text not null check(length(resumo)<=1500),
 oferta uuid not null,
 pedido uuid
);
create index agm_compras_usuario on public.agm_compras(comprador,criado desc);
alter table public.agm_compras enable row level security;
revoke all on public.agm_compras from public,anon,authenticated;
grant select,insert on public.agm_compras to authenticated;
create policy compras_proprias on public.agm_compras for select to authenticated using(comprador=(select auth.uid()));
create policy registrar_compra on public.agm_compras for insert to authenticated with check(comprador=(select auth.uid()) and
 ((pedido is null and exists (select 1 from public.agm_ofertas o where o.id=oferta and o.vendedor=auth.uid() and o.tipo='Compra'))
 or exists(select 1 from public.agm_pedidos p where p.id=pedido and p.comprador=auth.uid() and p.oferta=agm_compras.oferta)));
create function public.agm_solicitar(d jsonb) returns uuid language plpgsql security invoker set search_path='' as $$
declare
 ref uuid:=(d->>'id')::uuid;
 alvo uuid:=(d->>'oferta')::uuid;
 pedido_id uuid;
 qtd numeric(14,2):=(d->>'quantidade')::numeric;
 v_preco numeric(14,2):=(d->>'preco')::numeric;
 nome text:=d->>'produto';
begin
 if exists(select 1 from public.agm_compras where id=ref) then return ref;end if;
 if alvo is null then
  insert into public.agm_ofertas(produto,origem,categoria,unidade,preco,quantidade,tipo,perfil,empresa,entrega,moeda)
  values(nome,d->>'destino',d->>'categoria',d->>'unidade',v_preco,qtd,'Compra','Comprador',d->>'empresa',d->>'entrega','BRL') returning id into alvo;
 else
  if not exists(select 1 from public.agm_ofertas o where o.id=alvo and o.ativa and o.tipo='Venda' and o.preco=v_preco and o.quantidade>=qtd and o.produto=nome and o.unidade=d->>'unidade' and o.moeda=d->>'moeda') then raise exception 'Oferta alterada';end if;
  insert into public.agm_pedidos(oferta,quantidade,mensagem) values(alvo,qtd,d->>'resumo') returning id into pedido_id;
 end if;
 insert into public.agm_compras(id,produto,resumo,oferta,pedido) values(ref,nome,d->>'resumo',alvo,pedido_id);
 return ref;
end;$$;
revoke all on function public.agm_solicitar(jsonb) from public,anon;
grant execute on function public.agm_solicitar(jsonb) to authenticated;
