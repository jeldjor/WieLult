import React, { useEffect, useRef, useState } from "react";
import { QRCodeSVG } from "qrcode.react";
import { ArrowLeft, ArrowRight, BookOpen, Check, ChevronLeft, ChevronRight, Copy, QrCode, Settings2, Share2, Users } from "lucide-react";
import { supabase } from "./supabase";

const assets = import.meta.env.BASE_URL;
const invite = (new URLSearchParams(location.search).get("join") || "").toUpperCase();
const validCode = /^[A-Z0-9]{6}$/;
const roomKey = "wielult-active-room";
const clueTimes = [[30, "30 seconden"], [45, "45 seconden"], [60, "1 minuut"], [90, "1 minuut 30"], [120, "2 minuten"]];

const rules = [
  ["Geheime rollen", "Veeg de aubergine omhoog. Iedereen krijgt hetzelfde woord, behalve De Lul."],
  ["Aanwijzingen", "Geef om de beurt één aanwijzing hardop. Samen heb je standaard één minuut. De host kan de tijd aanpassen bij Regels."],
  ["Voorlopige stemming", "Kies op je telefoon wie je verdenkt. Je hebt één minuut en mag overleggen."],
  ["De Laatste Smoes", "De speler met de meeste stemmen krijgt tien seconden om zich te verdedigen. Bij gelijkspel zijn ze op volgorde aan de beurt. De rest is stil."],
  ["Definitieve stemming", "Vijf seconden, zonder overleg. Tik om je stem te wijzigen of te stemmen als je nog geen stem hebt. Je vorige stem blijft anders staan."],
  ["Ontmaskering", "Na de definitieve stemmen onthult de host De Lul. Die krijgt daarna twintig seconden om het geheime woord te raden."],
  ["Punten en prijzen", "Bij een juiste meerderheid krijgt iedere gewone speler met een goede stem één punt. De Lul krijgt één punt als de meerderheid hem mist en twee voor het juiste woord. Aan het einde worden de prijzen uitgereikt."],
];

const awardTitles = [
  ["De Gouden Lul", "Winnaar van het spel"],
  ["Meesterlul", "Meeste punten als De Lul"],
  ["Lulfluisteraar", "Meeste goede stemmen"],
  ["Gladde Lul", "Vaakst aan de meerderheid ontsnapt"],
  ["Ongelul", "Meeste onterechte stemmen gekregen"],
  ["Slimme Lul", "Meeste geheime woorden geraden"],
  ["Prutslul", "Laagste score"],
  ["Smoesjeskoning", "Meeste stemmen afgeschud na een smoes"],
];

async function play(action, code = "", payload = {}) {
  const { data, error } = await supabase.rpc("wl18_play", { p_action: action, p_code: code, p_data: payload });
  if (error) throw error;
  return { ...data, receivedAt: Date.now() };
}

async function ensureSession() {
  const { data } = await supabase.auth.getSession();
  if (data.session) return;
  const { error } = await supabase.auth.signInAnonymously();
  if (error) throw error;
}

function readValue(storage, key, fallback = "") {
  try { return storage.getItem(key) || fallback; } catch { return fallback; }
}

function writeValue(storage, key, value) {
  try {
    if (value) storage.setItem(key, value);
    else storage.removeItem(key);
  } catch {
    // The game remains playable when browser storage is disabled.
  }
}

function useRoom() {
  const [game, setGame] = useState(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [clock, setClock] = useState(Date.now);
  const request = useRef(false);
  const generation = useRef(0);
  const deadlineReached = useRef("");

  const code = game?.code;
  const phase = game?.phase;
  const deadline = game?.deadline;
  const localDeadline = deadline
    ? game.receivedAt + Date.parse(deadline) - Date.parse(game.serverTime)
    : null;

  function accept(result) {
    setClock(Date.now());
    setGame(result);
    setError(result.notice || "");
  }

  async function act(action, payload = {}, joinCode = code) {
    if (request.current === "action") return;
    request.current = "action";
    const version = ++generation.current;
    setError("");
    setBusy(true);
    try {
      if (action === "create" || action === "join") await ensureSession();
      const result = await play(action, joinCode, { phase, round: game?.round, ...payload });
      if (generation.current !== version) return;
      accept(result);
      writeValue(sessionStorage, roomKey, result.code);
      return result;
    } catch (problem) {
      if (generation.current === version) setError(problem.message || "Verbinding kwijt. Probeer opnieuw.");
    } finally {
      if (generation.current === version) {
        request.current = false;
        setBusy(false);
      }
    }
  }

  function leave() {
    generation.current += 1;
    request.current = false;
    writeValue(sessionStorage, roomKey, "");
    setGame(null);
    setError("");
    setBusy(false);
  }

  useEffect(() => {
    const saved = readValue(sessionStorage, roomKey);
    if (!saved || (validCode.test(invite) && invite !== saved)) return;
    let active = true;
    const version = generation.current;
    supabase.auth.getSession().then(async ({ data }) => {
      if (!data.session || !active) return;
      try {
        const resumed = await play("snapshot", saved);
        if (active && generation.current === version) accept(resumed);
      } catch {
        if (active && generation.current === version) writeValue(sessionStorage, roomKey, "");
      }
    });
    return () => { active = false; };
  }, []);

  useEffect(() => {
    if (!code) return;
    let active = true;
    async function refresh() {
      if (request.current) return;
      request.current = "poll";
      const version = generation.current;
      try {
        const result = await play("snapshot", code);
        if (active && generation.current === version) accept(result);
      } catch {
        if (active && generation.current === version) setError("Verbinding weg. We proberen opnieuw.");
      } finally {
        if (generation.current === version && request.current === "poll") request.current = false;
      }
    }
    const interval = setInterval(refresh, deadline ? 500 : 950);
    document.addEventListener("visibilitychange", refresh);
    return () => {
      active = false;
      clearInterval(interval);
      document.removeEventListener("visibilitychange", refresh);
    };
  }, [code, phase, deadline]);

  useEffect(() => {
    if (!localDeadline) return;
    const interval = setInterval(() => setClock(Date.now()), 100);
    return () => clearInterval(interval);
  }, [Boolean(localDeadline)]);

  useEffect(() => {
    if (!localDeadline || clock < localDeadline || deadlineReached.current === deadline || request.current) return;
    deadlineReached.current = deadline;
    void act("snapshot");
  }, [clock, localDeadline, deadline]);

  return {
    game, act, leave, error, busy,
    seconds: localDeadline ? Math.max(0, Math.ceil((localDeadline - clock) / 1000)) : null,
  };
}

function Action({ children, secondary = false, ...props }) {
  return <button className={secondary ? "button secondary" : "button primary"} {...props}>{children}</button>;
}

function Mascot({ className = "" }) {
  return <img className={`mascot ${className}`} src={`${assets}wielult-mascot.webp`} alt="Ondeugend auberginepoppetje met zonnebril" draggable="false" />;
}

function Pages({ items, render, size = 6, className = "" }) {
  const [page, setPage] = useState(0);
  const last = Math.max(0, Math.ceil(items.length / size) - 1);
  const start = Math.min(page, last);
  return <div className={`pages ${className}`}>
    <div className="page-items">{items.slice(start * size, (start + 1) * size).map(render)}</div>
    {last > 0 && <div className="pagination">
      <button aria-label="Vorige pagina" disabled={start === 0} onClick={() => setPage(start - 1)}><ChevronLeft size={18}/></button>
      <span>{start + 1} / {last + 1}</span>
      <button aria-label="Volgende pagina" disabled={start === last} onClick={() => setPage(start + 1)}><ChevronRight size={18}/></button>
    </div>}
  </div>;
}

function Timer({ seconds, duration }) {
  return <div className="timer" aria-label="Resterende tijd">
    <strong>{seconds}<span>s</span></strong>
    <div className="timer-track"><div style={{ width: `${100 * seconds / duration}%` }} /></div>
  </div>;
}

function RoleCard({ role, seen, onSeen, busy }) {
  const [distance, setDistance] = useState(0);
  const [toggled, setToggled] = useState(false);
  const [opened, setOpened] = useState(false);
  const start = useRef(null);

  function slide(event) {
    if (start.current === null) return;
    const next = Math.max(0, Math.min(1, (start.current - event.clientY) / 76));
    setDistance(next);
    if (next >= .8) setOpened(true);
  }

  function hide() {
    start.current = null;
    setDistance(0);
  }

  if (seen) return <div className="waiting"><Check size={30}/><strong>Jouw geheim is veilig.</strong><p>Wacht tot iedereen zijn rol heeft bekeken.</p></div>;

  const shown = toggled || distance >= .8;
  return <>
    <div className="role-card" onPointerDown={(event) => {
      start.current = event.clientY;
      event.currentTarget.setPointerCapture(event.pointerId);
    }} onPointerMove={slide} onPointerUp={hide} onPointerCancel={hide} onLostPointerCapture={hide} onContextMenu={(event) => event.preventDefault()}>
      {shown && <div className="secret">
        <span>{role?.impostor ? "JOUW ROL" : "JOUW WOORD"}</span>
        <strong>{role?.impostor ? "DE LUL" : role?.word}</strong>
        {role?.hint && <p>Hint · {role.hint}</p>}
      </div>}
      <div className="peel" aria-hidden="true" style={{ transform: `translateY(-${toggled ? 115 : distance * 100}%)` }}>
        <Mascot />
        <span>↑ Veeg omhoog</span>
      </div>
    </div>
    <button className="text-button" onClick={() => { setToggled(!toggled); setOpened(true); }}>
      {toggled ? "Verberg mijn rol" : "Tik om mijn rol te zien"}
    </button>
    <Action disabled={busy || !opened} onClick={onSeen}>Ik heb het gezien <Check size={18}/></Action>
  </>;
}

function Lobby({ game, busy, act }) {
  const [view, setView] = useState("players");
  const [message, setMessage] = useState("");
  const host = game.myId === game.hostId;
  const ready = game.players.find((player) => player.id === game.myId)?.ready;
  const readyCount = game.players.filter((player) => player.ready).length;
  const canStart = game.players.length >= 3 && game.players.every((player) => player.ready || player.id === game.hostId);
  const inviteUrl = new URL(assets, location.origin);
  inviteUrl.searchParams.set("join", game.code);

  async function copy(value) {
    try {
      await navigator.clipboard.writeText(value);
      setMessage("Gekopieerd ✓");
    } catch {
      setMessage(`Kamercode ${game.code}`);
    }
  }

  async function share() {
    if (navigator.share) {
      try {
        await navigator.share({ title: "Speel WieLult 18+", url: inviteUrl.href });
        return;
      } catch (problem) {
        if (problem.name === "AbortError") return;
      }
    }
    await copy(inviteUrl.href);
  }

  return <>
    <div className="heading"><span className="eyebrow">JOUW SPELKAMER</span><h2>{view === "settings" ? "Spelinstellingen" : "Wie schuift er aan?"}</h2></div>
    <div className="lobby-tabs" aria-label="Kamerweergave">
      <button aria-pressed={view === "players"} onClick={() => setView("players")}><Users size={17}/> Spelers</button>
      <button aria-pressed={view === "invite"} onClick={() => setView("invite")}><QrCode size={17}/> QR-code</button>
      <button aria-pressed={view === "settings"} onClick={() => setView("settings")}><Settings2 size={17}/> Regels</button>
    </div>
    {view === "invite" ? <div className="invite">
      <QRCodeSVG value={inviteUrl.href} size={160} marginSize={2} aria-label="Scan de QR-code om mee te spelen" />
      <button className="text-button code" onClick={() => copy(game.code)}>{game.code} <Copy size={16}/></button>
      <Action secondary onClick={share}>Deel uitnodiging <Share2 size={17}/></Action>
      {message && <small role="status">{message}</small>}
    </div> : view === "settings" ? <div className="settings">
      <label>Punten om te winnen<select disabled={!host || busy} value={game.goal} onChange={(event) => act("settings", { goal: Number(event.target.value) })}>
        {[5, 7, 10, 15].map((goal) => <option key={goal} value={goal}>{goal} punten</option>)}
      </select></label>
      <label>Aanwijzingen per speler<select disabled={!host || busy} value={game.passes} onChange={(event) => act("settings", { passes: Number(event.target.value) })}>
        {[1, 2, 3].map((passes) => <option key={passes} value={passes}>{passes}</option>)}
      </select></label>
      <label>Tijd voor alle aanwijzingen<select disabled={!host || busy} value={game.clueSeconds ?? 60} onChange={(event) => act("settings", { clueSeconds: Number(event.target.value) })}>
        {clueTimes.map(([duration, label]) => <option key={duration} value={duration}>{label}</option>)}
      </select></label>
      <label className="check"><input type="checkbox" disabled={!host || busy} checked={game.hints} onChange={(event) => act("settings", { hints: event.target.checked })}/> Gedeelde hint tonen</label>
    </div> : <>
      <button className="code" onClick={() => copy(game.code)} aria-label="Kopieer kamercode">{game.code} <Copy size={16}/></button>
      <p className="lobby-status">{message || `${readyCount}/${game.players.length} klaar · minimaal 3 spelers`}</p>
      <Pages items={game.players} size={5} render={(player) => <div key={player.id} className="row"><strong>{player.name}</strong><small>{player.id === game.hostId ? "Host" : player.ready ? "Klaar ✓" : "Wacht"}</small></div>}/>
      {host
        ? <Action onClick={() => act("start")} disabled={!canStart || busy}>Start de ronde <ArrowRight size={18}/></Action>
        : <Action onClick={() => act("ready", { ready: !ready })} disabled={busy}>{ready ? "Klaar ✓ · wijzigen" : "Ik ben klaar"} <Check size={18}/></Action>}
      <p className="lobby-status">{host ? canStart ? "Iedereen is klaar." : "Nodig je vrienden uit en wacht tot ze klaar zijn." : "De host start de ronde zodra iedereen klaar is."}</p>
    </>}
  </>;
}

function Round({ game, seconds, busy, act, leave }) {
  const host = game.hostId === game.myId;
  const name = (id) => game.players.find((player) => player.id === id)?.name || "Speler";
  const [guess, setGuess] = useState("");
  const [tab, setTab] = useState("scores");
  const totalTurns = game.turns.length * game.passes;
  const activePlayer = game.turns[(game.turn - 1) % game.turns.length];
  const myTurn = activePlayer === game.myId;
  const finalVote = game.phase === "final";
  const sortedScores = [...game.players].sort((a, b) => b.score - a.score);

  switch (game.phase) {
    case "reveal":
      return <>
        <div className="heading"><span className="eyebrow">RONDE {game.round}</span><h2>Jouw geheime rol</h2><p>Kijk zelf. De rest kijkt weg.</p></div>
        <RoleCard role={game.role} seen={!game.role} busy={busy} onSeen={() => act("seen")}/>
        <p>{game.players.filter((player) => player.seen).length}/{game.players.length} hebben gekeken</p>
      </>;
    case "clues":
      return <>
        <div className="heading"><span className="eyebrow">RONDE {game.round} · AANWIJZINGEN</span><h2>Wie lult zich eruit?</h2><p>Geef één aanwijzing hardop als je aan de beurt bent.</p></div>
        {seconds !== null && <Timer seconds={seconds} duration={game.clueSeconds ?? 60}/>}
        <div className="focus"><span>NU AAN DE BEURT</span><strong>{myTurn ? "Jij!" : name(activePlayer)}</strong><small>Beurt {game.turn} van {totalTurns}</small></div>
        <Action disabled={busy || !myTurn || seconds === 0} onClick={() => act("turn", { turn: game.turn })}>{myTurn ? "Aanwijzing gegeven" : "Wacht op je beurt"} <Check size={18}/></Action>
      </>;
    case "preliminary":
    case "final": {
      const suspects = game.players.filter((player) => player.id !== game.myId);
      const vote = (id) => act("vote", { target: id });
      return <>
        <div className="heading"><span className="eyebrow">{finalVote ? "DEFINITIEVE STEMMING" : "VOORLOPIGE STEMMING"}</span>
          <h2>{finalVote ? "Stem in stilte" : "Wie is De Lul?"}</h2>
          <p>{finalVote ? "Tik om je stem te wijzigen. Anders blijft je eerste stem staan." : "Kies een verdachte. Je mag hardop overleggen."}</p>
        </div>
        <Timer seconds={seconds} duration={finalVote ? 5 : 60}/>
        <Pages items={suspects} size={8} className="suspects" render={(player) =>
          <button type="button" className="suspect" key={player.id} aria-pressed={game.myVote === player.id}
            disabled={busy || seconds === 0} onClick={() => vote(player.id)}>
            {game.myVote === player.id && <Check size={16} aria-hidden="true"/>}<span>{player.name}</span>
          </button>
        }/>
        <p role="status">{game.myVote ? `Jouw stem · ${name(game.myVote)}` : "Tik op een naam om te stemmen."}</p>
      </>;
    }
    case "defense":
      return <>
        <div className="heading"><span className="eyebrow">VERDEDIGING {game.defenseNumber}/{game.defenseCount}</span><h2>De Laatste Smoes</h2></div>
        <Timer seconds={seconds} duration={10}/>
        <div className="focus"><span>HEEFT HET WOORD</span><strong>{game.defender === game.myId ? "Jij!" : name(game.defender)}</strong></div>
        <p>{game.defender === game.myId ? "Tien seconden. Praat je hier maar uit." : "Luister. De rest houdt zich stil."}</p>
      </>;
    case "results":
      return <>
        <div className="heading"><span className="eyebrow">DEFINITIEVE STEMMEN</span><h2>Wie stemde op wie?</h2></div>
        {game.votes.length
          ? <Pages items={game.votes} size={6} render={(vote) => <div className="row ballot" key={vote.voter}><span>{name(vote.voter)}</span><ArrowRight size={15}/><strong>{name(vote.target)}</strong></div>}/>
          : <p>Er zijn geen stemmen uitgebracht.</p>}
        {host ? <Action disabled={busy} onClick={() => act("unmask")}>Ontmasker De Lul <ArrowRight size={18}/></Action> : <p>De host onthult zo De Lul.</p>}
      </>;
    case "unmask":
      return <>
        <div className="heading"><span className="eyebrow">ONTMASKERING</span><h2>De Lul is…</h2></div>
        <Mascot className="reveal-mascot" />
        <div className="focus"><strong>{name(game.impostorId)}</strong></div>
        {host ? <Action disabled={busy} onClick={() => act("guess_start")}>Start de 20 seconden <ArrowRight size={18}/></Action> : <p>De host start de laatste kans.</p>}
      </>;
    case "guess":
      return <>
        <div className="heading"><span className="eyebrow">LAATSTE KANS</span><h2>Raad het woord</h2><p>Het juiste woord levert twee punten op.</p></div>
        <Timer seconds={seconds} duration={20}/>
        {game.myId === game.impostorId
          ? <form onSubmit={(event) => { event.preventDefault(); if (guess.trim() && seconds > 0) act("guess", { guess }); }}>
            <label>Jouw gok<input value={guess} onChange={(event) => setGuess(event.target.value)} placeholder="Eén woord" maxLength={80} autoComplete="off" autoCorrect="off" spellCheck={false}/></label>
            <Action disabled={busy || !guess.trim() || seconds === 0}>Verstuur mijn gok <Check size={18}/></Action>
          </form>
          : <div className="focus"><strong>{name(game.impostorId)}</strong><small>Is aan het raden…</small></div>}
      </>;
    case "scores":
    case "finished": {
      const finished = game.phase === "finished";
      const awards = awardTitles.flatMap(([title, description], index) => {
        const names = game.awards?.[index + 1];
        return names ? [{ title, description, names }] : [];
      });
      return <>
        <div className="heading"><span className="eyebrow">{finished ? "EINDE SPEL" : `RONDE ${game.round} AFGEROND`}</span><h2>{finished ? "De Gouden Lul" : "De punten zijn binnen"}</h2></div>
        {finished
          ? <div className="lobby-tabs"><button aria-pressed={tab === "scores"} onClick={() => setTab("scores")}>Punten</button><button aria-pressed={tab === "awards"} onClick={() => setTab("awards")}>Prijzen</button></div>
          : <div className="focus result"><span>HET GEHEIME WOORD</span><strong>{game.result?.word}</strong><small>{game.result?.guessed ? "De Lul raadde het woord." : "De Lul miste het woord."} {game.result?.exposed ? "De meerderheid had De Lul door." : "De Lul kwam ermee weg."}</small></div>}
        {finished && tab === "awards"
          ? <Pages key="awards" items={awards} size={3} render={(award) => <div key={award.title} className="row award"><div><strong>{award.title}</strong><small>{award.description}</small></div><b>{award.names.join(", ")}</b></div>}/>
          : <Pages key="scores" items={sortedScores} size={finished ? 7 : 4} render={(player) => <div key={player.id} className="row"><span>{player.name}</span><strong>{player.score} pt</strong></div>}/>}
        {finished
          ? <Action onClick={leave}>Nieuw spel <ArrowRight size={18}/></Action>
          : host
            ? <Action disabled={busy} onClick={() => act("next")}>Volgende ronde <ArrowRight size={18}/></Action>
            : <p>De host start de volgende ronde.</p>}
      </>;
    }
    default:
      return null;
  }
}

export default function App() {
  const { game, act, leave, error, busy, seconds } = useRoom();
  const invited = validCode.test(invite);
  const [screen, setScreen] = useState(invited ? "join" : "home");
  const [code, setCode] = useState(invited ? invite : "");
  const [name, setName] = useState(() => readValue(localStorage, "wl-name"));
  const [adult, setAdult] = useState(false);
  const [rule, setRule] = useState(0);

  function home() {
    leave();
    setScreen("home");
  }

  function enter(event) {
    event.preventDefault();
    if (!name.trim() || !adult || busy || (screen === "join" && !validCode.test(code))) return;
    writeValue(localStorage, "wl-name", name.trim());
    void act(screen, { name: name.trim(), adult }, screen === "join" ? code : "");
  }

  return <main className={`shell ${!game && screen === "home" ? "landing" : ""}`}>
    <header>
      {game || screen !== "home"
        ? <button className="icon-button" onClick={home} aria-label="Naar startscherm"><ArrowLeft size={21}/></button>
        : <span aria-hidden="true"/>}
      <span className="wordmark">Wie<span>Lult</span></span>
      <span className="age">18+</span>
    </header>
    <section className={`panel ${!game && screen === "home" ? "home" : ""} ${game ? `phase-${game.phase}` : ""}`}>
      {game
        ? game.phase === "lobby"
          ? <Lobby game={game} busy={busy} act={act}/>
          : <Round key={`${game.round}-${game.phase}`} game={game} seconds={seconds} busy={busy} act={act} leave={home}/>
        : screen === "home"
          ? <>
            <img className="cover" src={`${assets}wielult-cover.webp`} alt="WieLult 18+. Het imposter spel voor volwassenen."/>
            <div className="home-actions">
              <Action onClick={() => setScreen("create")}>Maak een kamer <ArrowRight size={19}/></Action>
              <Action secondary onClick={() => setScreen("join")}>Doe mee met een code</Action>
              <button className="text-button" onClick={() => { setRule(0); setScreen("rules"); }}><BookOpen size={16}/> Spelregels</button>
            </div>
          </>
          : screen === "rules"
            ? <>
              <div className="heading"><span className="eyebrow">SPELREGELS · {rule + 1}/{rules.length}</span><h2>{rules[rule][0]}</h2><p>{rules[rule][1]}</p></div>
              <div className="rule-navigation">
                <Action secondary disabled={rule === 0} onClick={() => setRule(rule - 1)}><ChevronLeft size={17}/> Vorige</Action>
                <Action onClick={() => rule === rules.length - 1 ? home() : setRule(rule + 1)}>{rule === rules.length - 1 ? "Begrepen" : "Volgende"} <ChevronRight size={17}/></Action>
              </div>
            </>
            : <form onSubmit={enter}>
              <div className="heading"><h2>{screen === "create" ? "Maak een kamer" : "Schuif aan"}</h2><p>Het imposter spel voor volwassenen.</p></div>
              <label>Jouw naam<input value={name} onChange={(event) => setName(event.target.value)} maxLength={20} autoComplete="nickname" placeholder="Bijv. Joey" required/></label>
              {screen === "join" && <label>Kamercode<input value={code} onChange={(event) => setCode(event.target.value.toUpperCase().replace(/[^A-Z0-9]/g, ""))} maxLength={6} autoCapitalize="characters" autoComplete="off" placeholder="A3K9XZ" required/></label>}
              <label className="check"><input type="checkbox" checked={adult} onChange={(event) => setAdult(event.target.checked)} required/> Ik ben 18 jaar of ouder</label>
              <Action disabled={busy || !adult || !name.trim() || (screen === "join" && !validCode.test(code))}>
                {busy ? "Verbinden…" : screen === "create" ? "Maak kamer aan" : "Doe mee"} <ArrowRight size={18}/>
              </Action>
            </form>}
      {error && <p className="error" role="alert">{error}</p>}
    </section>
  </main>;
}
