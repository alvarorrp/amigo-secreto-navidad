-- =====================================================================
--  Amigo Secreto Navideño · base de datos para Supabase (plan gratuito)
--  Pega TODO este archivo en Supabase → SQL Editor → Run.
--  Es seguro ejecutarlo varias veces: no borra datos. Si tenías la
--  versión anterior (tablas en inglés), las renombra a español.
--
--  Tablas:
--    juegos              → cada amigo secreto que se organiza
--    participantes       → las personas de cada juego y a quién le regalan
--    deseos              → cada regalo que pide un participante (hasta 5)
--    deseos_links        → links de referencia de cada deseo (hasta 3 tiendas por deseo)
--    intentos_fallidos   → registro de usuarios mal escritos (anti fuerza bruta)
--
--  Seguridad:
--    * Las tablas tienen RLS activado y NINGUNA política: el navegador
--      no puede leerlas ni escribirlas directamente.
--    * Todo pasa por funciones que validan el PIN del organizador o el
--      usuario navideño de cada participante.
--    * El sorteo se hace dentro de la base de datos: nadie, ni el
--      organizador, ve quién le tocó a quién.
-- =====================================================================

create extension if not exists pgcrypto with schema extensions;

-- ---------- Migración desde la versión anterior (nombres en inglés) ----------
do $$
declare r record;
begin
  -- quitar funciones antiguas (se recrean abajo con nombres en español)
  for r in select p.oid::regprocedure as f from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in
             ('norm_user','assert_admin','create_game','admin_get','admin_save','admin_draw',
              'admin_reset','login','save_wishes','reveal','set_avatar','lista_deseos')
  loop execute 'drop function ' || r.f || ' cascade'; end loop;

  if to_regclass('public.games') is not null and to_regclass('public.juegos') is null then
    alter table public.games rename to juegos;
    alter table public.juegos rename column code       to codigo;
    alter table public.juegos rename column title      to titulo;
    alter table public.juegos rename column pin_hash   to pin_cifrado;
    alter table public.juegos rename column budget     to presupuesto;
    alter table public.juegos rename column event_date to fecha_intercambio;
    alter table public.juegos rename column mutual     to sin_cruces;
    alter table public.juegos rename column exclusions to exclusiones;
    alter table public.juegos rename column drawn_at   to sorteado_en;
    alter table public.juegos rename column created_at to creado_en;
  end if;
  if to_regclass('public.participants') is not null and to_regclass('public.participantes') is null then
    alter table public.participants rename to participantes;
    alter table public.participantes rename column game_code     to codigo_juego;
    alter table public.participantes rename column name          to nombre;
    alter table public.participantes rename column username      to usuario;
    alter table public.participantes rename column username_norm to usuario_normalizado;
    alter table public.participantes rename column wishes        to deseos;
    alter table public.participantes rename column receiver_id   to le_regala_a;
    alter table public.participantes rename column seen_at       to descubrio_en;
    if exists (select 1 from information_schema.columns where table_schema='public' and table_name='participantes' and column_name='avatar') then
      alter table public.participantes rename column avatar to personaje;
    end if;
  end if;
  if to_regclass('public.login_fails') is not null and to_regclass('public.intentos_fallidos') is null then
    alter table public.login_fails rename to intentos_fallidos;
    alter table public.intentos_fallidos rename column game_code to codigo_juego;
    alter table public.intentos_fallidos rename column at        to fecha;
  end if;
end $$;

-- ---------- Tablas ----------
create table if not exists public.juegos (
  codigo             text primary key,
  titulo             text not null default 'Amigo Secreto Navideño',
  pin_cifrado        text not null,
  presupuesto        text not null default '',
  fecha_intercambio  text not null default '',
  sin_cruces         boolean not null default true,
  exclusiones        jsonb not null default '[]'::jsonb,
  sorteado_en        timestamptz,
  creado_en          timestamptz not null default now()
);

create table if not exists public.participantes (
  id                   bigint generated always as identity primary key,
  codigo_juego         text not null references public.juegos(codigo) on delete cascade on update cascade,
  nombre               text not null,
  usuario              text not null,
  usuario_normalizado  text not null,
  personaje            text not null default '',
  le_regala_a          bigint references public.participantes(id) on delete set null,
  descubrio_en         timestamptz,
  unique (codigo_juego, nombre),
  unique (codigo_juego, usuario_normalizado)
);
alter table public.participantes add column if not exists personaje text not null default '';

create table if not exists public.deseos (
  id               bigint generated always as identity primary key,
  participante_id  bigint not null references public.participantes(id) on delete cascade,
  posicion         smallint not null,
  texto            text not null,
  creado_en        timestamptz not null default now()
);
create index if not exists deseos_participante_idx on public.deseos (participante_id, posicion);

create table if not exists public.deseos_links (
  id         bigint generated always as identity primary key,
  deseo_id   bigint not null references public.deseos(id) on delete cascade,
  posicion   smallint not null,
  url        text not null check (url ~* '^https?://'),
  tienda     text not null default ''
);
create index if not exists deseos_links_deseo_idx on public.deseos_links (deseo_id, posicion);

-- Migración: si los deseos estaban en la columna participantes.deseos (versión anterior),
-- se pasan a las tablas nuevas y luego se quita esa columna.
do $$
declare p record; e jsonb; i int; k int; did bigint; t text; l text; links jsonb;
begin
  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'participantes' and column_name = 'deseos') then
    for p in execute 'select id, deseos from public.participantes' loop
      i := 0;
      for e in select * from jsonb_array_elements(coalesce(p.deseos, '[]'::jsonb)) loop
        t := trim(case jsonb_typeof(e) when 'string' then e #>> '{}' when 'object' then coalesce(e ->> 't', '') else '' end);
        continue when t = '';
        i := i + 1;
        insert into public.deseos (participante_id, posicion, texto) values (p.id, i, left(t, 120)) returning id into did;
        links := case when jsonb_typeof(e) = 'object' and e ? 'u' then jsonb_build_array(e -> 'u') else '[]'::jsonb end;
        k := 0;
        for l in select trim(x) from jsonb_array_elements_text(links) x loop
          continue when l !~* '^https?://[^[:space:]<>"]{3,}$';
          k := k + 1;
          insert into public.deseos_links (deseo_id, posicion, url, tienda)
          values (did, k, left(l, 400), regexp_replace(coalesce(substring(l from '^https?://([^/:?#]+)'), ''), '^www\.', ''));
        end loop;
      end loop;
    end loop;
    alter table public.participantes drop column deseos;
  end if;
end $$;

create table if not exists public.intentos_fallidos (
  codigo_juego  text not null,
  fecha         timestamptz not null default now()
);
create index if not exists intentos_fallidos_idx on public.intentos_fallidos (codigo_juego, fecha);
drop index if exists public.login_fails_idx;

comment on table  public.juegos is 'Cada amigo secreto que se organiza';
comment on column public.juegos.codigo is 'Código de 6 caracteres que va en el link (?g=CODIGO)';
comment on column public.juegos.pin_cifrado is 'PIN del organizador cifrado con bcrypt (nunca se guarda en texto)';
comment on column public.juegos.presupuesto is 'Monto del regalo con su moneda, ej. S/ 80';
comment on column public.juegos.fecha_intercambio is 'Día del intercambio en formato AAAA-MM-DD o AAAA-MM-DDTHH:MM (hora opcional)';
comment on column public.juegos.titulo is 'Nombre del equipo o grupo';
comment on column public.juegos.sin_cruces is 'Si es verdadero, A no puede regalarle a B si B le regala a A';
comment on column public.juegos.exclusiones is 'Pares de nombres que no deben tocarse, ej. [["Ana","Luis"]]';
comment on column public.juegos.sorteado_en is 'Fecha del sorteo; vacío si aún no se sortea';
comment on table  public.participantes is 'Personas de cada juego, sus deseos y a quién le regalan';
comment on column public.participantes.usuario is 'Usuario navideño: funciona como contraseña del participante';
comment on column public.participantes.usuario_normalizado is 'Usuario sin mayúsculas, tildes ni espacios (para comparar)';
comment on column public.participantes.personaje is 'Personaje elegido (copo, reno, pingu, ...)';
comment on table  public.deseos is 'Cada regalo que pide un participante (hasta 5), en orden';
comment on column public.deseos.texto is 'Qué le gustaría recibir, ej. Audífonos inalámbricos';
comment on table  public.deseos_links is 'Links de referencia de cada deseo (hasta 3 tiendas por deseo)';
comment on column public.deseos_links.url is 'Link completo al producto (solo http/https)';
comment on column public.deseos_links.tienda is 'Dominio de la tienda, ej. falabella.com.pe';
comment on column public.participantes.le_regala_a is 'id del participante al que le regala (secreto)';
comment on column public.participantes.descubrio_en is 'Cuándo vio a su amigo secreto por primera vez';
comment on table  public.intentos_fallidos is 'Usuarios mal escritos; sirve para frenar intentos masivos';

alter table public.juegos            enable row level security;
alter table public.participantes     enable row level security;
alter table public.intentos_fallidos enable row level security;
alter table public.deseos            enable row level security;
alter table public.deseos_links      enable row level security;
revoke all on public.juegos, public.participantes, public.deseos, public.deseos_links, public.intentos_fallidos from anon, authenticated;

-- ---------- Ayudantes (no expuestos) ----------
create or replace function public.normalizar_usuario(p text) returns text
language sql immutable as $$
  select regexp_replace(
           lower(translate(coalesce(p,''), 'áéíóúüñÁÉÍÓÚÜÑàèìòùÀÈÌÒÙ', 'aeiouunaeiouunaeiouaeiou')),
           '[^a-z0-9]', '', 'g')
$$;

-- Lista de deseos de un participante, con sus links: [{"t": texto, "links": [url, ...]}]
create or replace function public.lista_deseos(p_participante bigint) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           't', d.texto,
           'links', coalesce((select jsonb_agg(l.url order by l.posicion) from deseos_links l where l.deseo_id = d.id), '[]'::jsonb))
         order by d.posicion), '[]'::jsonb)
  from deseos d where d.participante_id = p_participante
$$;

create or replace function public.validar_organizador(p_codigo text, p_pin text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not exists (select 1 from juegos where codigo = upper(p_codigo)
                 and pin_cifrado = crypt(coalesce(p_pin,''), pin_cifrado)) then
    perform pg_sleep(0.6);
    raise exception 'PIN incorrecto o juego inexistente';
  end if;
end $$;

-- ---------- Organizador ----------
create or replace function public.crear_juego(p_titulo text, p_pin text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare v_codigo text;
begin
  if length(coalesce(p_pin,'')) < 4 then
    raise exception 'El PIN debe tener al menos 4 caracteres';
  end if;
  loop
    v_codigo := upper(substr(encode(gen_random_bytes(4), 'hex'), 1, 6));
    exit when not exists (select 1 from juegos where codigo = v_codigo);
  end loop;
  insert into juegos (codigo, titulo, pin_cifrado)
  values (v_codigo, left(coalesce(nullif(trim(p_titulo), ''), 'Amigo Secreto Navideño'), 60),
          crypt(p_pin, gen_salt('bf')));
  return v_codigo;
end $$;

create or replace function public.ver_juego(p_codigo text, p_pin text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform validar_organizador(p_codigo, p_pin);
  return (
    select jsonb_build_object(
      'code', j.codigo, 'title', j.titulo, 'budget', j.presupuesto, 'date', j.fecha_intercambio,
      'mutual', j.sin_cruces, 'exclusions', j.exclusiones, 'drawn', j.sorteado_en is not null,
      'people', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'name', p.nombre, 'username', p.usuario, 'avatar', p.personaje,
                 'wishes', (select count(*) from deseos d where d.participante_id = p.id), 'seen', p.descubrio_en is not null)
               order by p.id)
        from participantes p where p.codigo_juego = j.codigo), '[]'::jsonb))
    from juegos j where j.codigo = upper(p_codigo));
end $$;

create or replace function public.guardar_juego(
  p_codigo text, p_pin text, p_titulo text, p_presupuesto text, p_fecha text,
  p_sin_cruces boolean, p_participantes jsonb, p_exclusiones jsonb) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare v_sorteado boolean; v_nombres text[]; e jsonb;
begin
  perform validar_organizador(p_codigo, p_pin);
  update juegos set titulo = left(coalesce(nullif(trim(p_titulo), ''), titulo), 60),
                    presupuesto = left(coalesce(p_presupuesto, ''), 60),
                    fecha_intercambio = left(coalesce(p_fecha, ''), 80)
   where codigo = upper(p_codigo)
   returning sorteado_en is not null into v_sorteado;

  -- Después del sorteo solo se pueden cambiar título, presupuesto y fecha.
  if v_sorteado then return ver_juego(p_codigo, p_pin); end if;

  if jsonb_typeof(p_participantes) <> 'array' or jsonb_array_length(p_participantes) > 60 then
    raise exception 'Lista de participantes inválida (máximo 60)';
  end if;
  select array_agg(trim(x->>'name')) into v_nombres from jsonb_array_elements(p_participantes) x;
  if exists (select 1 from jsonb_array_elements(p_participantes) x
             where length(trim(coalesce(x->>'name',''))) not between 1 and 40
                or length(trim(coalesce(x->>'username',''))) not between 3 and 40) then
    raise exception 'Nombre o usuario inválido';
  end if;

  update juegos set sin_cruces = coalesce(p_sin_cruces, true),
                    exclusiones = coalesce((
                      select jsonb_agg(x) from jsonb_array_elements(coalesce(p_exclusiones,'[]'::jsonb)) x
                      where jsonb_typeof(x) = 'array' and jsonb_array_length(x) = 2
                        and x->>0 = any(v_nombres) and x->>1 = any(v_nombres)), '[]'::jsonb)
   where codigo = upper(p_codigo);

  delete from participantes
   where codigo_juego = upper(p_codigo) and not (nombre = any(coalesce(v_nombres, '{}')));
  -- libera los usuarios por si se intercambian entre personas
  update participantes set usuario_normalizado = '~' || id where codigo_juego = upper(p_codigo);

  for e in select * from jsonb_array_elements(p_participantes) loop
    insert into participantes (codigo_juego, nombre, usuario, usuario_normalizado)
    values (upper(p_codigo), trim(e->>'name'), trim(e->>'username'), normalizar_usuario(e->>'username'))
    on conflict (codigo_juego, nombre) do update
      set usuario = excluded.usuario, usuario_normalizado = excluded.usuario_normalizado;
  end loop;
  return ver_juego(p_codigo, p_pin);
exception when unique_violation then
  raise exception 'Hay nombres o usuarios repetidos';
end $$;

create or replace function public.sortear(p_codigo text, p_pin text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare ids bigint[]; nombres text[]; perm bigint[]; n int; ok boolean := false;
        intentos int := 0; v_excl jsonb; v_sin_cruces boolean; j int; i int;
begin
  perform validar_organizador(p_codigo, p_pin);
  select array_agg(id order by id), array_agg(nombre order by id) into ids, nombres
    from participantes where codigo_juego = upper(p_codigo);
  n := coalesce(array_length(ids, 1), 0);
  if n < 3 then raise exception 'Se necesitan al menos 3 participantes'; end if;
  select exclusiones, sin_cruces into v_excl, v_sin_cruces from juegos where codigo = upper(p_codigo);

  -- Se baraja hasta encontrar una combinación que cumpla todas las reglas:
  -- cada persona da 1 regalo y recibe 1 (funciona con cantidades pares e impares).
  while not ok and intentos < 20000 loop
    intentos := intentos + 1;
    select array_agg(x order by random()) into perm from unnest(ids) x;
    ok := true;
    for i in 1..n loop
      j := array_position(ids, perm[i]);                         -- quién recibe
      if j = i then ok := false; exit; end if;                      -- nadie se regala a sí mismo
      if v_sin_cruces and n > 2 and perm[j] = ids[i] then ok := false; exit; end if;
      if exists (select 1 from jsonb_array_elements(v_excl) x
                 where (x->>0 = nombres[i] and x->>1 = nombres[j])
                    or (x->>1 = nombres[i] and x->>0 = nombres[j])) then
        ok := false; exit;
      end if;
    end loop;
  end loop;
  if not ok then raise exception 'Con estas reglas no hay combinación posible'; end if;

  update participantes p set le_regala_a = perm[array_position(ids, p.id)], descubrio_en = null
   where codigo_juego = upper(p_codigo);
  update juegos set sorteado_en = now() where codigo = upper(p_codigo);
  return ver_juego(p_codigo, p_pin);
end $$;

create or replace function public.reiniciar_sorteo(p_codigo text, p_pin text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform validar_organizador(p_codigo, p_pin);
  update participantes set le_regala_a = null, descubrio_en = null where codigo_juego = upper(p_codigo);
  update juegos set sorteado_en = null where codigo = upper(p_codigo);
  return ver_juego(p_codigo, p_pin);
end $$;

-- ---------- Datos públicos del juego (para la pantalla de ingreso) ----------
-- Solo nombre del equipo, monto, fecha y cantidad de participantes: nada secreto.
create or replace function public.info_juego(p_codigo text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('title', j.titulo, 'budget', j.presupuesto, 'date', j.fecha_intercambio,
                            'count', (select count(*) from participantes p where p.codigo_juego = j.codigo),
                            'drawn', j.sorteado_en is not null)
  from juegos j where j.codigo = upper(p_codigo)
$$;

-- ---------- Participantes ----------
create or replace function public.ingresar(p_codigo text, p_usuario text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare yo participantes; j juegos;
begin
  delete from intentos_fallidos where fecha < now() - interval '1 day';
  if (select count(*) from intentos_fallidos
       where codigo_juego = upper(p_codigo) and fecha > now() - interval '10 minutes') > 40 then
    raise exception 'Demasiados intentos. Espera unos minutos.';
  end if;
  select * into j from juegos where codigo = upper(p_codigo);
  if not found then raise exception 'Ese juego no existe'; end if;
  select * into yo from participantes
   where codigo_juego = j.codigo and usuario_normalizado = normalizar_usuario(p_usuario);
  if not found then
    insert into intentos_fallidos (codigo_juego) values (j.codigo);
    perform pg_sleep(0.8);
    return null;
  end if;
  return jsonb_build_object(
    'name', yo.nombre, 'username', yo.usuario, 'avatar', yo.personaje, 'title', j.titulo,
    'budget', j.presupuesto, 'date', j.fecha_intercambio, 'drawn', j.sorteado_en is not null,
    'wishes', lista_deseos(yo.id),
    -- Solo después de descubrirlo puede volver a ver a su amigo secreto y sus deseos
    'secret', case when yo.descubrio_en is not null and yo.le_regala_a is not null then (
                select jsonb_build_object('name', r.nombre, 'avatar', r.personaje, 'wishes', lista_deseos(r.id))
                from participantes r where r.id = yo.le_regala_a) end,
    'people', (select jsonb_agg(jsonb_build_object(
                 'name', p.nombre, 'avatar', p.personaje, 'hasWishes', exists (select 1 from deseos d where d.participante_id = p.id),
                 'seen', p.descubrio_en is not null) order by p.id)
               from participantes p where p.codigo_juego = j.codigo));
end $$;

create or replace function public.guardar_deseos(p_codigo text, p_usuario text, p_deseos jsonb) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
-- Recibe: [{"t": "Audífonos", "links": ["https://...", "https://..."]}, ...]
-- (también acepta el formato anterior: "texto" o {"t": ..., "u": ...})
declare v_id bigint; e jsonb; i int := 0; k int; v_t text; v_links jsonb; l text; v_deseo bigint;
begin
  if jsonb_typeof(p_deseos) <> 'array' or jsonb_array_length(p_deseos) > 5 then
    raise exception 'Máximo 5 deseos';
  end if;
  select id into v_id from participantes
   where codigo_juego = upper(p_codigo) and usuario_normalizado = normalizar_usuario(p_usuario);
  if not found then raise exception 'Usuario inválido'; end if;

  delete from deseos where participante_id = v_id;   -- sus links se borran en cascada
  for e in select * from jsonb_array_elements(p_deseos) loop
    v_t := trim(case jsonb_typeof(e) when 'string' then e #>> '{}' when 'object' then coalesce(e ->> 't', '') else '' end);
    continue when v_t = '';
    i := i + 1;
    insert into deseos (participante_id, posicion, texto) values (v_id, i, left(v_t, 120)) returning id into v_deseo;
    v_links := case when jsonb_typeof(e) <> 'object' then '[]'::jsonb
                    when jsonb_typeof(e -> 'links') = 'array' then e -> 'links'
                    when e ? 'u' then jsonb_build_array(e -> 'u')
                    else '[]'::jsonb end;
    k := 0;
    for l in select trim(x) from jsonb_array_elements_text(v_links) x loop
      continue when k >= 3 or l !~* '^https?://[^[:space:]<>"]{3,}$';
      k := k + 1;
      insert into deseos_links (deseo_id, posicion, url, tienda)
      values (v_deseo, k, left(l, 400), regexp_replace(coalesce(substring(l from '^https?://([^/:?#]+)'), ''), '^www\.', ''));
    end loop;
  end loop;
  return lista_deseos(v_id);
end $$;

create or replace function public.elegir_personaje(p_codigo text, p_usuario text, p_personaje text) returns text
language plpgsql security definer set search_path = public, extensions as $$
begin
  if coalesce(p_personaje, '') !~ '^[a-z]{2,12}$' then raise exception 'Personaje inválido'; end if;
  update participantes set personaje = p_personaje
   where codigo_juego = upper(p_codigo) and usuario_normalizado = normalizar_usuario(p_usuario);
  if not found then raise exception 'Usuario inválido'; end if;
  return p_personaje;
end $$;

create or replace function public.descubrir(p_codigo text, p_usuario text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare yo participantes; r participantes;
begin
  select * into yo from participantes
   where codigo_juego = upper(p_codigo) and usuario_normalizado = normalizar_usuario(p_usuario);
  if not found then raise exception 'Usuario inválido'; end if;
  if yo.le_regala_a is null then raise exception 'El sorteo todavía no se ha hecho'; end if;
  select * into r from participantes where id = yo.le_regala_a;
  update participantes set descubrio_en = coalesce(descubrio_en, now()) where id = yo.id;
  return jsonb_build_object('name', r.nombre, 'avatar', r.personaje, 'wishes', lista_deseos(r.id));
end $$;

-- ---------- Permisos: el navegador solo puede llamar a estas funciones ----------
revoke execute on all functions in schema public from public, anon, authenticated;
grant execute on function public.crear_juego(text, text)                                          to anon, authenticated;
grant execute on function public.ver_juego(text, text)                                            to anon, authenticated;
grant execute on function public.guardar_juego(text, text, text, text, text, boolean, jsonb, jsonb) to anon, authenticated;
grant execute on function public.sortear(text, text)                                              to anon, authenticated;
grant execute on function public.reiniciar_sorteo(text, text)                                     to anon, authenticated;
grant execute on function public.info_juego(text)                                           to anon, authenticated;
grant execute on function public.ingresar(text, text)                                             to anon, authenticated;
grant execute on function public.guardar_deseos(text, text, jsonb)                                to anon, authenticated;
grant execute on function public.elegir_personaje(text, text, text)                               to anon, authenticated;
grant execute on function public.descubrir(text, text)                                            to anon, authenticated;

-- Avisa a la API que recargue la lista de funciones
notify pgrst, 'reload schema';
