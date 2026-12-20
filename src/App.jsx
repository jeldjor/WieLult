import React, { useEffect, useRef, useState, useSyncExternalStore } from "react";
import { QRCodeSVG } from "qrcode.react";
import { ArrowLeft, ArrowRight, BookOpen, Check, ChevronLeft, ChevronRight, ChevronsUp, CircleHelp, Copy, Fingerprint, Flame, LockKeyhole, Mic, Plus, QrCode, ScanFace, Settings2, Share2, Sparkles, Timer as TimerIcon, Trophy, Users, Vote } from "lucide-react";
import { supabase } from "./supabase";

const assets = import.meta.env.BASE_URL;
const invite = (new URLSearchParams(location.search).get("join") || "").toUpperCase();
const validCode = /^[A-Z0-9]{6}$/;
const roomKey = "wielult-active-room";
const shortLandscape = matchMedia("(orientation: landscape) and (max-height: 360px)");
const readShortLandscape = () => shortLandscape.matches;
function watchShortLandscape(update) {
  shortLandscape.addEventListener("change", update);
  return () => shortLandscape.removeEventListener("change", update);
}

const rules = [
  ["Geheime rollen", "Veeg de aubergine omhoog. De Lul krijgt een hint. Alle andere spelers krijgen het geheime woord."],
  ["Aanwijzingen", "Geef om de beurt één aanwijzing hardop. Samen heb je standaard één minuut. De host kan de tijd aanpassen bij Regels."],
  ["Stemmen", "Je hebt één minuut om te overleggen en op je telefoon te stemmen. Je kunt je stem wijzigen tot de tijd om is."],
  ["Ontmaskering", "Na de stemming zie je wie op wie stemde. De host onthult De Lul, die twintig seconden krijgt om het geheime woord te raden."],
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
];
const ruleIcons = [LockKeyhole, Mic, Vote, ScanFace, Trophy];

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

function Mascot({ className = "", cards = false, decorative = false }) {
  const image = cards ? "wielult-mascot-cards.webp" : "wielult-mascot.webp";
  return <img className={`mascot ${className}`} src={assets + image} alt={decorative ? "" : "Ondeugend auberginepoppetje met zonnebril"} draggable="false" />;
}

function StageHeading({ icon: Icon, label, title, children, art = false }) {
  return <div className={`heading stage-heading${art ? " has-art" : ""}`}>
    <div className="stage-symbol" aria-hidden="true"><Icon size={24} strokeWidth={2}/></div>
    <div className="stage-copy">
      {label && <span className="eyebrow">{label}</span>}
      <h2>{title}</h2>
      {children && <p>{children}</p>}
    </div>
    {art && <Mascot className="heading-mascot" cards decorative/>}
  </div>;
}

function Pages({ items, render, size = 6, compactSize = size, className = "" }) {
  const [page, setPage] = useState(0);
  const compact = useSyncExternalStore(watchShortLandscape, readShortLandscape);
  const pageSize = compact ? compactSize : size;
  const last = Math.max(0, Math.ceil(items.length / pageSize) - 1);
  const start = Math.min(page, last);
  return <div className={`pages ${className}`}>
    <div className="page-items">{items.slice(start * pageSize, (start + 1) * pageSize).map(render)}</div>
    {last > 0 && <div className="pagination">
      <button aria-label="Vorige pagina" disabled={start === 0} onClick={() => setPage(start - 1)}><ChevronLeft size={18}/></button>
      <span>{start + 1} / {last + 1}</span>
      <button aria-label="Volgende pagina" disabled={start === last} onClick={() => setPage(start + 1)}><ChevronRight size={18}/></button>
    </div>}
  </div>;
}

function Timer({ seconds, duration }) {
  return <div className={`timer${seconds <= 5 ? " timer-ending" : ""}`} aria-label="Resterende tijd">
    <TimerIcon size={21} aria-hidden="true"/>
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

  if (seen) return <div className="waiting"><LockKeyhole size={27} aria-hidden="true"/><strong>Mondje dicht.</strong><p>Wacht tot iedereen zijn rol heeft bekeken.</p></div>;

  const shown = toggled || distance >= .8;
  return <>
    <div className="role-card" onPointerDown={(event) => {
      start.current = event.clientY;
      event.currentTarget.setPointerCapture(event.pointerId);
    }} onPointerMove={slide} onPointerUp={hide} onPointerCancel={hide} onLostPointerCapture={hide} onContextMenu={(event) => event.preventDefault()}>
      {shown && <div className={`secret${role?.impostor ? " secret-impostor" : ""}`}>
        <Fingerprint className="secret-mark" size={76} aria-hidden="true"/>
        <span>{role?.impostor ? "JOUW ROL" : "JOUW WOORD"}</span>
        <strong>{role?.impostor ? "DE LUL" : role?.word}</strong>
        {role?.impostor && role.hint && <p>Hint · {role.hint}</p>}
      </div>}
      <div className="peel" aria-hidden="true" style={{ transform: `translateY(-${toggled ? 115 : distance * 100}%)` }}>
        <Mascot cards />
        <span><ChevronsUp size={19}/> Veeg omhoog</span>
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
  const [clueTimeDraft, setClueTimeDraft] = useState(null);
  const host = game.myId === game.hostId;
  const savedClueTime = game.clueSeconds ?? 60;
  const clueTime = Number(clueTimeDraft ?? savedClueTime);
  const canSaveClueTime = host && !busy && clueTime !== savedClueTime &&
    clueTime >= 10 && clueTime <= 120 && clueTime % 10 === 0;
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
    <StageHeading icon={view === "settings" ? Settings2 : view === "invite" ? QrCode : Users}
      label="Jouw spelkamer" title={view === "settings" ? "Spelinstellingen" : view === "invite" ? "Laat ze aanschuiven" : "Wie schuift er aan?"}
      art={view === "players"}/>
    <div className="lobby-tabs" aria-label="Kamerweergave">
      <button aria-pressed={view === "players"} onClick={() => setView("players")}><Users size={17}/> Spelers</button>
      <button aria-pressed={view === "invite"} onClick={() => setView("invite")}><QrCode size={17}/> QR-code</button>
      <button aria-pressed={view === "settings"} onClick={() => setView("settings")}><Settings2 size={17}/> Regels</button>
    </div>
    {view === "invite" ? <div className="invite">
      <div className="qr-ticket"><QRCodeSVG value={inviteUrl.href} size={160} marginSize={2} aria-label="Scan de QR-code om mee te spelen" /></div>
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
      <form className="clue-time" onSubmit={async (event) => {
        event.preventDefault();
        if (!canSaveClueTime) return;
        const result = await act("settings", { clueSeconds: clueTime });
        if (result?.clueSeconds === clueTime) setClueTimeDraft(null);
      }}>
        <label htmlFor="clue-time">Tijd voor alle aanwijzingen (sec.)</label>
        <div className="clue-time-controls">
          <input id="clue-time" type="number" inputMode="numeric" min="10" max="120" step="10"
            value={clueTimeDraft ?? savedClueTime} disabled={!host || busy}
            aria-describedby="clue-time-range" onChange={(event) => setClueTimeDraft(event.target.value)}/>
          {host && <Action secondary disabled={!canSaveClueTime}>Opslaan</Action>}
        </div>
        <small id="clue-time-range">10 t/m 120 seconden, in stappen van 10.</small>
      </form>
    </div> : <>
      <button className="code room-ticket" onClick={() => copy(game.code)} aria-label="Kopieer kamercode"><span>{game.code}</span><Copy size={17}/></button>
      <p className="lobby-status">{message || `${readyCount}/${game.players.length} klaar · minimaal 3 spelers`}</p>
      <Pages items={game.players} size={5} compactSize={4} render={(player) => <div key={player.id} className="row player-row">
        <i className="avatar" aria-hidden="true">{player.name.slice(0, 1)}</i><strong>{player.name}</strong>
        <small className={player.ready ? "player-ready" : ""}>{player.id === game.hostId ? "Host" : player.ready ? "Klaar ✓" : "Wacht"}</small>
      </div>}/>
      {host
        ? <Action onClick={() => act("start")} disabled={!canStart || busy}>Start de ronde <ArrowRight size={18}/></Action>
        : <Action onClick={() => act("ready", { ready: !ready })} disabled={busy}>{ready ? "Klaar ✓ · wijzigen" : "Ik ben klaar"} <Check size={18}/></Action>}
      {!canStart && <p className="lobby-status">{host ? "Nodig je vrienden uit en wacht tot ze klaar zijn." : "De host start de ronde zodra iedereen klaar is."}</p>}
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
  const sortedScores = [...game.players].sort((a, b) => b.score - a.score);

  switch (game.phase) {
    case "reveal":
      return <>
        <StageHeading icon={LockKeyhole} label={`Ronde ${game.round}`} title="Jouw geheime rol">Kijk zelf. De rest kijkt weg.</StageHeading>
        <RoleCard role={game.role} seen={!game.role} busy={busy} onSeen={() => act("seen")}/>
        <p>{game.players.filter((player) => player.seen).length}/{game.players.length} hebben gekeken</p>
      </>;
    case "clues":
      return <>
        <StageHeading icon={Mic} label={`Ronde ${game.round} · Aanwijzingen`} title="Wie lult zich eruit?">Geef één aanwijzing hardop als je aan de beurt bent.</StageHeading>
        {seconds !== null && <Timer seconds={seconds} duration={game.clueSeconds ?? 60}/>}
        <div className={`focus turn-card${myTurn ? " my-turn" : ""}`}>
          <div className="turn-waves" aria-hidden="true"><i/><i/><i/><i/><i/></div>
          <span>NU AAN DE BEURT</span><strong>{myTurn ? "Jij!" : name(activePlayer)}</strong><small>Beurt {game.turn} van {totalTurns}</small>
        </div>
        <Action disabled={busy || !myTurn || seconds === 0} onClick={() => act("turn", { turn: game.turn })}>{myTurn ? "Aanwijzing gegeven" : "Wacht op je beurt"} <Check size={18}/></Action>
      </>;
    case "preliminary": {
      const suspects = game.players.filter((player) => player.id !== game.myId);
      const vote = (id) => act("vote", { target: id });
      return <>
        <StageHeading icon={Vote} label="Stemming" title="Wie is De Lul?" art>
          Kies een verdachte. Je mag overleggen en je stem wijzigen tot de tijd om is.
        </StageHeading>
        <Timer seconds={seconds} duration={60}/>
        <Pages items={suspects} size={8} className="suspects" render={(player) =>
          <button type="button" className="suspect" key={player.id} aria-pressed={game.myVote === player.id}
            disabled={busy || seconds === 0} onClick={() => vote(player.id)}>
            <i className="avatar" aria-hidden="true">{player.name.slice(0, 1)}</i><span>{player.name}</span>
            {game.myVote === player.id && <Check size={16} aria-hidden="true"/>}
          </button>
        }/>
        <p className="vote-slip" role="status"><LockKeyhole size={15} aria-hidden="true"/>{game.myVote ? `Jouw stem · ${name(game.myVote)}` : "Tik op een naam om te stemmen."}</p>
      </>;
    }
    case "results":
      return <>
        <StageHeading icon={Fingerprint} label="Stemuitslag" title="Wie stemde op wie?" art/>
        {game.votes.length
          ? <Pages items={game.votes} size={6} render={(vote) => <div className="row ballot" key={vote.voter}><span>{name(vote.voter)}</span><ArrowRight size={15}/><strong>{name(vote.target)}</strong></div>}/>
          : <p>Er zijn geen stemmen uitgebracht.</p>}
        {host ? <Action disabled={busy} onClick={() => act("unmask")}>Ontmasker De Lul <ArrowRight size={18}/></Action> : <p>De host onthult zo De Lul.</p>}
      </>;
    case "unmask":
      return <>
        <StageHeading icon={ScanFace} label="Ontmaskering" title="De Lul is…"/>
        <div className="reveal-spotlight">
          <Mascot className="reveal-mascot" />
          <div className="focus culprit"><strong>{name(game.impostorId)}</strong></div>
        </div>
        {host ? <Action disabled={busy} onClick={() => act("guess_start")}>Start de 20 seconden <ArrowRight size={18}/></Action> : <p>De host start de laatste kans.</p>}
      </>;
    case "guess":
      return <>
        <StageHeading icon={CircleHelp} label="Laatste kans" title="Raad het woord" art>Het juiste woord levert twee punten op.</StageHeading>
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
        <StageHeading icon={finished ? Trophy : Sparkles} label={finished ? "Einde spel" : `Ronde ${game.round} afgerond`}
          title={finished ? "De Gouden Lul" : "De punten zijn binnen"}/>
        {finished && game.awards?.[1]?.length > 0 && <div className="winner-strip"><Trophy size={18} aria-hidden="true"/><strong>{game.awards[1].join(", ")}</strong></div>}
        {finished
          ? <div className="lobby-tabs"><button aria-pressed={tab === "scores"} onClick={() => setTab("scores")}>Punten</button><button aria-pressed={tab === "awards"} onClick={() => setTab("awards")}>Prijzen</button></div>
          : <div className="focus result"><span>HET GEHEIME WOORD</span><strong>{game.result?.word}</strong><small>{game.result?.guessed ? "De Lul raadde het woord." : "De Lul miste het woord."} {game.result?.exposed ? "De meerderheid had De Lul door." : "De Lul kwam ermee weg."}</small></div>}
        {finished && tab === "awards"
          ? <Pages key="awards" items={awards} size={3} compactSize={2} render={(award) => <div key={award.title} className="row award"><div><strong>{award.title}</strong><small>{award.description}</small></div><b>{award.names.join(", ")}</b></div>}/>
          : <Pages key="scores" items={sortedScores} size={finished ? 6 : 4} render={(player) => <div key={player.id} className="row score-row">
            <span>{player.name}</span><strong>{player.score} <small>pt</small></strong></div>}/>}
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

  const stage = game ? `phase-${game.phase}` : `screen-${screen}`;

  return <main className={`shell ${stage}`}>
    <header>
      {game || screen !== "home"
        ? <button className="icon-button" onClick={home} aria-label="Naar startscherm"><ArrowLeft size={21}/></button>
        : <span aria-hidden="true"/>}
      <span className="wordmark">Wie<span>Lult</span><i>?</i></span>
      <span className="age" aria-label="18 jaar en ouder"><Flame size={13} aria-hidden="true"/>18+</span>
    </header>
    <section className={`panel${!game && screen === "home" ? " home" : ""}`}>
      {game
        ? game.phase === "lobby"
          ? <Lobby game={game} busy={busy} act={act}/>
          : <Round key={`${game.round}-${game.phase}`} game={game} seconds={seconds} busy={busy} act={act} leave={home}/>
        : screen === "home"
          ? <>
            <div className="cover-frame"><img className="cover" src={`${assets}wielult-cover.webp`} alt="WieLult 18+. Het imposter spel voor volwassenen."/></div>
            <div className="home-actions">
              <Action onClick={() => setScreen("create")}><Plus size={19}/> Maak een kamer <ArrowRight size={19}/></Action>
              <Action secondary onClick={() => setScreen("join")}><Users size={18}/> Doe mee met een code</Action>
              <button className="text-button" onClick={() => { setRule(0); setScreen("rules"); }}><BookOpen size={16}/> Spelregels</button>
            </div>
          </>
          : screen === "rules"
            ? <>
              <div className="rule-track" aria-hidden="true">{rules.map(([title], index) => <i key={title} className={index <= rule ? "filled" : ""}/>)}</div>
              <StageHeading icon={ruleIcons[rule]} label={`Spelregels · ${rule + 1}/${rules.length}`} title={rules[rule][0]}>{rules[rule][1]}</StageHeading>
              <div className="rule-navigation">
                <Action secondary disabled={rule === 0} onClick={() => setRule(rule - 1)}><ChevronLeft size={17}/> Vorige</Action>
                <Action onClick={() => rule === rules.length - 1 ? home() : setRule(rule + 1)}>{rule === rules.length - 1 ? "Begrepen" : "Volgende"} <ChevronRight size={17}/></Action>
              </div>
            </>
            : <form onSubmit={enter}>
              <StageHeading icon={screen === "create" ? Plus : Users} title={screen === "create" ? "Maak een kamer" : "Schuif aan"} art>
                {screen === "create" ? "Wie vertrouw jij met een geheim?" : "Je vrienden wachten op je."}
              </StageHeading>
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
