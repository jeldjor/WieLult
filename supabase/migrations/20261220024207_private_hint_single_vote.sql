create or replace function wl18.advance_timer(g wl18.games)
returns void language plpgsql set search_path = '' as $$
begin
  case g.phase
    when 'clues' then
      update wl18.games set phase = 'preliminary', deadline = clock_timestamp() + interval '60 seconds'
      where id = g.id;
    when 'preliminary' then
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
          then (p_data->>'clueSeconds')::integer else clue_seconds end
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
    elsif p_action = 'vote' and g.phase = 'preliminary' then
      select id into v_target from wl18.players where game_id = g.id and id::text = p_data->>'target' and id <> v_uid;
      if not found then raise exception 'Kies een andere speler.'; end if;
      update wl18.players set first_vote = v_target where game_id = g.id and id = v_uid;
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
      'hint', case when g.impostor = v_uid then g.hint end);
  end if;

  if g.phase in ('results', 'unmask', 'guess', 'scores', 'finished') then
    select coalesce(jsonb_agg(jsonb_build_object('voter', p.id, 'target', coalesce(p.final_vote, p.first_vote))
      order by p.position) filter (where coalesce(p.final_vote, p.first_vote) is not null), '[]'::jsonb)
    into v_votes from wl18.players p where p.game_id = g.id;
  end if;

  return jsonb_build_object('code', g.code, 'hostId', g.host_id, 'myId', v_uid,
    'phase', g.phase, 'round', g.round_no, 'goal', g.goal, 'passes', g.passes,
    'clueSeconds', g.clue_seconds, 'deadline', g.deadline, 'serverTime', clock_timestamp(), 'players', v_players,
    'role', v_private, 'turn', g.turn_no, 'turns', g.turns,
    'myVote', case when g.phase = 'preliminary' then me.first_vote end,
    'votes', v_votes, 'notice', v_notice,
    'impostorId', case when g.phase in ('unmask','guess','scores','finished') then g.impostor end,
    'result', case when g.phase in ('scores','finished') then
      jsonb_build_object('word', g.word, 'guessed', g.guessed, 'exposed', g.exposed) end,
    'awards', case when g.phase = 'finished' then wl18.awards(g.id) - '8' end);
end;
$$;

-- Finish any removed voting steps using the ballots already cast.
update wl18.games
set phase = 'results', deadline = null
where phase in ('defense', 'final');
