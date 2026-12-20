create schema if not exists wl18;
revoke all on schema wl18 from public, anon, authenticated;
grant usage on schema wl18 to authenticated;

create table wl18.games (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  host_id uuid not null,
  phase text not null default 'lobby',
  round_no integer not null default 0,
  goal integer not null default 7,
  passes integer not null default 2,
  hints boolean not null default true,
  deadline timestamptz,
  word text,
  hint text,
  impostor uuid,
  turns uuid[] not null default '{}',
  turn_no integer not null default 1,
  defenders uuid[] not null default '{}',
  defense_no integer not null default 1,
  guessed boolean,
  exposed boolean
);
create table wl18.players (
  game_id uuid references wl18.games on delete cascade,
  id uuid not null,
  position integer not null,
  name text not null,
  ready boolean not null default false,
  seen boolean not null default false,
  first_vote uuid,
  final_vote uuid,
  score integer not null default 0,
  bluff integer not null default 0,
  correct integer not null default 0,
  escapes integer not null default 0,
  false_votes integer not null default 0,
  guesses integer not null default 0,
  saved integer not null default 0,
  primary key (game_id, id),
  unique (game_id, position)
);
create table wl18.words (word text primary key, hint text not null);
create table wl18.used_words (
  game_id uuid references wl18.games on delete cascade,
  word text references wl18.words,
  primary key (game_id, word)
);
alter table wl18.games enable row level security;
alter table wl18.players enable row level security;
alter table wl18.words enable row level security;
alter table wl18.used_words enable row level security;
revoke all on all tables in schema wl18 from public, anon, authenticated;

-- Word list is private and each room draws without replacement.
insert into wl18.words (word, hint) values
  ('versieren', 'Flirten'),
  ('aanzoek', 'Flirten'),
  ('afwijzing', 'Flirten'),
  ('aantrekkingskracht', 'Flirten'),
  ('aanraking', 'Flirten'),
  ('afdruipen', 'Flirten'),
  ('afspraakje', 'Flirten'),
  ('aphrodisiacum', 'Flirten'),
  ('blik', 'Flirten'),
  ('blozen', 'Flirten'),
  ('borrelbabbel', 'Flirten'),
  ('charme', 'Flirten'),
  ('charmeur', 'Flirten'),
  ('crush', 'Flirten'),
  ('date', 'Flirten'),
  ('dateleed', 'Flirten'),
  ('datingapp', 'Flirten'),
  ('femmefatale', 'Flirten'),
  ('flirt', 'Flirten'),
  ('flirtcoach', 'Flirten'),
  ('flirtpoging', 'Flirten'),
  ('friendzone', 'Flirten'),
  ('glimlach', 'Flirten'),
  ('hartklopping', 'Flirten'),
  ('hartstocht', 'Flirten'),
  ('interesse', 'Flirten'),
  ('knipoog', 'Flirten'),
  ('lichaamstaal', 'Flirten'),
  ('liefdesbrief', 'Flirten'),
  ('liefdesverklaring', 'Flirten'),
  ('lipbijten', 'Flirten'),
  ('lovebombing', 'Flirten'),
  ('match', 'Flirten'),
  ('matchmaker', 'Flirten'),
  ('matchmaking', 'Flirten'),
  ('oogcontact', 'Flirten'),
  ('openingszin', 'Flirten'),
  ('pickupartist', 'Flirten'),
  ('romantiek', 'Flirten'),
  ('roodwang', 'Flirten'),
  ('rozenboeket', 'Flirten'),
  ('scharrel', 'Flirten'),
  ('scharrelapp', 'Flirten'),
  ('scharrelavond', 'Flirten'),
  ('serenade', 'Flirten'),
  ('sjans', 'Flirten'),
  ('soloavond', 'Flirten'),
  ('spanning', 'Flirten'),
  ('speeddaten', 'Flirten'),
  ('staarwedstrijd', 'Flirten'),
  ('tongzoen', 'Flirten'),
  ('verleider', 'Flirten'),
  ('verleiding', 'Flirten'),
  ('verliefdheid', 'Flirten'),
  ('verliefdheidsroes', 'Flirten'),
  ('versierpoging', 'Flirten'),
  ('verstrooidheid', 'Flirten'),
  ('vlinders', 'Flirten'),
  ('voorpret', 'Flirten'),
  ('vuurwerk', 'Flirten'),
  ('wenkbrauw', 'Flirten'),
  ('zoen', 'Flirten'),
  ('zoenlippen', 'Flirten'),
  ('zoenmarathon', 'Flirten'),
  ('zwoelheid', 'Flirten'),
  ('affaire', 'Relaties'),
  ('afstand', 'Relaties'),
  ('alarmbel', 'Relaties'),
  ('afscheid', 'Relaties'),
  ('appstilte', 'Relaties'),
  ('bevestigingsdrang', 'Relaties'),
  ('bindingsangst', 'Relaties'),
  ('breuk', 'Relaties'),
  ('bruidsboeket', 'Relaties'),
  ('bruidsjurk', 'Relaties'),
  ('bruiloft', 'Relaties'),
  ('bruidstaart', 'Relaties'),
  ('cabriodate', 'Relaties'),
  ('catfish', 'Relaties'),
  ('dateruzie', 'Relaties'),
  ('deurmat', 'Relaties'),
  ('discussie', 'Relaties'),
  ('driehoek', 'Relaties'),
  ('dubbelleven', 'Relaties'),
  ('echtscheiding', 'Relaties'),
  ('echtgenoot', 'Relaties'),
  ('ex', 'Relaties'),
  ('expartner', 'Relaties'),
  ('fantasie', 'Relaties'),
  ('flirtdrama', 'Relaties'),
  ('geheimpje', 'Relaties'),
  ('geliefde', 'Relaties'),
  ('ghosting', 'Relaties'),
  ('grens', 'Relaties'),
  ('groepsapp', 'Relaties'),
  ('haatliefde', 'Relaties'),
  ('hechting', 'Relaties'),
  ('honeymoon', 'Relaties'),
  ('huwelijk', 'Relaties'),
  ('huwelijksaanzoek', 'Relaties'),
  ('huwelijkscontract', 'Relaties'),
  ('huwelijksnacht', 'Relaties'),
  ('jaloezie', 'Relaties'),
  ('kusje', 'Relaties'),
  ('latrelatie', 'Relaties'),
  ('leugen', 'Relaties'),
  ('liefdesbaby', 'Relaties'),
  ('liefdesbreuk', 'Relaties'),
  ('liefdesdrama', 'Relaties'),
  ('liefdeslied', 'Relaties'),
  ('liefdesnest', 'Relaties'),
  ('liefdesrelatie', 'Relaties'),
  ('liefdesspel', 'Relaties'),
  ('liefdesverdriet', 'Relaties'),
  ('logeerpartij', 'Relaties'),
  ('minnaar', 'Relaties'),
  ('minnares', 'Relaties'),
  ('monogamie', 'Relaties'),
  ('nachtbericht', 'Relaties'),
  ('nasleep', 'Relaties'),
  ('onenightstand', 'Relaties'),
  ('ontrouw', 'Relaties'),
  ('overspel', 'Relaties'),
  ('partner', 'Relaties'),
  ('polyamorie', 'Relaties'),
  ('rebound', 'Relaties'),
  ('relatiecrisis', 'Relaties'),
  ('relatiepauze', 'Relaties'),
  ('relatietherapie', 'Relaties'),
  ('ruzie', 'Relaties'),
  ('scheiding', 'Relaties'),
  ('schoonfamilie', 'Relaties'),
  ('situationship', 'Relaties'),
  ('slaapadres', 'Relaties'),
  ('slippertje', 'Relaties'),
  ('spijt', 'Relaties'),
  ('spookappje', 'Relaties'),
  ('stiefouder', 'Relaties'),
  ('trouwdag', 'Relaties'),
  ('trouwring', 'Relaties'),
  ('trouwfoto', 'Relaties'),
  ('trouwfeest', 'Relaties'),
  ('trouwzaal', 'Relaties'),
  ('vakantieliefde', 'Relaties'),
  ('valentijn', 'Relaties'),
  ('verloving', 'Relaties'),
  ('verlovingsring', 'Relaties'),
  ('vertrouwen', 'Relaties'),
  ('vriendengroep', 'Relaties'),
  ('vriendschap', 'Relaties'),
  ('vrijer', 'Relaties'),
  ('zielsverwant', 'Relaties'),
  ('zoenverbod', 'Relaties'),
  ('avondjurk', 'Slaapkamer'),
  ('badjas', 'Slaapkamer'),
  ('badspons', 'Slaapkamer'),
  ('baljurk', 'Slaapkamer'),
  ('bed', 'Slaapkamer'),
  ('bedrand', 'Slaapkamer'),
  ('bedtijd', 'Slaapkamer'),
  ('beddengoed', 'Slaapkamer'),
  ('bedlampje', 'Slaapkamer'),
  ('bedsprei', 'Slaapkamer'),
  ('bedpartner', 'Slaapkamer'),
  ('bedsokken', 'Slaapkamer'),
  ('bedwarmte', 'Slaapkamer'),
  ('boxer', 'Slaapkamer'),
  ('bovenbeen', 'Slaapkamer'),
  ('boxershort', 'Slaapkamer'),
  ('bralette', 'Slaapkamer'),
  ('bustehouder', 'Slaapkamer'),
  ('catsuit', 'Slaapkamer'),
  ('corrigerendondergoed', 'Slaapkamer'),
  ('dekbed', 'Slaapkamer'),
  ('deken', 'Slaapkamer'),
  ('dekbedovertrek', 'Slaapkamer'),
  ('deurgrendel', 'Slaapkamer'),
  ('deurklink', 'Slaapkamer'),
  ('douche', 'Slaapkamer'),
  ('douchegordijn', 'Slaapkamer'),
  ('dubbelslot', 'Slaapkamer'),
  ('eilandbed', 'Slaapkamer'),
  ('erotiek', 'Slaapkamer'),
  ('flanel', 'Slaapkamer'),
  ('geurkaars', 'Slaapkamer'),
  ('gordijn', 'Slaapkamer'),
  ('handboeien', 'Slaapkamer'),
  ('handdoek', 'Slaapkamer'),
  ('handspiegel', 'Slaapkamer'),
  ('harnas', 'Slaapkamer'),
  ('hoofdbord', 'Slaapkamer'),
  ('hoofdkussen', 'Slaapkamer'),
  ('hoofdlamp', 'Slaapkamer'),
  ('hotelbed', 'Slaapkamer'),
  ('hotelsleutel', 'Slaapkamer'),
  ('huispak', 'Slaapkamer'),
  ('kamerscherm', 'Slaapkamer'),
  ('kant', 'Slaapkamer'),
  ('kantenrand', 'Slaapkamer'),
  ('kamerjas', 'Slaapkamer'),
  ('klittenband', 'Slaapkamer'),
  ('knuffel', 'Slaapkamer'),
  ('koffer', 'Slaapkamer'),
  ('kous', 'Slaapkamer'),
  ('kousenband', 'Slaapkamer'),
  ('kraag', 'Slaapkamer'),
  ('kussen', 'Slaapkamer'),
  ('kussengevecht', 'Slaapkamer'),
  ('kussensloop', 'Slaapkamer'),
  ('lakens', 'Slaapkamer'),
  ('latex', 'Slaapkamer'),
  ('lichaamswarmte', 'Slaapkamer'),
  ('lichaamsolie', 'Slaapkamer'),
  ('lichtdimmer', 'Slaapkamer'),
  ('lingerie', 'Slaapkamer'),
  ('lint', 'Slaapkamer'),
  ('loveseat', 'Slaapkamer'),
  ('matras', 'Slaapkamer'),
  ('minibar', 'Slaapkamer'),
  ('nachtjapon', 'Slaapkamer'),
  ('nachtkastje', 'Slaapkamer'),
  ('nachtlamp', 'Slaapkamer'),
  ('nachtlicht', 'Slaapkamer'),
  ('nachtmerrie', 'Slaapkamer'),
  ('nachtpon', 'Slaapkamer'),
  ('nachtrust', 'Slaapkamer'),
  ('nachthemd', 'Slaapkamer'),
  ('nachtzoen', 'Slaapkamer'),
  ('nylon', 'Slaapkamer'),
  ('ondergoed', 'Slaapkamer'),
  ('oogmasker', 'Slaapkamer'),
  ('oordoppen', 'Slaapkamer'),
  ('pantoffel', 'Slaapkamer'),
  ('panty', 'Slaapkamer'),
  ('parfum', 'Slaapkamer'),
  ('paspop', 'Slaapkamer'),
  ('peignoir', 'Slaapkamer'),
  ('plafond', 'Slaapkamer'),
  ('pluim', 'Slaapkamer'),
  ('pluche', 'Slaapkamer'),
  ('pyjama', 'Slaapkamer'),
  ('regendouche', 'Slaapkamer'),
  ('riem', 'Slaapkamer'),
  ('rits', 'Slaapkamer'),
  ('satijn', 'Slaapkamer'),
  ('schouderband', 'Slaapkamer'),
  ('schuifdeur', 'Slaapkamer'),
  ('slaapbank', 'Slaapkamer'),
  ('slaapmasker', 'Slaapkamer'),
  ('slaapzak', 'Slaapkamer'),
  ('slof', 'Slaapkamer'),
  ('slip', 'Slaapkamer'),
  ('sluiting', 'Slaapkamer'),
  ('spanningsboog', 'Slaapkamer'),
  ('spijkerbroek', 'Slaapkamer'),
  ('spiegel', 'Slaapkamer'),
  ('sprei', 'Slaapkamer'),
  ('string', 'Slaapkamer'),
  ('tafellamp', 'Slaapkamer'),
  ('tietentape', 'Slaapkamer'),
  ('topmatras', 'Slaapkamer'),
  ('tweepersoonsbed', 'Slaapkamer'),
  ('verduistering', 'Slaapkamer'),
  ('veters', 'Slaapkamer'),
  ('voetbord', 'Slaapkamer'),
  ('voetenwarmer', 'Slaapkamer'),
  ('waterbed', 'Slaapkamer'),
  ('wekker', 'Slaapkamer'),
  ('zweetdruppel', 'Slaapkamer'),
  ('zijde', 'Slaapkamer'),
  ('zijdenlint', 'Slaapkamer'),
  ('ademhaling', 'Ondeugend'),
  ('aftercare', 'Ondeugend'),
  ('afscheidskus', 'Ondeugend'),
  ('badbom', 'Ondeugend'),
  ('badschuim', 'Ondeugend'),
  ('blinddoek', 'Ondeugend'),
  ('borst', 'Ondeugend'),
  ('buikkriebels', 'Ondeugend'),
  ('buikdans', 'Ondeugend'),
  ('buikpiercing', 'Ondeugend'),
  ('danspaal', 'Ondeugend'),
  ('discretie', 'Ondeugend'),
  ('drukpunt', 'Ondeugend'),
  ('erogeen', 'Ondeugend'),
  ('fetisj', 'Ondeugend'),
  ('flamoes', 'Ondeugend'),
  ('fluweel', 'Ondeugend'),
  ('fluisterstem', 'Ondeugend'),
  ('geurspoor', 'Ondeugend'),
  ('glijmiddel', 'Ondeugend'),
  ('gloeiwang', 'Ondeugend'),
  ('gordijntrek', 'Ondeugend'),
  ('handkus', 'Ondeugend'),
  ('handmassage', 'Ondeugend'),
  ('handtastelijkheid', 'Ondeugend'),
  ('hartslag', 'Ondeugend'),
  ('hoesje', 'Ondeugend'),
  ('honingmassage', 'Ondeugend'),
  ('huid', 'Ondeugend'),
  ('huidcontact', 'Ondeugend'),
  ('hunkering', 'Ondeugend'),
  ('intimiteit', 'Ondeugend'),
  ('jarretel', 'Ondeugend'),
  ('kietelspel', 'Ondeugend'),
  ('knie', 'Ondeugend'),
  ('knieholte', 'Ondeugend'),
  ('knuffelbeer', 'Ondeugend'),
  ('knuffelcontact', 'Ondeugend'),
  ('koord', 'Ondeugend'),
  ('krachtspel', 'Ondeugend'),
  ('kruik', 'Ondeugend'),
  ('kusmond', 'Ondeugend'),
  ('kusplek', 'Ondeugend'),
  ('kustest', 'Ondeugend'),
  ('lichaam', 'Ondeugend'),
  ('lippen', 'Ondeugend'),
  ('lipgloss', 'Ondeugend'),
  ('lippenbalsem', 'Ondeugend'),
  ('lippenstift', 'Ondeugend'),
  ('lust', 'Ondeugend'),
  ('lustgevoel', 'Ondeugend'),
  ('mascara', 'Ondeugend'),
  ('massage', 'Ondeugend'),
  ('massagebal', 'Ondeugend'),
  ('massagebed', 'Ondeugend'),
  ('massagekaars', 'Ondeugend'),
  ('massageolie', 'Ondeugend'),
  ('maskerade', 'Ondeugend'),
  ('mond', 'Ondeugend'),
  ('mondhoek', 'Ondeugend'),
  ('motel', 'Ondeugend'),
  ('navel', 'Ondeugend'),
  ('navelpiercing', 'Ondeugend'),
  ('nek', 'Ondeugend'),
  ('nekhaar', 'Ondeugend'),
  ('nekmassage', 'Ondeugend'),
  ('netkous', 'Ondeugend'),
  ('neus', 'Ondeugend'),
  ('neuszoen', 'Ondeugend'),
  ('oksel', 'Ondeugend'),
  ('onderlip', 'Ondeugend'),
  ('oor', 'Ondeugend'),
  ('oorbel', 'Ondeugend'),
  ('oorlel', 'Ondeugend'),
  ('opwinding', 'Ondeugend'),
  ('orgasme', 'Ondeugend'),
  ('overschot', 'Ondeugend'),
  ('pantylijn', 'Ondeugend'),
  ('piercing', 'Ondeugend'),
  ('prikkel', 'Ondeugend'),
  ('privacy', 'Ondeugend'),
  ('rodewangen', 'Ondeugend'),
  ('rolspel', 'Ondeugend'),
  ('rug', 'Ondeugend'),
  ('rugmassage', 'Ondeugend'),
  ('rugrits', 'Ondeugend'),
  ('schaduw', 'Ondeugend'),
  ('schalksheid', 'Ondeugend'),
  ('schaamte', 'Ondeugend'),
  ('schouder', 'Ondeugend'),
  ('schouderblad', 'Ondeugend'),
  ('schuim', 'Ondeugend'),
  ('schuimbad', 'Ondeugend'),
  ('sieraden', 'Ondeugend'),
  ('silhouet', 'Ondeugend'),
  ('smeerolie', 'Ondeugend'),
  ('smeltpunt', 'Ondeugend'),
  ('snor', 'Ondeugend'),
  ('speelsheid', 'Ondeugend'),
  ('spierpijn', 'Ondeugend'),
  ('spiertrilling', 'Ondeugend'),
  ('spiegeltje', 'Ondeugend'),
  ('spionnetje', 'Ondeugend'),
  ('spontaniteit', 'Ondeugend'),
  ('stiletto', 'Ondeugend'),
  ('streling', 'Ondeugend'),
  ('stripact', 'Ondeugend'),
  ('strippaal', 'Ondeugend'),
  ('striptease', 'Ondeugend'),
  ('struikelpartij', 'Ondeugend'),
  ('suggestie', 'Ondeugend'),
  ('taboe', 'Ondeugend'),
  ('tandafdruk', 'Ondeugend'),
  ('tatoeage', 'Ondeugend'),
  ('tenen', 'Ondeugend'),
  ('tepel', 'Ondeugend'),
  ('theaterkostuum', 'Ondeugend'),
  ('tinteling', 'Ondeugend'),
  ('tintelvoeten', 'Ondeugend'),
  ('tong', 'Ondeugend'),
  ('tongpunt', 'Ondeugend'),
  ('tongpiercing', 'Ondeugend'),
  ('touw', 'Ondeugend'),
  ('tube', 'Ondeugend'),
  ('uitkleedspel', 'Ondeugend'),
  ('uitkleedstrip', 'Ondeugend'),
  ('verkleedfeest', 'Ondeugend'),
  ('verkleedpak', 'Ondeugend'),
  ('vertrouwensspel', 'Ondeugend'),
  ('voet', 'Ondeugend'),
  ('voetenbad', 'Ondeugend'),
  ('voetmassage', 'Ondeugend'),
  ('vonk', 'Ondeugend'),
  ('voorspel', 'Ondeugend'),
  ('vouwscherm', 'Ondeugend'),
  ('vrijpartij', 'Ondeugend'),
  ('wangen', 'Ondeugend'),
  ('warmte', 'Ondeugend'),
  ('wasbord', 'Ondeugend'),
  ('wasknijper', 'Ondeugend'),
  ('wellness', 'Ondeugend'),
  ('wimper', 'Ondeugend'),
  ('wimperslag', 'Ondeugend'),
  ('wondje', 'Ondeugend'),
  ('zandloper', 'Ondeugend'),
  ('zenuwtrek', 'Ondeugend'),
  ('zweet', 'Ondeugend'),
  ('zwelgen', 'Ondeugend'),
  ('afterparty', 'Uitgaan'),
  ('aperitief', 'Uitgaan'),
  ('bar', 'Uitgaan'),
  ('barman', 'Uitgaan'),
  ('barvrouw', 'Uitgaan'),
  ('bier', 'Uitgaan'),
  ('bierbuik', 'Uitgaan'),
  ('bierglas', 'Uitgaan'),
  ('bierpong', 'Uitgaan'),
  ('biertap', 'Uitgaan'),
  ('borrel', 'Uitgaan'),
  ('borrelnoot', 'Uitgaan'),
  ('borrelplank', 'Uitgaan'),
  ('bubbels', 'Uitgaan'),
  ('cabaret', 'Uitgaan'),
  ('casino', 'Uitgaan'),
  ('champagne', 'Uitgaan'),
  ('champagnedouche', 'Uitgaan'),
  ('chilisaus', 'Uitgaan'),
  ('club', 'Uitgaan'),
  ('clubavond', 'Uitgaan'),
  ('clubhuis', 'Uitgaan'),
  ('clubnacht', 'Uitgaan'),
  ('cocktail', 'Uitgaan'),
  ('cocktailglas', 'Uitgaan'),
  ('cocktailkaart', 'Uitgaan'),
  ('cocktailkers', 'Uitgaan'),
  ('cocktailrietje', 'Uitgaan'),
  ('cocktailshaker', 'Uitgaan'),
  ('colbert', 'Uitgaan'),
  ('dans', 'Uitgaan'),
  ('dansfeest', 'Uitgaan'),
  ('dansvloer', 'Uitgaan'),
  ('discobal', 'Uitgaan'),
  ('disco', 'Uitgaan'),
  ('dobbelsteen', 'Uitgaan'),
  ('dronken', 'Uitgaan'),
  ('festival', 'Uitgaan'),
  ('feest', 'Uitgaan'),
  ('feestbeest', 'Uitgaan'),
  ('feestjurk', 'Uitgaan'),
  ('feestneus', 'Uitgaan'),
  ('feesttent', 'Uitgaan'),
  ('flessenpost', 'Uitgaan'),
  ('frituurlucht', 'Uitgaan'),
  ('frisdrank', 'Uitgaan'),
  ('gin', 'Uitgaan'),
  ('gintonic', 'Uitgaan'),
  ('glas', 'Uitgaan'),
  ('gordel', 'Uitgaan'),
  ('hakken', 'Uitgaan'),
  ('hangover', 'Uitgaan'),
  ('happyhour', 'Uitgaan'),
  ('heupwieg', 'Uitgaan'),
  ('hotspot', 'Uitgaan'),
  ('huisfeest', 'Uitgaan'),
  ('incheckbalie', 'Uitgaan'),
  ('jukebox', 'Uitgaan'),
  ('karaokebar', 'Uitgaan'),
  ('karaokeset', 'Uitgaan'),
  ('kater', 'Uitgaan'),
  ('katerontbijt', 'Uitgaan'),
  ('klapzoen', 'Uitgaan'),
  ('kletspraat', 'Uitgaan'),
  ('kluisje', 'Uitgaan'),
  ('knakworst', 'Uitgaan'),
  ('kopstoot', 'Uitgaan'),
  ('kroeg', 'Uitgaan'),
  ('kroegentocht', 'Uitgaan'),
  ('kroket', 'Uitgaan'),
  ('kroonkurk', 'Uitgaan'),
  ('lampion', 'Uitgaan'),
  ('levenslied', 'Uitgaan'),
  ('limbo', 'Uitgaan'),
  ('likeur', 'Uitgaan'),
  ('limo', 'Uitgaan'),
  ('limoncello', 'Uitgaan'),
  ('locatie', 'Uitgaan'),
  ('loge', 'Uitgaan'),
  ('meligheid', 'Uitgaan'),
  ('microfoon', 'Uitgaan'),
  ('mocktail', 'Uitgaan'),
  ('mojito', 'Uitgaan'),
  ('nachtbus', 'Uitgaan'),
  ('nachtclub', 'Uitgaan'),
  ('nachtleven', 'Uitgaan'),
  ('nachtmarkt', 'Uitgaan'),
  ('nachtportier', 'Uitgaan'),
  ('nachttrein', 'Uitgaan'),
  ('nachtwinkel', 'Uitgaan'),
  ('nootjes', 'Uitgaan'),
  ('ontkurker', 'Uitgaan'),
  ('oordop', 'Uitgaan'),
  ('partytent', 'Uitgaan'),
  ('pepermunt', 'Uitgaan'),
  ('polsbandje', 'Uitgaan'),
  ('portier', 'Uitgaan'),
  ('proost', 'Uitgaan'),
  ('punch', 'Uitgaan'),
  ('rave', 'Uitgaan'),
  ('rietje', 'Uitgaan'),
  ('ringtone', 'Uitgaan'),
  ('rum', 'Uitgaan'),
  ('sambuca', 'Uitgaan'),
  ('schemerlicht', 'Uitgaan'),
  ('scheut', 'Uitgaan'),
  ('shandy', 'Uitgaan'),
  ('shot', 'Uitgaan'),
  ('shotglas', 'Uitgaan'),
  ('shotje', 'Uitgaan'),
  ('shuffle', 'Uitgaan'),
  ('slagroom', 'Uitgaan'),
  ('slijmen', 'Uitgaan'),
  ('smoes', 'Uitgaan'),
  ('snacks', 'Uitgaan'),
  ('spelavond', 'Uitgaan'),
  ('spelbreker', 'Uitgaan'),
  ('spitstijd', 'Uitgaan'),
  ('spritz', 'Uitgaan'),
  ('stadsfeest', 'Uitgaan'),
  ('stamgast', 'Uitgaan'),
  ('stamkroeg', 'Uitgaan'),
  ('strobo', 'Uitgaan'),
  ('swing', 'Uitgaan'),
  ('tapas', 'Uitgaan'),
  ('taxi', 'Uitgaan'),
  ('taxirit', 'Uitgaan'),
  ('tequila', 'Uitgaan'),
  ('terras', 'Uitgaan'),
  ('tosti', 'Uitgaan'),
  ('uitgaansstraat', 'Uitgaan'),
  ('uitnodiging', 'Uitgaan'),
  ('valsspeler', 'Uitgaan'),
  ('verjaardag', 'Uitgaan'),
  ('verkleedkist', 'Uitgaan'),
  ('vermout', 'Uitgaan'),
  ('vodka', 'Uitgaan'),
  ('voordeur', 'Uitgaan'),
  ('wijn', 'Uitgaan'),
  ('wijnfles', 'Uitgaan'),
  ('wijnglas', 'Uitgaan'),
  ('wijnkoeler', 'Uitgaan'),
  ('wijnkurk', 'Uitgaan'),
  ('wijntje', 'Uitgaan'),
  ('wodka', 'Uitgaan'),
  ('zaallicht', 'Uitgaan'),
  ('zat', 'Uitgaan');

create function wl18.start_round(p_game uuid)
returns void language plpgsql set search_path = '' as $$
declare
  v_word text;
  v_hint text;
  v_impostor uuid;
  v_order uuid[];
begin
  if not exists (
    select 1 from wl18.words w where not exists (
      select 1 from wl18.used_words u where u.game_id = p_game and u.word = w.word
    )
  ) then
    delete from wl18.used_words where game_id = p_game;
  end if;
  select w.word, w.hint into strict v_word, v_hint
  from wl18.words w where not exists (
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

create function wl18.score_round(p_game wl18.games, p_guess text)
returns void language plpgsql set search_path = '' as $$
declare
  v_guessed boolean := coalesce(lower(btrim(p_guess)) = p_game.word, false);
  v_exposed boolean;
  v_impostor_points integer;
begin
  select count(*) filter (where coalesce(final_vote, first_vote) = p_game.impostor) * 2 > count(*)
  into v_exposed from wl18.players where game_id = p_game.id and id <> p_game.impostor;
  v_impostor_points := (not v_exposed)::integer + 2 * v_guessed::integer;
  update wl18.players p set
    score = score + case when p.id = p_game.impostor then v_impostor_points
      else (v_exposed and coalesce(coalesce(p.final_vote, p.first_vote) = p_game.impostor, false))::integer end,
    bluff = bluff + case when p.id = p_game.impostor then v_impostor_points else 0 end,
    correct = correct + (p.id <> p_game.impostor and coalesce(coalesce(p.final_vote, p.first_vote) = p_game.impostor, false))::integer,
    escapes = escapes + (p.id = p_game.impostor and not v_exposed)::integer,
    false_votes = false_votes + case when p.id <> p_game.impostor then (
      select count(*) from wl18.players q where q.game_id = p_game.id and coalesce(q.final_vote, q.first_vote) = p.id
    ) else 0 end,
    guesses = guesses + (p.id = p_game.impostor and v_guessed)::integer,
    saved = saved + case when p.id = any(p_game.defenders) then greatest(0, (
      select count(*) filter (where q.first_vote = p.id)
        - count(*) filter (where coalesce(q.final_vote, q.first_vote) = p.id)
      from wl18.players q where q.game_id = p_game.id
    )) else 0 end
  where p.game_id = p_game.id;
  update wl18.games set phase = case when exists (
      select 1 from wl18.players where game_id = p_game.id and score >= p_game.goal
    ) then 'finished' else 'scores' end,
    deadline = null, guessed = v_guessed, exposed = v_exposed
  where id = p_game.id;
end;
$$;

create function wl18.advance_timer(g wl18.games)
returns void language plpgsql set search_path = '' as $$
declare
  v_defenders uuid[];
begin
  case g.phase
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

create function wl18.awards(p_game uuid)
returns jsonb language sql stable set search_path = '' as $$
  with player_values as (
    select p.position, p.name, a.ordinal, a.stat
    from wl18.players p cross join lateral (values
      (1, p.score), (2, p.bluff), (3, p.correct), (4, p.escapes),
      (5, p.false_votes), (6, p.guesses), (7, -p.score), (8, p.saved)
    ) as a(ordinal, stat)
    where p.game_id = p_game
  ), award_bounds as (
    select ordinal, max(stat) as best, min(stat) as worst
    from player_values group by ordinal
  ), awards as (
    select v.ordinal, jsonb_agg(v.name order by v.position) as names
    from player_values v join award_bounds b using (ordinal)
    where v.stat = b.best and case when v.ordinal = 7 then b.best > b.worst else b.best > 0 end
    group by v.ordinal
  )
  select coalesce(jsonb_object_agg(ordinal, names), '{}'::jsonb) from awards;
$$;

create function wl18.play(p_action text, p_code text, p_data jsonb)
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
        update wl18.games set phase = 'clues' where id = g.id;
      end if;
    elsif p_action = 'turn' and g.phase = 'clues' then
      if g.turns[((g.turn_no - 1) % cardinality(g.turns)) + 1] = v_uid and g.turn_no::text = p_data->>'turn' then
        if g.turn_no = cardinality(g.turns) * g.passes then
          update wl18.games set phase = 'preliminary', deadline = clock_timestamp() + interval '60 seconds' where id = g.id;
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
    'deadline', g.deadline, 'serverTime', clock_timestamp(), 'players', v_players,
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

create function public.wl18_play(p_action text, p_code text default '', p_data jsonb default '{}')
returns jsonb language sql security invoker set search_path = '' as $$
  select wl18.play(p_action, p_code, p_data);
$$;

revoke all on all functions in schema wl18 from public, anon, authenticated;
revoke all on function public.wl18_play(text, text, jsonb) from public, anon, authenticated;
grant execute on function wl18.play(text, text, jsonb) to authenticated;
grant execute on function public.wl18_play(text, text, jsonb) to authenticated;
