-- =========================================================================
-- BIOMONITOR - EXEMPLO PARA DEMONSTRAÇÃO (dados fictícios)
--
--   Prestadora Exemplo (cliente)
--   ├ Usina A > Unidade Araçatuba (84 sedes em 8 setores) e Unidade Birigui
--   └ Usina B > Unidade Penápolis
--
-- Vistorias desde 20/10 até hoje, com o ritmo e as proporções de uma operação
-- real (a maioria com pressão baixa, poucos focos, fotos e observações),
-- status variados, alguns alertas de GPS, sedes com prazo especial e uma
-- vistoria desconsiderada. Rode depois de 01, 02 e dos dados iniciais.
-- Pode rodar de novo: as vistorias e os prazos de exemplo são refeitos
-- (as vistorias lançadas pelo app não são tocadas).
-- =========================================================================
begin;

-- Sorteios repetíveis: rodar de novo gera as mesmas sedes nos mesmos lugares
select setseed(0.4242);

-- Cliente, usinas (empresas) e unidades -------------------------------------
insert into public.clientes (id, nome) values
  ('b10b0000-0000-4000-8000-000000000006', 'Prestadora Exemplo')
on conflict (id) do update set nome = excluded.nome;

insert into public.empresas (id, cliente_id, nome) values
  ('b10b0000-0000-4000-8000-000000000001', 'b10b0000-0000-4000-8000-000000000006', 'Usina A'),
  ('b10b0000-0000-4000-8000-000000000003', 'b10b0000-0000-4000-8000-000000000006', 'Usina B')
on conflict (id) do update set nome = excluded.nome, cliente_id = excluded.cliente_id;

insert into public.usinas (id, empresa_id, nome, municipio, uf, inicio_monitoramento) values
  ('b10b0000-0000-4000-8000-000000000002', 'b10b0000-0000-4000-8000-000000000001', 'Unidade Araçatuba', 'Araçatuba', 'SP', '2026-10-20'),
  ('b10b0000-0000-4000-8000-000000000004', 'b10b0000-0000-4000-8000-000000000001', 'Unidade Birigui', 'Birigui', 'SP', '2026-10-20'),
  ('b10b0000-0000-4000-8000-000000000005', 'b10b0000-0000-4000-8000-000000000003', 'Unidade Penápolis', 'Penápolis', 'SP', '2026-10-20')
on conflict (id) do update set
  nome = excluded.nome, municipio = excluded.municipio, uf = excluded.uf,
  inicio_monitoramento = excluded.inicio_monitoramento;

-- Sedes de Birigui e Penápolis ------------------------------------------------
insert into public.sedes (usina_id, num_sede, nome, fa, fazenda, proprietario, regiao, local)
select u, n, n || ' - ' || prop, fa, faz, prop, reg,
       extensions.st_setsrid(extensions.st_makepoint(lon, lat), 4326)::extensions.geography
from (values
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '1',  '910001', 'SITIO BOA ESPERANCA',   'Joaquim Ribeiro',   'Birigui - Setor Norte', -21.2412, -50.3521),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '2',  '910002', 'FAZENDA SAO BENTO',     'Luzia Carvalho',    'Birigui - Setor Norte', -21.2335, -50.3198),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '3',  '910003', 'SITIO TRES MARIAS',     'Orlando Pires',     'Birigui - Setor Norte', -21.2508, -50.3756),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '4',  '910004', 'FAZENDA PALMITAL',      'Celina Duarte',     'Birigui - Setor Leste', -21.2751, -50.2989),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '5',  '910005', 'SITIO RECREIO',         'Matias Fonseca',    'Birigui - Setor Leste', -21.2967, -50.3052),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '6',  '910006', 'ESTANCIA SANTA CLARA',  'Rosana Mendes',     'Birigui - Setor Leste', -21.3124, -50.2915),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '7',  '910007', 'FAZENDA BOA VISTA',     'Ivo Cardoso',       'Birigui - Setor Sul',   -21.3302, -50.3311),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '8',  '910008', 'SITIO CAPAO BONITO',    'Neusa Prado',       'Birigui - Setor Sul',   -21.3421, -50.3507),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '9',  '910009', 'FAZENDA SANTA RITA',    'Gilberto Assis',    'Birigui - Setor Sul',   -21.3288, -50.3698),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '10', '910010', 'SITIO PAU DALHO',       'Vera Toledo',       'Birigui - Setor Oeste', -21.2976, -50.3889),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '11', '910011', 'FAZENDA CORREGO FUNDO', 'Ademir Lopes',      'Birigui - Setor Oeste', -21.2793, -50.4012),
  ('b10b0000-0000-4000-8000-000000000004'::uuid, '12', '910012', 'SITIO BELA VISTA',      'Marta Siqueira',    'Birigui - Setor Oeste', -21.3059, -50.4104),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '1',  '920001', 'FAZENDA SANTA FE',      'Otávio Brandão',    'Penápolis - Setor Norte', -21.3812, -50.0921),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '2',  '920002', 'SITIO AGUA LIMPA',      'Cleide Moraes',     'Penápolis - Setor Norte', -21.3745, -50.0603),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '3',  '920003', 'FAZENDA CACHOEIRA',     'Renato Faria',      'Penápolis - Setor Norte', -21.3920, -50.0388),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '4',  '920004', 'SITIO SAO JOSE',        'Albertina Reis',    'Penápolis - Setor Leste', -21.4105, -50.0298),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '5',  '920005', 'ESTANCIA RIO DOURADO',  'Hélio Batista',     'Penápolis - Setor Leste', -21.4337, -50.0412),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '6',  '920006', 'FAZENDA LAGOA SECA',    'Sueli Antunes',     'Penápolis - Setor Sul',   -21.4561, -50.0655),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '7',  '920007', 'SITIO SERRINHA',        'Valter Queiroz',    'Penápolis - Setor Sul',   -21.4628, -50.0897),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '8',  '920008', 'FAZENDA MONTE ALEGRE',  'Irene Coutinho',    'Penápolis - Setor Sul',   -21.4489, -50.1123),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '9',  '920009', 'SITIO RIBEIRAO CLARO',  'Durval Simões',     'Penápolis - Setor Oeste', -21.4250, -50.1290),
  ('b10b0000-0000-4000-8000-000000000005'::uuid, '10', '920010', 'FAZENDA ESPIGAO',       'Lourdes Viana',     'Penápolis - Setor Oeste', -21.4017, -50.1186)
) as t(u, n, fa, faz, prop, reg, lat, lon)
on conflict (usina_id, num_sede) do update set
  nome = excluded.nome, fa = excluded.fa, fazenda = excluded.fazenda,
  proprietario = excluded.proprietario, regiao = excluded.regiao, local = excluded.local;

-- Mais 60 sedes na Unidade Araçatuba (25 a 84), em volta da cidade -----------
insert into public.sedes (usina_id, num_sede, nome, fa, fazenda, proprietario, regiao, local)
select 'b10b0000-0000-4000-8000-000000000002', s.n::text, s.n || ' - ' || s.prop, (900000 + s.n)::text, s.faz, s.prop,
       'Araçatuba - Setor ' || (array['Norte', 'Nordeste', 'Leste', 'Sudeste', 'Sul', 'Sudoeste', 'Oeste', 'Noroeste'])[1 + (floor((s.ang + 22.5) / 45)::int % 8)],
       extensions.st_project(extensions.st_setsrid(extensions.st_makepoint(-50.4328, -21.2089), 4326)::extensions.geography, s.dist, radians(s.ang))
from (
  select n,
         (array['Adalberto', 'Benedito', 'Cândida', 'Dirceu', 'Edite', 'Firmino', 'Glória', 'Horácio', 'Iolanda', 'Jurandir',
                'Leonor', 'Moacir', 'Nair', 'Olavo', 'Palmira', 'Quintino', 'Rosalina', 'Sebastião', 'Terezinha', 'Ubirajara',
                'Valdete', 'Wanderley', 'Zilda', 'Arlindo', 'Brígida', 'Custódio', 'Dalila', 'Euclides', 'Francisca', 'Genésio'])[1 + floor(random() * 30)::int]
           || ' ' ||
         (array['Albuquerque', 'Bastos', 'Camargo', 'Dantas', 'Esteves', 'Figueira', 'Galvão', 'Holanda', 'Junqueira', 'Lacerda',
                'Macedo', 'Nogueira', 'Ornelas', 'Paiva', 'Quadros', 'Rezende', 'Sampaio', 'Tavares', 'Uchôa', 'Vasconcelos',
                'Xavier', 'Barreto', 'Correia', 'Damasceno', 'Fagundes', 'Guimarães', 'Leme', 'Moreira', 'Pinheiro', 'Siqueira'])[1 + floor(random() * 30)::int] as prop,
         (array['SITIO', 'FAZENDA', 'ESTANCIA', 'CHACARA'])[1 + floor(random() * 4)::int] || ' ' ||
         (array['SANTA LUZIA', 'SAO JOAO', 'BOM JARDIM', 'AGUA BRANCA', 'PEDRA AZUL', 'TRES IRMAOS', 'SANTO ANTONIO', 'BELA ALIANCA',
                'RIACHO DOCE', 'CAMPO ALEGRE', 'SERRA AZUL', 'NOVA ESPERANCA', 'PORTO SEGURO', 'BOA SORTE', 'PRIMAVERA', 'SAO PEDRO',
                'MONTE VERDE', 'LAGOA DOURADA', 'RECANTO FELIZ', 'TRES COQUEIROS', 'SANTA HELENA', 'PAU BRASIL', 'CORREGO RASO',
                'BARRA MANSA', 'SOL POENTE', 'ALTO ALEGRE', 'VARGEM GRANDE', 'SANTA MARIA', 'IPE AMARELO', 'BOM RETIRO'])[1 + floor(random() * 30)::int] as faz,
         random() * 360 as ang,
         7000 + random() * 17000 as dist
  from generate_series(25, 84) as n
) s
on conflict (usina_id, num_sede) do update set
  nome = excluded.nome, fa = excluded.fa, fazenda = excluded.fazenda,
  proprietario = excluded.proprietario, regiao = excluded.regiao, local = excluded.local;

-- Vistorias de exemplo ----------------------------------------------------------
delete from public.vistorias
where origem = 'importacao'
  and usina_id in ('b10b0000-0000-4000-8000-000000000002', 'b10b0000-0000-4000-8000-000000000004', 'b10b0000-0000-4000-8000-000000000005');

with perfil as (
  -- Por sede: há quantos dias foi a última visita (vazio = nunca) e se é um foco de mosca
  select s.id as sede_id, s.local,
         case when s.r < 0.10 then null
              when s.r < 0.66 then floor(random() * 7)::int
              when s.r < 0.86 then 7 + floor(random() * 9)::int
              else 16 + floor(random() * 20)::int end as ultimo_ha,
         random() < 0.12 as foco
  from (select id, local, random() as r from public.sedes
        where usina_id in ('b10b0000-0000-4000-8000-000000000002', 'b10b0000-0000-4000-8000-000000000004', 'b10b0000-0000-4000-8000-000000000005')) s
),
visitas as (
  -- Uma visita por semana para trás a partir da última, com folgas e faltas
  select p.sede_id, p.local, p.foco, g.n,
         (now() at time zone 'America/Sao_Paulo')::date - p.ultimo_ha - g.n * 7
           - case when g.n = 0 then 0 else floor(random() * 3)::int end as data,
         random() as falta
  from perfil p cross join generate_series(0, 10) as g(n)
  where p.ultimo_ha is not null
),
base as (
  select v.*, random() as rp, random() as rb, random() as rl, random() as ri, random() as rc,
         random() as ro, random() as rg, random() as rm, random() as rh, random() as rx
  from visitas v
  where v.data >= date '2026-10-20' and (v.n = 0 or v.falta > 0.12)
)
insert into public.vistorias (sede_id, data_vistoria, hora_vistoria, matricula, pressao, bandeiras,
                              larva_pupa, inseticida, possiveis_causadores, observacoes, local_gps, origem)
select b.sede_id, b.data,
       make_time(7 + floor(b.rh * 9)::int, floor(b.rx * 60)::int, 0),
       (array['1021', '1021', '1047', '1047', '2103'])[1 + floor(b.rm * 5)::int],
       p.pressao,
       case p.pressao when 'Baixa' then 5 + floor(b.rb * 21)::int
                      when 'Média' then 12 + floor(b.rb * 24)::int
                      else 25 + floor(b.rb * 36)::int end,
       case when (p.pressao = 'Alta' and b.rl < 0.6) or (p.pressao = 'Média' and b.rl < 0.15) or b.rl < 0.02
            then 'Presença' else 'Ausência' end,
       case when (p.pressao = 'Alta' and b.ri < 0.85) or (p.pressao = 'Média' and b.ri < 0.5) or b.ri < 0.22
            then 'Aplicado' else 'Não Aplicado' end,
       case when p.pressao = 'Baixa' then (case when b.rc < 0.88 then null when b.rc < 0.95 then 'Outro: Esterco bovino' else 'Vinhaça' end)
            when b.rc < 0.35 then 'Vinhaça'
            when b.rc < 0.55 then 'Torta'
            when b.rc < 0.70 then 'Outro: Esterco bovino'
            when b.rc < 0.80 then 'Outro: Cama de frango'
            else null end,
       case when b.ro < 0.06 then 'Moradores relatam aumento de moscas no fim da tarde.'
            when b.ro < 0.11 then 'Acúmulo de torta próximo ao curral.'
            when b.ro < 0.16 then 'Bandeiras repostas nesta visita.'
            when b.ro < 0.20 then 'Proprietário orientado sobre limpeza do esterco.'
            when b.ro < 0.24 then 'Bebedouro com vazamento formando lama.'
            when b.ro < 0.28 then 'Sem animais no curral nesta semana.'
            when b.ro < 0.31 then 'Aplicação de vinhaça na área vizinha.' end,
       -- GPS perto da sede; em ~8% das visitas, longe dela (gera o alerta de distância)
       extensions.st_project(b.local,
         case when b.rg < 0.08 then 600 + b.rg * 30000 else (b.rg - 0.08) * 160 end,
         radians(b.rx * 360)),
       'importacao'
from base b
cross join lateral (
  select case when b.foco then (case when b.rp < 0.35 then 'Baixa' when b.rp < 0.75 then 'Média' else 'Alta' end)
              else (case when b.rp < 0.85 then 'Baixa' when b.rp < 0.98 then 'Média' else 'Alta' end) end as pressao
) p;

-- Prazo especial em algumas sedes (sem pressão de mosca, sem animais etc.) ------
delete from public.prazos_sedes where solicitante = 'Gestor da Usina A (exemplo)';
insert into public.prazos_sedes (sede_id, dias, inicio, motivo, solicitante)
select s.id, t.dias, (now() at time zone 'America/Sao_Paulo')::date - t.ha, t.motivo, 'Gestor da Usina A (exemplo)'
from (values
  ('30', 45, 12, 'Sem pressão de mosca'),
  ('41', 30, 6,  'Sem animais na sede'),
  ('57', 60, 20, 'Área fora do raio de vinhaça'),
  ('66', 30, 3,  'Sem acesso à sede')
) as t(num, dias, ha, motivo)
join public.sedes s on s.usina_id = 'b10b0000-0000-4000-8000-000000000002' and s.num_sede = t.num;

-- Uma vistoria desconsiderada: a mais recente lançada longe da sede -------------
update public.vistorias
set desconsiderada_em = now(),
    desconsiderada_motivo = 'GPS a mais de 1 km da sede',
    desconsiderada_solicitante = 'Gestor da Usina A (exemplo)'
where id = (
  select id from public.vistorias
  where usina_id = 'b10b0000-0000-4000-8000-000000000002' and origem = 'importacao' and distancia_sede_m > 1000
  order by data_vistoria desc limit 1
);

commit;

-- Resumo por unidade
select c.nome as cliente, e.nome as usina, u.nome as unidade,
       (select count(*) from public.sedes s where s.usina_id = u.id) as sedes,
       (select count(*) from public.vistorias v where v.usina_id = u.id) as vistorias,
       (select count(*) from public.vw_status_sedes st where st.usina_id = u.id and st.status_cor = 'verde') as em_dia,
       (select count(*) from public.vw_status_sedes st where st.usina_id = u.id and st.status_cor = 'amarelo') as atencao,
       (select count(*) from public.vw_status_sedes st where st.usina_id = u.id and st.status_cor = 'vermelho') as atrasadas,
       (select count(*) from public.prazos_sedes pz where pz.usina_id = u.id) as com_prazo
from public.usinas u join public.empresas e on e.id = u.empresa_id
left join public.clientes c on c.id = e.cliente_id
order by c.nome, e.nome, u.nome;
