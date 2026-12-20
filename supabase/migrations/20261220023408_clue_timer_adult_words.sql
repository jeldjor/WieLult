alter table wl18.games add column clue_seconds integer not null default 60
  check (clue_seconds in (30, 45, 60, 90, 120));

alter table wl18.words add column adult_edition boolean not null default false,
  add constraint adult_edition_single_word check (not adult_edition or word ~ '^[[:alpha:]]+$');

-- Retain past words for played rounds and select only the curated deck for new rounds.
insert into wl18.words (word, hint, adult_edition) values
  ('afrodisiacum', 'Spanning', true),
  ('erotiek', 'Spanning', true),
  ('erogeen', 'Spanning', true),
  ('geilheid', 'Spanning', true),
  ('geil', 'Spanning', true),
  ('opwinding', 'Spanning', true),
  ('lust', 'Spanning', true),
  ('wellust', 'Spanning', true),
  ('lustgevoel', 'Spanning', true),
  ('wellusteling', 'Spanning', true),
  ('bedsport', 'Spanning', true),
  ('voorspel', 'Spanning', true),
  ('naspel', 'Spanning', true),
  ('seksfantasie', 'Spanning', true),
  ('lustobject', 'Spanning', true),
  ('losbandig', 'Spanning', true),
  ('losbandigheid', 'Spanning', true),
  ('wellustig', 'Spanning', true),
  ('seks', 'Ondeugend', true),
  ('vrijpartij', 'Ondeugend', true),
  ('neuken', 'Ondeugend', true),
  ('nummertje', 'Ondeugend', true),
  ('vluggertje', 'Ondeugend', true),
  ('geslachtsdaad', 'Ondeugend', true),
  ('geslachtsgemeenschap', 'Ondeugend', true),
  ('seksleven', 'Ondeugend', true),
  ('sekspartner', 'Ondeugend', true),
  ('seksavontuur', 'Ondeugend', true),
  ('seksdate', 'Ondeugend', true),
  ('sekscontact', 'Ondeugend', true),
  ('seksfeest', 'Ondeugend', true),
  ('seksclub', 'Ondeugend', true),
  ('seksspel', 'Ondeugend', true),
  ('seksspelletje', 'Ondeugend', true),
  ('groepsseks', 'Ondeugend', true),
  ('triootje', 'Ondeugend', true),
  ('orgie', 'Ondeugend', true),
  ('gangbang', 'Ondeugend', true),
  ('partnerruil', 'Ondeugend', true),
  ('swingersclub', 'Ondeugend', true),
  ('swinger', 'Ondeugend', true),
  ('swingers', 'Ondeugend', true),
  ('seksscène', 'Ondeugend', true),
  ('slaapkamergeheim', 'Ondeugend', true),
  ('masturbatie', 'Slaapkamer', true),
  ('masturberen', 'Slaapkamer', true),
  ('zelfbevrediging', 'Slaapkamer', true),
  ('orgasme', 'Slaapkamer', true),
  ('klaarkomen', 'Slaapkamer', true),
  ('genotspunt', 'Slaapkamer', true),
  ('piemel', 'Slaapkamer', true),
  ('penis', 'Slaapkamer', true),
  ('flamoes', 'Slaapkamer', true),
  ('vulva', 'Slaapkamer', true),
  ('vagina', 'Slaapkamer', true),
  ('clitoris', 'Slaapkamer', true),
  ('schaamlip', 'Slaapkamer', true),
  ('schaamlippen', 'Slaapkamer', true),
  ('schaamhaar', 'Slaapkamer', true),
  ('schaamstreek', 'Slaapkamer', true),
  ('schaamdeel', 'Slaapkamer', true),
  ('schaamdelen', 'Slaapkamer', true),
  ('balzak', 'Slaapkamer', true),
  ('tiet', 'Slaapkamer', true),
  ('tieten', 'Slaapkamer', true),
  ('tepel', 'Slaapkamer', true),
  ('tepels', 'Slaapkamer', true),
  ('tepelpiercing', 'Slaapkamer', true),
  ('borsten', 'Slaapkamer', true),
  ('erectie', 'Slaapkamer', true),
  ('stijfje', 'Slaapkamer', true),
  ('stijve', 'Slaapkamer', true),
  ('zaadlozing', 'Slaapkamer', true),
  ('ejaculatie', 'Slaapkamer', true),
  ('sperma', 'Slaapkamer', true),
  ('voorvocht', 'Slaapkamer', true),
  ('zaad', 'Slaapkamer', true),
  ('squirten', 'Slaapkamer', true),
  ('beffen', 'Slaapkamer', true),
  ('pijpen', 'Slaapkamer', true),
  ('vingeren', 'Slaapkamer', true),
  ('rimmen', 'Slaapkamer', true),
  ('tongzoenen', 'Slaapkamer', true),
  ('missionarishouding', 'Slaapkamer', true),
  ('hondjeshouding', 'Slaapkamer', true),
  ('condoom', 'Accessoires', true),
  ('glijmiddel', 'Accessoires', true),
  ('seksspeeltje', 'Accessoires', true),
  ('vibrator', 'Accessoires', true),
  ('dildo', 'Accessoires', true),
  ('buttplug', 'Accessoires', true),
  ('anaalplug', 'Accessoires', true),
  ('vibratorring', 'Accessoires', true),
  ('cockring', 'Accessoires', true),
  ('penisring', 'Accessoires', true),
  ('vaginaballetjes', 'Accessoires', true),
  ('geishaballetjes', 'Accessoires', true),
  ('opblaaspop', 'Accessoires', true),
  ('sekspop', 'Accessoires', true),
  ('seksschommel', 'Accessoires', true),
  ('seksstoel', 'Accessoires', true),
  ('voorbinddildo', 'Accessoires', true),
  ('masturbator', 'Accessoires', true),
  ('masturbatiehoes', 'Accessoires', true),
  ('tepelklem', 'Accessoires', true),
  ('tepelklemmen', 'Accessoires', true),
  ('bondagekoord', 'Accessoires', true),
  ('polsboeien', 'Accessoires', true),
  ('blinddoek', 'Accessoires', true),
  ('balgag', 'Accessoires', true),
  ('mondknevel', 'Accessoires', true),
  ('slagzweep', 'Accessoires', true),
  ('spankingplank', 'Accessoires', true),
  ('lingerie', 'Kleding', true),
  ('lingeriesetje', 'Kleding', true),
  ('jarretel', 'Kleding', true),
  ('jarretels', 'Kleding', true),
  ('kantenstring', 'Kleding', true),
  ('string', 'Kleding', true),
  ('kantenlingerie', 'Kleding', true),
  ('netkousen', 'Kleding', true),
  ('netpanty', 'Kleding', true),
  ('fetisjkleding', 'Kleding', true),
  ('corset', 'Kleding', true),
  ('korset', 'Kleding', true),
  ('peignoir', 'Kleding', true),
  ('bodykous', 'Kleding', true),
  ('tepeltape', 'Kleding', true),
  ('tepelstickers', 'Kleding', true),
  ('jarretelgordel', 'Kleding', true),
  ('striptease', 'Nachtleven', true),
  ('stripper', 'Nachtleven', true),
  ('stripclub', 'Nachtleven', true),
  ('striptent', 'Nachtleven', true),
  ('stripbar', 'Nachtleven', true),
  ('stripact', 'Nachtleven', true),
  ('stripshow', 'Nachtleven', true),
  ('strippaal', 'Nachtleven', true),
  ('paaldanseres', 'Nachtleven', true),
  ('lapdance', 'Nachtleven', true),
  ('privédans', 'Nachtleven', true),
  ('webcamseks', 'Nachtleven', true),
  ('telefoonseks', 'Nachtleven', true),
  ('sexting', 'Nachtleven', true),
  ('sekschat', 'Nachtleven', true),
  ('naaktfoto', 'Nachtleven', true),
  ('naaktselfie', 'Nachtleven', true),
  ('pikfoto', 'Nachtleven', true),
  ('dickpic', 'Nachtleven', true),
  ('naaktstrand', 'Nachtleven', true),
  ('naturisme', 'Nachtleven', true),
  ('nudisme', 'Nachtleven', true),
  ('nudist', 'Nachtleven', true),
  ('exhibitionisme', 'Nachtleven', true),
  ('voyeur', 'Nachtleven', true),
  ('voyeurisme', 'Nachtleven', true),
  ('porno', 'Nachtleven', true),
  ('pornofilms', 'Nachtleven', true),
  ('pornofilm', 'Nachtleven', true),
  ('pornoster', 'Nachtleven', true),
  ('softporno', 'Nachtleven', true),
  ('hardporno', 'Nachtleven', true),
  ('seksindustrie', 'Nachtleven', true),
  ('seksshop', 'Nachtleven', true),
  ('sekswinkel', 'Nachtleven', true),
  ('escortservice', 'Nachtleven', true),
  ('peepshow', 'Nachtleven', true),
  ('bondage', 'Rolspel', true),
  ('dominantie', 'Rolspel', true),
  ('dominatrix', 'Rolspel', true),
  ('fetisj', 'Rolspel', true),
  ('voetfetisj', 'Rolspel', true),
  ('schoenfetisj', 'Rolspel', true),
  ('leerfetisj', 'Rolspel', true),
  ('latexfetisj', 'Rolspel', true),
  ('aftercare', 'Rolspel', true),
  ('spanking', 'Rolspel', true),
  ('sadisme', 'Rolspel', true),
  ('masochisme', 'Rolspel', true),
  ('sadomasochisme', 'Rolspel', true),
  ('fetishfeest', 'Rolspel', true),
  ('fantasierol', 'Rolspel', true),
  ('vernederingsspel', 'Rolspel', true),
  ('onenightstand', 'Relaties', true),
  ('scharrelpartner', 'Relaties', true),
  ('fuckbuddy', 'Relaties', true),
  ('neukmaatje', 'Relaties', true),
  ('vreemdgaan', 'Relaties', true),
  ('overspel', 'Relaties', true),
  ('huwelijksnacht', 'Relaties', true),
  ('ontrouw', 'Relaties', true),
  ('vreemdganger', 'Relaties', true)
on conflict (word) do update set hint = excluded.hint, adult_edition = true;

create or replace function wl18.start_round(p_game uuid)
returns void language plpgsql set search_path = '' as $$
declare
  v_word text;
  v_hint text;
  v_impostor uuid;
  v_order uuid[];
begin
  if not exists (
    select 1 from wl18.words w where w.adult_edition and not exists (
      select 1 from wl18.used_words u where u.game_id = p_game and u.word = w.word
    )
  ) then
    delete from wl18.used_words where game_id = p_game;
  end if;
  select w.word, w.hint into strict v_word, v_hint
  from wl18.words w where w.adult_edition and not exists (
    select 1 from wl18.used_words u where u.game_id = p_game and u.word = w.word
  ) order by random() limit 1;
  insert into wl18.used_words values (p_game, v_word);
  select array_agg(id order by random()) into v_order from wl18.players where game_id = p_game;
  select id into strict v_impostor from wl18.players where game_id = p_game order by random() limit 1;
  update wl18.players set seen = false, first_vote = null, final_vote = null where game_id = p_game;
  update wl18.games set phase = 'reveal', round_no = round_no + 1, deadline = null,
    word = v_word, hint = v_hint, impostor = v_impostor, turns = v_order, turn_no = 1,
    defenders = '{}', defense_no = 1, guessed = null, exposed = null
  where id = p_game;
end;
$$;

create or replace function wl18.advance_timer(g wl18.games)
returns void language plpgsql set search_path = '' as $$
declare
  v_defenders uuid[];
begin
  case g.phase
    when 'clues' then
      update wl18.games set phase = 'preliminary', deadline = clock_timestamp() + interval '60 seconds'
      where id = g.id;
    when 'preliminary' then
      with tally as (
        select first_vote as suspect, count(*) as votes from wl18.players
        where game_id = g.id and first_vote is not null group by first_vote
      )
      select array_agg(t.suspect order by p.position) into v_defenders
      from tally t join wl18.players p on p.game_id = g.id and p.id = t.suspect
      where t.votes = (select max(votes) from tally);
      if v_defenders is null then
        update wl18.games set phase = 'final', deadline = clock_timestamp() + interval '5 seconds' where id = g.id;
      else
        update wl18.games set phase = 'defense', defenders = v_defenders, defense_no = 1,
          deadline = clock_timestamp() + interval '10 seconds' where id = g.id;
      end if;
    when 'defense' then
      if g.defense_no < cardinality(g.defenders) then
        update wl18.games set defense_no = defense_no + 1, deadline = clock_timestamp() + interval '10 seconds' where id = g.id;
      else
        update wl18.games set phase = 'final', deadline = clock_timestamp() + interval '5 seconds' where id = g.id;
      end if;
    when 'final' then
      update wl18.games set phase = 'results', deadline = null where id = g.id;
    when 'guess' then
      perform wl18.score_round(g, null);
    else null;
  end case;
end;
$$;

create or replace function wl18.play(p_action text, p_code text, p_data jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_name text := btrim(p_data->>'name');
  v_code text := upper(btrim(p_code));
  g wl18.games;
  me wl18.players;
  v_target uuid;
  v_players jsonb;
  v_private jsonb;
  v_votes jsonb;
  v_notice text;
  v_changed boolean := false;
begin
  if v_uid is null then raise exception 'Open het spel opnieuw om verder te gaan.'; end if;
  if p_action = 'create' then
    if not coalesce(p_data->'adult' = 'true'::jsonb, false) or coalesce(char_length(v_name), 0) not between 1 and 20 then
      raise exception 'Vul je naam in en bevestig dat je 18+ bent.';
    end if;
    loop
      v_code := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
      insert into wl18.games (code, host_id) values (v_code, v_uid)
      on conflict (code) do nothing returning * into g;
      exit when found;
    end loop;
    insert into wl18.players (game_id, id, position, name, ready) values (g.id, v_uid, 1, v_name, true);
  else
    select * into g from wl18.games where code = v_code;
    if not found then raise exception 'Deze kamercode is niet gevonden. Controleer de zes tekens.'; end if;
    if p_action <> 'join' and not exists (
      select 1 from wl18.players where game_id = g.id and id = v_uid
    ) then raise exception 'Je zit niet in deze kamer.'; end if;
    select * into g from wl18.games where id = g.id for update;
    if p_action = 'join' and not exists (
      select 1 from wl18.players where game_id = g.id and id = v_uid
    ) then
      if not coalesce(p_data->'adult' = 'true'::jsonb, false) or coalesce(char_length(v_name), 0) not between 1 and 20 then
        raise exception 'Vul je naam in en bevestig dat je 18+ bent.';
      end if;
      if g.phase <> 'lobby' then raise exception 'Dit spel is al begonnen. Vraag de host om een nieuwe kamer.'; end if;
      insert into wl18.players (game_id, id, position, name)
      select g.id, v_uid, coalesce(max(position), 0) + 1, v_name from wl18.players where game_id = g.id;
    end if;
    if g.deadline <= clock_timestamp() then
      perform wl18.advance_timer(g);
      select * into g from wl18.games where id = g.id;
      v_changed := true;
    end if;
    if p_action in ('snapshot', 'join') then
      null;
    elsif v_changed or g.phase is distinct from p_data->>'phase'
      or g.round_no::text is distinct from p_data->>'round' then
      v_notice := 'Deze stap is voorbij.';
    elsif p_action in ('settings', 'start', 'unmask', 'guess_start', 'next') and g.host_id <> v_uid then
      raise exception 'Alleen de host kan dit doen.';
    elsif p_action = 'ready' and g.phase = 'lobby' then
      update wl18.players set ready = coalesce(p_data->'ready' = 'true'::jsonb, false) where game_id = g.id and id = v_uid;
    elsif p_action = 'settings' and g.phase = 'lobby' then
      update wl18.games set
        goal = case when p_data->>'goal' in ('5','7','10','15') then (p_data->>'goal')::integer else goal end,
        passes = case when p_data->>'passes' in ('1','2','3') then (p_data->>'passes')::integer else passes end,
        clue_seconds = case when p_data->>'clueSeconds' in ('30','45','60','90','120')
          then (p_data->>'clueSeconds')::integer else clue_seconds end,
        hints = coalesce((p_data->>'hints')::boolean, hints)
      where id = g.id;
    elsif p_action = 'start' and g.phase = 'lobby' then
      if (select count(*) from wl18.players where game_id = g.id) < 3 then
        raise exception 'Voor een ronde heb je minstens drie spelers nodig.';
      end if;
      if exists (select 1 from wl18.players where game_id = g.id and not ready and id <> g.host_id) then
        raise exception 'Wacht tot de andere spelers klaar zijn.';
      end if;
      perform wl18.start_round(g.id);
    elsif p_action = 'seen' and g.phase = 'reveal' then
      update wl18.players set seen = true where game_id = g.id and id = v_uid;
      if not exists (select 1 from wl18.players where game_id = g.id and not seen) then
        update wl18.games set phase = 'clues',
          deadline = clock_timestamp() + make_interval(secs => g.clue_seconds)
        where id = g.id;
      end if;
    elsif p_action = 'turn' and g.phase = 'clues' then
      if g.turns[((g.turn_no - 1) % cardinality(g.turns)) + 1] = v_uid and g.turn_no::text = p_data->>'turn' then
        if g.turn_no = cardinality(g.turns) * g.passes then
          perform wl18.advance_timer(g);
        else
          update wl18.games set turn_no = turn_no + 1 where id = g.id;
        end if;
      end if;
    elsif p_action = 'vote' and g.phase in ('preliminary', 'final') then
      select id into v_target from wl18.players where game_id = g.id and id::text = p_data->>'target' and id <> v_uid;
      if not found then raise exception 'Kies een andere speler.'; end if;
      if g.phase = 'preliminary' then
        update wl18.players set first_vote = v_target where game_id = g.id and id = v_uid;
      else
        update wl18.players set final_vote = v_target where game_id = g.id and id = v_uid;
      end if;
    elsif p_action = 'unmask' and g.phase = 'results' then
      update wl18.games set phase = 'unmask' where id = g.id;
    elsif p_action = 'guess_start' and g.phase = 'unmask' then
      update wl18.games set phase = 'guess', deadline = clock_timestamp() + interval '20 seconds' where id = g.id;
    elsif p_action = 'guess' and g.phase = 'guess' and g.impostor = v_uid then
      if coalesce(char_length(btrim(p_data->>'guess')), 0) not between 1 and 80 then
        raise exception 'Vul één woord in.';
      end if;
      perform wl18.score_round(g, p_data->>'guess');
    elsif p_action = 'next' and g.phase = 'scores' then
      perform wl18.start_round(g.id);
    else
      raise exception 'Deze actie kan nu niet.';
    end if;
  end if;

  select * into g from wl18.games where id = g.id;
  select * into me from wl18.players where game_id = g.id and id = v_uid;
  select jsonb_agg(jsonb_build_object('id', p.id, 'name', p.name, 'ready', p.ready,
    'seen', p.seen, 'score', p.score) order by p.position)
  into v_players from wl18.players p where p.game_id = g.id;

  if g.phase = 'reveal' and not me.seen then
    v_private := jsonb_build_object('impostor', g.impostor = v_uid,
      'word', case when g.impostor <> v_uid then g.word end,
      'hint', case when g.hints then g.hint end);
  end if;

  if g.phase in ('results', 'unmask', 'guess', 'scores', 'finished') then
    select coalesce(jsonb_agg(jsonb_build_object('voter', p.id, 'target', coalesce(p.final_vote, p.first_vote))
      order by p.position) filter (where coalesce(p.final_vote, p.first_vote) is not null), '[]'::jsonb)
    into v_votes from wl18.players p where p.game_id = g.id;
  end if;

  return jsonb_build_object('code', g.code, 'hostId', g.host_id, 'myId', v_uid,
    'phase', g.phase, 'round', g.round_no, 'goal', g.goal, 'passes', g.passes, 'hints', g.hints,
    'clueSeconds', g.clue_seconds, 'deadline', g.deadline, 'serverTime', clock_timestamp(), 'players', v_players,
    'role', v_private, 'turn', g.turn_no, 'turns', g.turns,
    'defender', case when g.phase = 'defense' then g.defenders[g.defense_no] end,
    'defenseNumber', case when g.phase = 'defense' then g.defense_no end,
    'defenseCount', case when g.phase = 'defense' then cardinality(g.defenders) end,
    'myVote', case g.phase when 'preliminary' then me.first_vote when 'final' then coalesce(me.final_vote, me.first_vote) end,
    'votes', v_votes, 'notice', v_notice,
    'impostorId', case when g.phase in ('unmask','guess','scores','finished') then g.impostor end,
    'result', case when g.phase in ('scores','finished') then
      jsonb_build_object('word', g.word, 'guessed', g.guessed, 'exposed', g.exposed) end,
    'awards', case when g.phase = 'finished' then wl18.awards(g.id) end);
end;
$$;
