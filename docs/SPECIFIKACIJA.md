# Rabim mojstra: funkcionalna specifikacija

| | |
|---|---|
| **Člani** | Urban Požar (63240253) |
| **Repozitorij** | https://github.com/PozarusUrbanus/rabim_mojstra |
| **Platforma in orodja** | iOS (testirano na iPhonu), Flutter 3.50.1 (Dart), Firebase Authentication in Cloud Firestore. Razvoj v VS Code in Xcode na macOS. |
| **Različica dokumenta** | 1.0, 21. 12. 2026 |

---

## 1. Uvod

### 1.1 Namen

Rabim mojstra povezuje ljudi, ki potrebujejo storitev na domu (električar, vodovodar, pleskar, mizar, gradbenik...), z izvajalci, ki so s.p. ali d.o.o. Stranka na enem mestu odda povpraševanje z opisom in slikami, prejme ponudbe več izvajalcev, izbere eno in po opravljenem delu izvajalca oceni. Izvajalec predstavi podjetje in svoje izdelke ter pošilja ponudbe na povpraševanja v svojih kategorijah.

**Povezava z elektronskim in mobilnim poslovanjem:** aplikacija je digitalna tržnica (marketplace), ki povezuje ponudnike in kupce storitev. Digitaliziran je celoten poslovni proces povpraševanje → ponudba → izbira → izvedba → ocena. Zaupanje med neznanimi strankami in izvajalci gradijo ocene in galerija opravljenih del. Predviden poslovni model so sponzorirane objave izvajalcev (v aplikaciji že deluje označevanje in prednostno razvrščanje sponzoriranih izvajalcev).

### 1.2 Uporabniki

| Vloga | Opis |
|---|---|
| Stranka | Oseba, ki potrebuje delo na domu. Išče izvajalce, oddaja povpraševanja, primerja ponudbe, sprejme eno in oceni izvajalca. |
| Izvajalec | Podjetnik (s.p.) ali podjetje (d.o.o.), ki ponuja storitve v eni ali več kategorijah. Ureja profil in galerijo izdelkov, prejema povpraševanja in pošilja ponudbe. |
| Administrator | Razvijalec, ki prek Firebase konzole označi sponzorirane izvajalce. V aplikaciji nima svojega vmesnika. |

### 1.3 Obseg

**Aplikacija omogoča:**

- registracijo in prijavo (e-pošta in geslo) v vlogi stranke ali izvajalca,
- pregled 15 kategorij storitev (električar, vodovodar, pleskar, mizar, gradbenik, zidar, keramičar, parketar, krovec / klepar, ogrevanje in klima, vrtnar, čiščenje, selitve, ključavničar, servis aparatov) in iskanje izvajalcev po imenu, kraju, opisu ali kategoriji,
- oddajo povpraševanja (javno za vse izvajalce kategorije ali direktno izbranemu izvajalcu) z do štirimi slikami,
- prejem povpraševanj in pošiljanje ponudb (cena, rok, sporočilo) pri izvajalcu,
- primerjavo prejetih ponudb in sprejem ene, nato prikaz kontaktnih podatkov stranke izvajalcu,
- označitev dela kot končanega s strani izvajalca,
- oceno izvajalca (1 do 5 zvezdic in komentar), ki je mogoča šele po tem, ko izvajalec označi delo kot končano, ter samodejni izračun povprečne ocene,
- urejanje profila stranke in izvajalca, galerijo izdelkov izvajalca,
- svetel, temen in sistemski videz, pošiljanje povezave za spremembo gesla v profilu in ponastavitev pozabljenega gesla na prijavnem zaslonu.

**Izven obsega** (v tej različici aplikacija tega ne dela):

- plačevanje in provizije prek aplikacije,
- klepet med stranko in izvajalcem ter potisna obvestila,
- preklic ali brisanje povpraševanja in umik ali urejanje že poslane ponudbe,
- preverjanje podjetij (npr. prek AJPES) in administratorski vmesnik,
- zemljevid in uporaba lokacije naprave (kraj se vpiše ročno),
- različica za Android (koda je v Flutterju, vendar ni bila testirana).

### 1.4 Slovar pojmov

| Pojem | Pomen v tej aplikaciji |
|---|---|
| Povpraševanje | Zahteva stranke za določeno delo (kategorija, naslov, opis, kraj, neobvezen proračun, slike). |
| Javno povpraševanje | Povpraševanje brez izbranega izvajalca. Vidijo ga vsi izvajalci izbrane kategorije. |
| Direktno povpraševanje | Povpraševanje, poslano z zaslona izvajalca. Vidi ga samo ta izvajalec. |
| Ponudba | Odgovor izvajalca na povpraševanje: cena v €, predviden čas v dneh in sporočilo. Izvajalec lahko na eno povpraševanje pošlje eno ponudbo. |
| Sponzoriran izvajalec | Izvajalec z `isSponsored = true`. Prikazan je na domačem zaslonu in na vrhu seznamov. |
| Naši izdelki | Galerija slik opravljenih del na profilu izvajalca. |
| Status | Stanje povpraševanja (odprto, sprejeto, delo končano, zaključeno) ali ponudbe (čaka, sprejeta, zavrnjena). |

---

## 2. Funkcionalne zahteve

**Prioritete (MoSCoW):** **Must**: brez tega aplikacija nima smisla. **Should**: pomembno. **Could**: dobrodošlo. **Won't**: zavestno izpuščeno.

### US-01: Registracija

**Kot** nov uporabnik **želim** ustvariti račun kot stranka ali izvajalec, **da** aplikacijo uporabljam v svoji vlogi.

**Prioriteta:** Must

```gherkin
Scenario: Registracija stranke
  Given sem na zaslonu Prijava in tapnem »Nimaš računa? Registriraj se«
  When izberem »Stranka«, vnesem ime, veljavno e-pošto, geslo z vsaj 6 znaki, telefon in kraj ter tapnem »Registracija«
  Then se ustvari račun in odpre domači zaslon z besedilom »Pozdravljen, Ana!«

Scenario: Registracija izvajalca
  Given sem na obrazcu za registracijo
  When izberem »Izvajalec«, izpolnim osebne podatke, ime podjetja, s.p. ali d.o.o. in izberem vsaj eno kategorijo
  Then se odpre domači zaslon izvajalca z zavihkoma »Povpraševanja« in »Moje ponudbe«, v bazi pa nastaneta dokumenta v zbirkah users in providers

Scenario: Izvajalec brez kategorije
  Given izbral sem »Izvajalec« in izpolnil vsa polja razen kategorij
  When tapnem »Registracija«
  Then se izpiše »Izberi vsaj eno kategorijo storitev.« in račun se ne ustvari

Scenario: E-pošta je že registrirana
  Given račun z vpisano e-pošto že obstaja
  When tapnem »Registracija«
  Then se izpiše »Ta e-poštni naslov je že registriran.«

Scenario: Prekratko geslo
  Given vnesem geslo s 5 znaki
  When tapnem »Registracija«
  Then se pod poljem izpiše »Geslo mora imeti vsaj 6 znakov«
```

### US-02: Prijava in odjava

**Kot** registriran uporabnik **želim** se prijaviti in odjaviti, **da** dostopam do svojih podatkov in jih zaščitim.

**Prioriteta:** Must

```gherkin
Scenario: Uspešna prijava in ohranitev seje
  Given imam račun in sem na zaslonu Prijava
  When vnesem pravilno e-pošto in geslo ter tapnem »Prijava«
  Then se odpre domači zaslon glede na mojo vlogo, po ponovnem zagonu aplikacije pa ostanem prijavljen

Scenario: Napačno geslo
  Given imam račun
  When vnesem napačno geslo
  Then se izpiše »Napačen e-poštni naslov ali geslo.« in ostanem na zaslonu Prijava

Scenario: Odjava
  Given sem prijavljen
  When tapnem ikono za odjavo
  Then se odpre zaslon Prijava
```

### US-03: Brskanje po kategorijah

**Kot** stranka **želim** videti izvajalce izbrane vrste, **da** hitro najdem pravega mojstra.

**Prioriteta:** Must

```gherkin
Scenario: Seznam izvajalcev kategorije
  Given sem na domačem zaslonu stranke
  When tapnem kategorijo »Električar«
  Then se prikaže seznam izvajalcev te kategorije, najprej sponzorirani, nato razvrščeni po oceni od najvišje

Scenario: Kategorija brez izvajalcev
  Given v kategoriji ni nobenega izvajalca
  When jo tapnem
  Then se izpiše »Ni najdenih izvajalcev.«
```

### US-04: Iskanje izvajalcev

**Kot** stranka **želim** iskati po imenu, kraju ali opisu, **da** najdem izvajalca, ki ga poznam ali ga potrebujem v svojem kraju.

**Prioriteta:** Must

```gherkin
Scenario: Iskanje po besedi
  Given sem na domačem zaslonu stranke
  When v iskalno vrstico vpišem »Maribor« in potrdim
  Then se prikažejo izvajalci, katerih ime, kraj, opis ali kategorija vsebuje to besedo (ne glede na velike in male črke)

Scenario: Ni zadetkov
  Given sem na seznamu izvajalcev
  When vpišem besedo, ki je noben izvajalec nima
  Then se izpiše »Ni najdenih izvajalcev.«
```

### US-05: Ogled profila izvajalca

**Kot** stranka **želim** videti podatke, izdelke in ocene izvajalca, **da** se odločim, ali mu zaupam.

**Prioriteta:** Must

```gherkin
Scenario: Podrobnosti izvajalca
  Given sem na seznamu izvajalcev
  When tapnem izvajalca
  Then vidim ime podjetja, s.p. ali d.o.o., povprečno oceno in število ocen, kraj, kategorije, opis, galerijo »Naši izdelki« in seznam ocen z imenom stranke, zvezdicami in datumom

Scenario: Izvajalec brez ocen in slik
  Given izvajalec nima ocen ne slik
  When odprem njegov profil
  Then se izpiše »Še brez ocen«, »Izvajalec še nima ocen.« in »Izvajalec še ni dodal slik.«
```

### US-06: Oddaja povpraševanja

**Kot** stranka **želim** opisati delo in ga poslati izvajalcem, **da** prejmem ponudbe.

**Prioriteta:** Must

```gherkin
Scenario: Javno povpraševanje
  Given sem prijavljena stranka
  When tapnem »Novo povpraševanje«, izberem kategorijo, vpišem naslov, opis in kraj ter tapnem »Oddaj povpraševanje«
  Then se izpiše »Povpraševanje je bilo oddano.«, povpraševanje se pokaže v »Moja povpraševanja« s statusom »Odprto« in ga vidijo izvajalci te kategorije

Scenario: Direktno povpraševanje
  Given sem na profilu izvajalca
  When tapnem »Oddaj povpraševanje« in ga oddam
  Then ga vidi samo ta izvajalec, kraj pa je predizpolnjen iz mojega profila

Scenario: Manjkajoči podatki
  Given nisem izbral kategorije
  When tapnem »Oddaj povpraševanje«
  Then se izpiše »Izberi kategorijo storitve.«, pri praznem naslovu, opisu ali kraju pa »To polje je obvezno«
```

### US-07: Slike pri povpraševanju

**Kot** stranka **želim** dodati slike stanja ali primere, kako bi si želel imeti, **da** izvajalec bolje oceni delo.

**Prioriteta:** Should

```gherkin
Scenario: Dodajanje slik
  Given pišem novo povpraševanje
  When tapnem ikono za dodajanje, izberem »Izberi iz galerije« ali »Poslikaj« in izberem do 4 slike
  Then se slike pomanjšajo na največ 1024 px, prikažejo kot sličice in so po oddaji vidne stranki in izvajalcu na podrobnostih povpraševanja

Scenario: Prevelika slika
  Given je slika po stiskanju večja od 700 KB
  When jo izberem
  Then se ne doda in izpiše se »‹n› slik je prevelikih in jih nisem dodal.«

Scenario: Zavrnjen dostop do kamere
  Given sem zavrnil dovoljenje za kamero
  When izberem »Poslikaj«
  Then se izpiše sporočilo o napaki pri izbiri slike, slike iz galerije pa lahko še vedno dodam
```

### US-08: Prejem povpraševanj

**Kot** izvajalec **želim** videti povpraševanja, ki ustrezajo moji dejavnosti, **da** pošljem ponudbe.

**Prioriteta:** Must

```gherkin
Scenario: Seznam povpraševanj
  Given sem prijavljen izvajalec s kategorijama »Električar« in »Mizar«
  When odprem zavihek »Povpraševanja«
  Then vidim odprta javna povpraševanja teh dveh kategorij in direktna povpraševanja, poslana meni, od najnovejšega

Scenario: Ni povpraševanj
  Given ni odprtih povpraševanj za moje kategorije
  When odprem zavihek »Povpraševanja«
  Then se izpiše »Trenutno ni novih povpraševanj za tvoje kategorije.«
```

### US-09: Pošiljanje ponudbe

**Kot** izvajalec **želim** poslati ponudbo z ceno in rokom, **da** dobim delo.

**Prioriteta:** Must

```gherkin
Scenario: Uspešna ponudba
  Given sem odprl povpraševanje, na katerega še nisem odgovoril
  When vnesem ceno 250, čas 3 dni, sporočilo in tapnem »Pošlji ponudbo«
  Then se izpiše »Ponudba je poslana.« in v zavihku »Moje ponudbe« se pokaže s statusom »Čaka na odgovor«

Scenario: Neveljaven vnos
  Given sem na obrazcu za ponudbo
  When vnesem ceno 0 ali pustim polje za dni prazno
  Then se izpiše »Vnesi veljavno ceno« oziroma »Vnesi število dni« in ponudba se ne pošlje

Scenario: Druga ponudba na isto povpraševanje
  Given sem na to povpraševanje že poslal ponudbo
  When ga ponovno odprem
  Then se namesto obrazca izpiše »Ponudbo si že poslal.«
```

### US-10: Primerjava in sprejem ponudbe

**Kot** stranka **želim** primerjati ponudbe in izbrati eno, **da** naročim delo pri izvajalcu, ki mi najbolj ustreza.

**Prioriteta:** Must

```gherkin
Scenario: Sprejem ponudbe
  Given je moje povpraševanje odprto in ima več ponudb
  When odprem povpraševanje, vidim ponudbe od najcenejše in pri eni tapnem »Sprejmi ponudbo« ter potrdim »Sprejmi«
  Then se izpiše »Ponudba je bila sprejeta.«, izbrana ponudba dobi status »Sprejeto«, ostale »Zavrnjeno«, povpraševanje pa »Sprejeto«

Scenario: Preklic potrditve
  Given se je odprlo okno »Sprejmi ponudbo?«
  When tapnem »Prekliči«
  Then se statusi ne spremenijo

Scenario: Še ni ponudb
  Given povpraševanje nima ponudb
  When ga odprem
  Then se izpiše »Ponudb še ni. Izvajalci bodo kmalu odgovorili.«
```

### US-11: Ocena izvajalca po končanem delu

**Kot** stranka **želim** oceniti izvajalca, ko je delo res končano, **da** ocene odražajo opravljeno delo.

**Prioriteta:** Should

```gherkin
Scenario: Oddaja ocene po končanem delu
  Given je izvajalec označil delo kot končano in ima povpraševanje status »Delo končano«
  When tapnem »Oceni izvajalca«, izberem 4 zvezdice, vpišem komentar in tapnem »Oddaj oceno«
  Then se izpiše »Hvala za oceno!«, povpraševanje dobi status »Zaključeno«, pokaže se moja ocena, povprečje izvajalca pa se posodobi in ocena se pokaže na njegovem profilu

Scenario: Ocena pred koncem dela
  Given je ponudba sprejeta, izvajalec pa dela še ni označil kot končanega
  When odprem povpraševanje
  Then gumba za ocenjevanje ni, izpiše se »Ko izvajalec označi delo kot končano, ga boš lahko ocenil.«, varnostna pravila pa zavrnejo tudi poskus oddaje ocene mimo vmesnika

Scenario: Preklic ocene
  Given se je odprlo okno »Oceni izvajalca«
  When tapnem »Prekliči«
  Then povpraševanje ostane v statusu »Delo končano« in ocena se ne shrani

Scenario: Druga ocena za isto povpraševanje
  Given je povpraševanje že zaključeno
  When ga odprem
  Then gumb za ocenjevanje ni prikazan, ker je dovoljena le ena ocena na povpraševanje
```

### US-12: Urejanje profila

**Kot** uporabnik **želim** spremeniti svoje podatke, **da** so ažurni.

**Prioriteta:** Should

```gherkin
Scenario: Sprememba podatkov stranke
  Given sem na zaslonu »Moj profil«
  When spremenim telefon in tapnem »Shrani spremembe«
  Then se izpiše »Profil je shranjen.« in sprememba je trajna

Scenario: Sprememba podatkov izvajalca
  Given sem prijavljen izvajalec
  When spremenim ime podjetja, kategorije, območja delovanja in opis ter shranim
  Then se spremembe pokažejo na seznamih in v iskanju izvajalcev

Scenario: Neveljavni podatki
  Given pustim ime prazno ali odznačim vse kategorije izvajalca
  When tapnem »Shrani spremembe«
  Then se izpiše »To polje je obvezno« oziroma »Izberi vsaj eno kategorijo.« in nič se ne shrani
```

### US-13: Galerija izdelkov izvajalca

**Kot** izvajalec **želim** pokazati slike opravljenih del, **da** pridobim zaupanje strank.

**Prioriteta:** Should

```gherkin
Scenario: Dodajanje in ogled slik
  Given sem na zaslonu »Moj profil« kot izvajalec
  When tapnem »Dodaj« in izberem slike
  Then se prikažejo v razdelku »Naši izdelki« in so vidne strankam na mojem profilu, tap na sliko pa jo odpre čez cel zaslon

Scenario: Brisanje slike
  Given imam v galeriji sliko
  When tapnem križec in potrdim »Izbriši«
  Then se slika odstrani

Scenario: Prazna galerija
  Given nisem dodal nobene slike
  When odprem profil
  Then se izpiše »Še nisi dodal nobene slike.«
```

### US-14: Svetel in temen videz

**Kot** uporabnik **želim** izbrati svetel ali temen videz, **da** mi je aplikacija prijetna v različnih razmerah.

**Prioriteta:** Could

```gherkin
Scenario: Preklop na temen videz
  Given sem v profilu pod »Videz«
  When izberem »Temno«
  Then se aplikacija takoj prikaže v temnih barvah, izbira pa ostane tudi po ponovnem zagonu

Scenario: Sistemska nastavitev
  Given izberem »Sistem«
  When na telefonu preklopim med svetlim in temnim načinom
  Then aplikacija sledi nastavitvi telefona
```

### US-15: Sponzorirani izvajalci

**Kot** administrator **želim** označiti izvajalce kot sponzorirane, **da** so bolj vidni.

**Prioriteta:** Could

```gherkin
Scenario: Prikaz sponzoriranega izvajalca
  Given je v Firestoreju pri izvajalcu polje isSponsored nastavljeno na true
  When stranka odpre domači zaslon ali seznam izvajalcev
  Then je izvajalec v razdelku »Sponzorirani izvajalci« z zvezdico in na vrhu seznamov

Scenario: Brez sponzoriranih
  Given noben izvajalec ni sponzoriran
  When stranka odpre domači zaslon
  Then se izpiše »Trenutno ni sponzoriranih izvajalcev.«

Scenario: Izvajalec poskusi sam postati sponzoriran
  Given sem prijavljen izvajalec
  When aplikacija poskusi spremeniti polje isSponsored na mojem profilu
  Then varnostna pravila Firestorea zavrnejo spremembo
```

### US-16: Sprememba gesla

**Kot** uporabnik **želim** prejeti povezavo za spremembo gesla, **da** lahko nastavim novo geslo.

**Prioriteta:** Could

```gherkin
Scenario: Pošiljanje povezave
  Given sem na zaslonu »Moj profil«
  When tapnem »Spremeni geslo (pošlji povezavo)«
  Then se izpiše »Povezava za spremembo gesla je poslana na ‹e-pošta›.«

Scenario: Brez povezave
  Given telefon nima internetne povezave
  When tapnem isti gumb
  Then se izpiše sporočilo o napaki in povezava se ne pošlje
```

### US-17: Pozabljeno geslo

**Kot** uporabnik, ki je pozabil geslo, **želim** na prijavnem zaslonu zahtevati povezavo za novo geslo, **da** se lahko spet prijavim.

**Prioriteta:** Should

```gherkin
Scenario: Pošiljanje povezave za ponastavitev
  Given sem na zaslonu Prijava in ne vem gesla
  When tapnem »Pozabljeno geslo?«, vnesem e-pošto računa in tapnem »Pošlji povezavo«
  Then se izpiše »Če račun s tem naslovom obstaja, smo poslali povezavo za spremembo gesla. Preveri tudi mapo z neželeno pošto.«, na e-pošto prispe povezava, po nastavitvi novega gesla pa se z njim lahko prijavim

Scenario: Predizpolnjena e-pošta
  Given sem v polje E-pošta na prijavnem zaslonu že vpisal naslov
  When tapnem »Pozabljeno geslo?«
  Then je ta naslov že vpisan v pogovornem oknu

Scenario: Neveljaven naslov
  Given se je odprlo okno »Pozabljeno geslo«
  When vnesem besedilo brez znaka @ ali pustim polje prazno in tapnem »Pošlji povezavo«
  Then se izpiše »Vnesi veljaven e-poštni naslov.« in povezava se ne pošlje

Scenario: Račun ne obstaja
  Given vnesem naslov, ki nima računa
  When tapnem »Pošlji povezavo«
  Then se izpiše isto sporočilo kot pri obstoječem računu, da ni mogoče ugotoviti, kdo je registriran

Scenario: Brez povezave
  Given telefon nima internetne povezave
  When tapnem »Pošlji povezavo«
  Then se izpiše »Ni internetne povezave.«
```

### US-18: Podatki stranke po sprejemu ponudbe

**Kot** izvajalec **želim** po sprejemu moje ponudbe videti podatke stranke, **da** se z njo dogovorim o izvedbi dela.

**Prioriteta:** Must

```gherkin
Scenario: Ogled sprejetega dela
  Given je stranka sprejela mojo ponudbo
  When odprem zavihek »Dela« in tapnem delo
  Then vidim naslov, opis, slike, dogovorjeno ceno in rok ter podatke stranke (ime in priimek, telefon, e-pošta, kraj), telefon in e-pošto pa lahko kopiram

Scenario: Ponudba še ni sprejeta
  Given moja ponudba čaka na odgovor ali je zavrnjena
  When odprem zavihek »Ponudbe«
  Then podatkov stranke ne vidim, delo pa se v zavihku »Dela« pojavi šele po sprejemu

Scenario: Ni sprejetih del
  Given nobena moja ponudba ni sprejeta
  When odprem zavihek »Dela«
  Then se izpiše »Še nimaš sprejetih del. Ko stranka sprejme tvojo ponudbo, se delo pojavi tukaj.«
```

### US-19: Označitev dela kot končanega

**Kot** izvajalec **želim** označiti, da je delo končano, **da** ga stranka lahko oceni.

**Prioriteta:** Must

```gherkin
Scenario: Delo je končano
  Given je moja ponudba sprejeta in ima povpraševanje status »Sprejeto«
  When odprem delo, tapnem »Označi delo kot končano« in potrdim »Označi kot končano«
  Then se izpiše »Delo je označeno kot končano. Stranka ga lahko zdaj oceni.«, status se spremeni v »Delo končano« in pri izvajalcu se pokaže »Čakaš, da te stranka oceni.«

Scenario: Preklic
  Given se je odprlo okno »Označim delo kot končano?«
  When tapnem »Prekliči«
  Then se status ne spremeni

Scenario: Tuj izvajalec
  Given sem izvajalec, katerega ponudba ni bila sprejeta
  When poskusim spremeniti status tega povpraševanja
  Then varnostna pravila Firestorea zavrnejo spremembo

Scenario: Po oceni stranke
  Given je stranka delo ocenila
  When odprem delo
  Then vidim oceno stranke (zvezdice in komentar), gumba za označitev pa ni več
```

### Won't (zavestno izpuščeno)

- **Plačila prek aplikacije:** za osnovni poslovni proces niso potrebna, dogovor o plačilu poteka med stranko in izvajalcem.
- **Klepet in potisna obvestila:** zahtevata dodatno infrastrukturo (Cloud Functions, APNs), ki presega obseg seminarja.
- **Preklic povpraševanja in urejanje ponudbe:** ni v obsegu prve različice, status povpraševanja se spreminja samo naprej (odprto → sprejeto → zaključeno).
- **Preverjanje podjetij in administratorski vmesnik:** sponzorstvo se nastavi ročno v Firebase konzoli.
- **Zemljevid in lokacija naprave:** kraj se vpiše ročno, zato aplikacija ne potrebuje dovoljenja za lokacijo.
- **Android:** razvoj in testiranje sta potekala na iPhonu.

---

## 3. Nefunkcionalne zahteve

| Oznaka | Kategorija | Zahteva | Kako preverimo |
|---|---|---|---|
| NFR-01 | Zmogljivost | Po tapu na kategorijo se seznam do 50 izvajalcev prikaže v manj kot 1 s na Wi-Fi povezavi. | Ročni test na iPhonu (model iPhone 15 plus) s štoparico, 3 ponovitve. |
| NFR-02 | Zmogljivost | Vsaka naložena slika je po stiskanju največ 1024 px široka in največ 700 KB. Večje aplikacija zavrne. | Branje kode (`pickImages`) in test z veliko sliko. |
| NFR-03 | Varnost (MASVS-AUTH) | Avtentikacijo opravlja Firebase Authentication. Geslo ima vsaj 6 znakov in ni shranjeno v Firestoreju. | Pregled zbirke `users` v konzoli (ni polja za geslo), poskus registracije s 5 znaki. |
| NFR-04 | Varnost (MASVS-NETWORK) | Vsa komunikacija s Firebase poteka šifrirano (TLS prek uradnih SDK-jev), aplikacija ne uporablja lastnih nešifriranih povezav. | Pregled uporabljenih paketov in kode (ni neposrednih http klicev). |
| NFR-05 | Varnost (avtorizacija) | Firestore varnostna pravila (`firestore.rules`) zagotavljajo: dostop samo prijavljenim, ponudbo vidita le stranka in izvajalec, vloge po registraciji ni mogoče spremeniti, izvajalec ne more spremeniti ocene in sponzorstva, ocena je 1 do 5, samo ena na povpraševanje in mogoča šele, ko je izvajalec označil delo kot končano. Status povpraševanja se sme spreminjati samo po vrsti (odprto → sprejeto → delo končano → zaključeno) in samo ustreznemu uporabniku. | Ročni test z dvema računoma in Rules Playground v Firebase konzoli. |
| NFR-06 | Zanesljivost | Registracija, sprejem ponudbe in oddaja ocene so atomarne operacije (batch oziroma transakcija): izvedejo se v celoti ali nič. | Branje kode in test: pri napaki se stanje ne spremeni. |
| NFR-07 | Zanesljivost | Brez povezave prijava in registracija javita »Ni internetne povezave.«. Že naloženi podatki se berejo iz predpomnilnika Firestore SDK. Pisanje brez povezave ni zajamčeno (glej 3.2). | Ročni test v letalskem načinu. |
| NFR-08 | Dostopnost | Dotikalne površine so velike vsaj 40 × 40 pt (zvezdice pri oceni 40 × 40 pt, gumbi in polja Material 3 privzeto 48 dp). Aplikacija je berljiva v svetlem in temnem načinu. | Ročni pregled vseh zaslonov v obeh načinih. |
| NFR-09 | Združljivost | Aplikacija je testirana na iOS 27.2 (iPhone, model iPhone 15 plus). Android ni testiran. | Zagon na napravi z `flutter run`. |
| NFR-10 | Uporabnost | Vsa besedila v vmesniku so v slovenščini, napake so izpisane v razumljivih sporočilih (ne kot tehnične kode), kjer je to mogoče. | Ročni pregled sporočil po scenarijih iz razdelka 2. |

### 3.1 Osebni podatki in dovoljenja

| Podatek ali dovoljenje | Zakaj ga potrebujemo | Kdaj ga zahtevamo | Kje je shranjen |
|---|---|---|---|
| Ime in priimek | Prikaz v ocenah in pozdravu | Ob registraciji | Firestore, zbirka `users` |
| E-pošta | Prijava in pošiljanje povezave za geslo | Ob registraciji | Firebase Authentication in `users` |
| Geslo | Prijava | Ob registraciji | Samo Firebase Authentication (zgoščeno, aplikacija ga ne vidi) |
| Telefon | Stik med stranko in izvajalcem | Ob registraciji | Firestore, `users` |
| Kraj | Iskanje in predizpolnitev povpraševanja | Ob registraciji | Firestore, `users` (pri izvajalcu tudi `providers`) |
| Podatki podjetja (ime, vrsta, kategorije, opis, območja) | Predstavitev izvajalca | Ob registraciji izvajalca | Firestore, `providers` |
| Besedilo povpraševanj, ponudb in ocen | Delovanje tržnice | Ob oddaji | Firestore, `requests`, `offers`, `reviews` |
| Fotografije | Slike idej, stanja in izdelkov | Ko uporabnik tapne dodajanje slik | Firestore, `images` (stisnjeni zapis base64) |
| Kamera (`NSCameraUsageDescription`) | Slikanje za povpraševanje ali galerijo | Ob izbiri »Poslikaj« | Slika se shrani šele ob oddaji |
| Fotografije (`NSPhotoLibraryUsageDescription`) | Izbira obstoječih slik | Ob izbiri »Izberi iz galerije« (na novejšem iOS izbira poteka prek sistemskega izbirnika) | Enako kot zgoraj |
| Izbira videza | Svetel, temen ali sistemski način | Ob izbiri v profilu | Lokalno na napravi (`shared_preferences`) |

Lokacije naprave aplikacija ne zbira, zato dovoljenja zanjo ne zahteva.

### 3.2 Znane omejitve

- **Slike v Firestoreju:** shranjene so kot stisnjen base64 v dokumentih (omejitev 1 MB na dokument), ne v Firebase Storage, ker ta za nove projekte zahteva plačljiv paket. Za produkcijo bi slike prenesli v Storage.
- **Povprečno oceno izvajalca posodobi aplikacija (stranka) v transakciji,** ne strežnik. Pravilna rešitev je Cloud Function, ki zahteva plačljiv paket Firebase.
- **Osebni podatki uporabnikov** (ime, e-pošta, telefon) so berljivi za vse prijavljene uporabnike, ker aplikacija iz zbirke `users` bere imena v ocenah. Boljša zasnova bi ločila javni in zasebni profil.
- **Kontaktni podatki stranke** so izvajalcu prikazani šele po sprejemu ponudbe (to zagotavlja aplikacija), vendar jih pravila Firestorea ne skrivajo pred drugimi prijavljenimi uporabniki, ker so v zbirki `users` berljivi za vse prijavljene.
- **Pisanje brez povezave:** Firestore SDK shrani operacijo v čakalno vrsto, vendar uporabniški vmesnik čaka na potrditev strežnika, zato se gumb lahko dolgo vrti. Transakcije (ocena) brez povezave ne uspejo.
- **Delni neuspeh registracije:** če se račun v Firebase Authentication ustvari, zapis v Firestore pa ne uspe, ostane račun brez profila.
- **Razvojni podpis aplikacije** z brezplačnim Apple ID velja 7 dni, zato je pred predstavitvijo potrebna ponovna namestitev iz računalnika.

---

## 4. Uporabniški vmesnik

### 4.1 Tok zaslonov

```mermaid
flowchart LR
    P["Prijava / Registracija"] -->|"stranka"| DS["Domov stranke"]
    P -->|"izvajalec"| DI["Domov izvajalca"]
    DS -->|"kategorija ali iskanje"| SI["Seznam izvajalcev"]
    DS -->|"sponzoriran izvajalec"| PI["Podrobnosti izvajalca"]
    SI -->|"tap na izvajalca"| PI
    PI -->|"Oddaj povpraševanje"| NP["Novo povpraševanje"]
    DS -->|"Novo povpraševanje"| NP
    DS -->|"Moja povpraševanja"| MP["Moja povpraševanja"]
    MP -->|"tap na povpraševanje"| PP["Podrobnosti povpraševanja"]
    DI -->|"tap na povpraševanje"| PO["Pošlji ponudbo"]
    DI -->|"zavihek Dela"| PD["Podrobnosti dela"]
    DS -->|"ikona profila"| PR["Moj profil"]
    DI -->|"ikona profila"| PR
    PR -->|"odjava"| P
```

### 4.2 Zasloni

#### Prijava / Registracija

<img src="img/prijava.png" alt="Prijava" width="250">

Preklop med prijavo in registracijo, povezava »Pozabljeno geslo?« pri prijavi, pri registraciji izbira vloge (stranka ali izvajalec) in dodatna polja za izvajalca. **Pokriva:** US-01, US-02, US-17

#### Domov stranke

<img src="img/domov-stranke.png" alt="Domov stranke" width="250">

Pozdrav, iskalna vrstica, mreža 15 kategorij in sponzorirani izvajalci. Gumb »Novo povpraševanje« in ikona seznama za »Moja povpraševanja«. **Pokriva:** US-03, US-04, US-15

#### Seznam izvajalcev

<img src="img/seznam-izvajalcev.png" alt="Seznam izvajalcev" width="250">

Kartice izvajalcev z imenom, kategorijami, krajem in oceno, iskalno polje. **Pokriva:** US-03, US-04, US-15

#### Podrobnosti izvajalca

<img src="img/podrobnosti-izvajalca.png" alt="Podrobnosti izvajalca" width="250">

Podatki o podjetju, gumb »Oddaj povpraševanje«, galerija izdelkov in ocene. **Pokriva:** US-05, US-06, US-13

#### Novo povpraševanje

<img src="img/novo-povprasevanje.png" alt="Novo povpraševanje" width="250">

Izbira kategorije, naslov, opis, kraj, neobvezen proračun in do 4 slike. **Pokriva:** US-06, US-07

#### Moja povpraševanja

<img src="img/moja-povprasevanja.png" alt="Moja povpraševanja" width="250">

Seznam povpraševanj stranke z oznako statusa. **Pokriva:** US-06, US-10

#### Podrobnosti povpraševanja (stranka)

<img src="img/podrobnosti-povprasevanja.png" alt="Podrobnosti povpraševanja" width="250">

Opis, slike, prejete ponudbe od najcenejše, gumb »Sprejmi ponudbo«, po končanem delu izvajalca gumb »Oceni izvajalca« ter prikaz oddane ocene. **Pokriva:** US-07, US-10, US-11

#### Domov izvajalca

<img src="img/domov-izvajalca.png" alt="Domov izvajalca" width="250">

Zavihki »Povpraševanja« (ustrezna odprta povpraševanja), »Ponudbe« (poslane ponudbe s statusom) in »Dela« (sprejeta dela s statusom). **Pokriva:** US-08, US-09, US-18

#### Pošlji ponudbo

<img src="img/poslji-ponudbo.png" alt="Pošlji ponudbo" width="250">

Podrobnosti povpraševanja s slikami stranke in obrazec za ceno, čas in sporočilo. **Pokriva:** US-09

#### Podrobnosti dela (izvajalec)

<img src="img/podrobnosti-dela.png" alt="Podrobnosti dela" width="250">

Opis in slike povpraševanja, dogovorjena ponudba, podatki stranke s kopiranjem telefona in e-pošte ter gumb »Označi delo kot končano«. **Pokriva:** US-18, US-19

#### Moj profil

<img src="img/moj-profil.png" alt="Moj profil" width="250">

Urejanje osebnih podatkov in podatkov podjetja, galerija izdelkov, izbira videza, pošiljanje povezave za geslo in odjava. **Pokriva:** US-12, US-13, US-14, US-16

---

## 5. Arhitektura

### 5.1 Kontekst (C4, raven 1)

```mermaid
flowchart TB
    S([Stranka]) -->|"išče izvajalce, oddaja povpraševanja, sprejme ponudbo, ocenjuje"| APP["Rabim mojstra<br/>mobilna aplikacija"]
    I([Izvajalec]) -->|"ureja profil in izdelke, pošilja ponudbe"| APP
    A([Administrator]) -->|"označi sponzorirane izvajalce"| CON["Firebase konzola"]
    APP -->|"prijava, registracija"| AUTH["Firebase Authentication"]
    APP -->|"branje in pisanje podatkov"| FS["Cloud Firestore"]
    CON --> FS
```

### 5.2 Vsebniki (C4, raven 2)

Aplikacija nima lastnega strežnika. Poslovna logika je v aplikaciji, podatke in avtentikacijo zagotavlja Firebase, dostop do podatkov pa nadzirajo varnostna pravila Firestorea.

```mermaid
flowchart LR
    APP["Rabim mojstra<br/>Flutter, iOS"] -->|"TLS, Firebase SDK"| AUTH["Firebase Authentication"]
    APP -->|"TLS, Firebase SDK"| FS[("Cloud Firestore")]
    RULES["Varnostna pravila<br/>firestore.rules"] -.->|"nadzirajo dostop"| FS
    APP --> LDB[("shared_preferences<br/>izbira videza")]
    APP --> CACHE[("Predpomnilnik Firestore SDK<br/>na napravi")]
```

### 5.3 Plasti aplikacije

Aplikacija ima zaradi obsega (en razvijalec) vso kodo v eni datoteki `lib/main.dart`, logično pa je razdeljena na modele, zaslone in dostop do podatkov. Ločenih plasti ViewModel in repozitorij ni. Zasloni (`StatelessWidget`, `StatefulWidget`) berejo podatke neposredno iz Firebase SDK prek `StreamBuilder` (seznami se osvežujejo sproti) in pišejo z operacijami `set`, `update`, `batch` in `runTransaction`. Modeli `UserModel`, `ProviderModel`, `RequestModel`, `OfferModel` in `ReviewModel` pretvarjajo dokumente v objekte (`fromMap`, `toMap`). Izbira videza je v `ValueNotifier`, shranjena pa s `shared_preferences`. Uporabljeni paketi: `firebase_core`, `firebase_auth`, `cloud_firestore`, `image_picker`, `shared_preferences`. Nadgradnja bi bila ločitev dostopa do podatkov v repozitorije.

```mermaid
flowchart LR
    UI["Zasloni<br/>StatelessWidget / StatefulWidget"] --> ST["Stanje<br/>StreamBuilder, setState, ValueNotifier"]
    ST --> M["Modeli<br/>UserModel, ProviderModel, RequestModel,<br/>OfferModel, ReviewModel"]
    M --> N[("Cloud Firestore<br/>Firebase Authentication")]
    ST --> L[("shared_preferences<br/>izbira videza")]
```

---

## 6. Podatkovni model

Podatki so v dokumentni bazi Cloud Firestore v šestih zbirkah. ID dokumentov v `users` in `providers` je enak uid iz Firebase Authentication.

```mermaid
erDiagram
    USERS ||--o| PROVIDERS : "izvajalec ima profil podjetja"
    USERS ||--o{ REQUESTS : "stranka odda"
    REQUESTS ||--o{ OFFERS : "prejme"
    PROVIDERS ||--o{ OFFERS : "pošlje"
    REQUESTS ||--o| REVIEWS : "ima eno oceno"
    PROVIDERS ||--o{ REVIEWS : "je ocenjen"
    REQUESTS ||--o{ IMAGES : "slike idej"
    PROVIDERS ||--o{ IMAGES : "slike izdelkov"
    USERS {
        string id PK
        string name
        string email
        string phone
        string role
        string city
        timestamp createdAt
    }
    PROVIDERS {
        string id PK
        string companyName
        string businessType
        array categories
        string description
        string city
        array regions
        number avgRating
        number reviewCount
        bool isSponsored
        timestamp createdAt
    }
    REQUESTS {
        string id PK
        string customerId FK
        string category
        string title
        string description
        string city
        number budget
        string status
        string targetProviderId FK
        string acceptedOfferId FK
        timestamp createdAt
    }
    OFFERS {
        string id PK
        string requestId FK
        string providerId FK
        string customerId FK
        number price
        string message
        number estimatedDays
        string status
        timestamp createdAt
    }
    REVIEWS {
        string id PK
        string requestId FK
        string providerId FK
        string customerId FK
        number rating
        string comment
        timestamp createdAt
    }
    IMAGES {
        string id PK
        string ownerId FK
        string type
        string refId FK
        string data
        timestamp createdAt
    }
```

### users

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id (ID dokumenta) | string | da | uid iz Firebase Authentication |
| name | string | da | Ime in priimek |
| email | string | da | E-pošta |
| phone | string | da | Telefon |
| role | string | da | `customer` ali `provider` (po registraciji se ne spremeni) |
| city | string | da | Kraj |
| createdAt | timestamp | da | Čas registracije (strežniški) |

### providers

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id (ID dokumenta) | string | da | Enak uid kot v `users` |
| companyName | string | da | Ime podjetja ali s.p. |
| businessType | string | da | `sp` ali `doo` |
| categories | array | da | Ključi kategorij: `elektricar`, `vodovodar`, `pleskar`, `mizar`, `gradbenik`, `zidar`, `keramicar`, `parketar`, `krovec`, `ogrevanje`, `vrtnar`, `cistilec`, `selitve`, `kljucavnicar`, `servis` |
| description | string | ne | Opis storitev |
| city | string | da | Kraj delovanja |
| regions | array | ne | Območja delovanja |
| avgRating | number | da | Povprečna ocena, na začetku 0 |
| reviewCount | number | da | Število ocen, na začetku 0 |
| isSponsored | bool | da | Sponzorirana objava, na začetku `false` |
| createdAt | timestamp | da | Čas nastanka |

### requests

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id (ID dokumenta) | string | da | Samodejni ID |
| customerId | string | da | uid stranke |
| category | string | da | Kategorija storitve |
| title | string | da | Naslov |
| description | string | da | Opis dela |
| city | string | da | Kraj izvedbe |
| budget | number | ne | Okvirni proračun v € |
| status | string | da | `open`, `accepted`, `completed` (izvajalec je označil delo kot končano), `closed` (stranka je oddala oceno) |
| targetProviderId | string | ne | uid izvajalca pri direktnem povpraševanju |
| acceptedOfferId | string | ne | ID sprejete ponudbe |
| createdAt | timestamp | da | Čas oddaje |

### offers

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id (ID dokumenta) | string | da | `‹requestId›_‹providerId›`, zato je ena ponudba na izvajalca in povpraševanje |
| requestId | string | da | Povpraševanje |
| providerId | string | da | Izvajalec |
| customerId | string | da | Stranka (za poizvedbe in pravila) |
| price | number | da | Cena v € |
| message | string | ne | Sporočilo stranki |
| estimatedDays | number | da | Predviden čas v dneh |
| status | string | da | `pending`, `accepted`, `rejected` |
| createdAt | timestamp | da | Čas pošiljanja |

### reviews

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id (ID dokumenta) | string | da | Enak ID povpraševanja (ena ocena na povpraševanje) |
| requestId | string | da | Ocenjeno povpraševanje |
| providerId | string | da | Ocenjen izvajalec |
| customerId | string | da | Avtor ocene |
| rating | number | da | 1 do 5 |
| comment | string | ne | Komentar |
| createdAt | timestamp | da | Čas ocene |

### images

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id (ID dokumenta) | string | da | Samodejni ID |
| ownerId | string | da | uid lastnika slike |
| type | string | da | `request` (slike povpraševanja) ali `portfolio` (galerija izdelkov) |
| refId | string | da | ID povpraševanja ali izvajalca |
| data | string | da | Slika JPEG v zapisu base64 (največ približno 700 KB pred kodiranjem) |
| createdAt | timestamp | da | Čas dodajanja |

Primer dokumenta v zbirki `offers` (ID `Xk3a9_Pq7b2`):

```json
{
  "requestId": "Xk3a9",
  "providerId": "Pq7b2",
  "customerId": "Lm4c8",
  "price": 250.0,
  "message": "Pridem v petek, material je vključen.",
  "estimatedDays": 3,
  "status": "pending",
  "createdAt": "2026-12-14T10:15:00Z"
}
```

**Hramba:** vsi poslovni podatki so samo na strežniku Cloud Firestore, ki je glavni vir. Firestore SDK hrani na napravi predpomnilnik že prebranih podatkov. Izbira videza je samo na napravi. Ob hkratnem pisanju velja zadnji zapis. Operacije, ki spreminjajo več dokumentov (registracija, sprejem ponudbe, ocena), potekajo v batchu oziroma transakciji.

---

## 7. Zunanji vmesniki

Aplikacija nima lastnega strežnika, zato dokument `docs/openapi.yaml` ne obstaja. Uporablja dve Firebase storitvi prek uradnih SDK-jev (ne neposrednih HTTP klicev) in API-je naprave.

### 7.1 Firebase Authentication

| | |
|---|---|
| **Namen** | Registracija, prijava in ponastavitev gesla z e-pošto in geslom |
| **Dokumentacija** | https://firebase.google.com/docs/auth |
| **Avtentikacija** | Konfiguracija projekta v `firebase_options.dart` (ključi niso skrivnost, dostop varujejo pravila) |
| **Omejitve** | Kvote in zaščite pred zlorabo določa Firebase |

**Klici:**

```dart
FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
FirebaseAuth.instance.sendPasswordResetEmail(email: email);
FirebaseAuth.instance.signOut();
```

**Odgovor** (samo polja, ki jih uporabljamo): objekt `User` z `uid` (uporabljen kot ID dokumenta v `users` in `providers`) in `email`.

**Napake:**

| Koda | Sporočilo v aplikaciji |
|---|---|
| `invalid-email` | Neveljaven e-poštni naslov. |
| `user-not-found`, `wrong-password`, `invalid-credential` | Napačen e-poštni naslov ali geslo. |
| `email-already-in-use` | Ta e-poštni naslov je že registriran. |
| `weak-password` | Geslo je prešibko (vsaj 6 znakov). |
| `network-request-failed` | Ni internetne povezave. |
| druge | Napaka: ‹sporočilo storitve› |

### 7.2 Cloud Firestore

| | |
|---|---|
| **Namen** | Hramba in sinhronizacija vseh poslovnih podatkov |
| **Dokumentacija** | https://firebase.google.com/docs/firestore |
| **Avtentikacija** | Prijavljen uporabnik, dostop določa `firestore.rules` |
| **Omejitve** | Dokument največ 1 MB, zato so slike stisnjene |

**Glavne operacije:**

| Zaslon | Operacija |
|---|---|
| Seznam izvajalcev | `providers` z `where('categories', arrayContains: kategorija)`, poslušanje s `snapshots()` |
| Domov stranke | `providers` z `where('isSponsored', isEqualTo: true)` |
| Povpraševanja izvajalca | `requests` z `where('status', isEqualTo: 'open')`, filtriranje po kategorijah v aplikaciji |
| Ponudbe stranke | `offers` z `where('requestId', …)` in `where('customerId', isEqualTo: uid)` |
| Moje ponudbe | `offers` z `where('providerId', isEqualTo: uid)` |
| Slike | `images` z `where('refId', isEqualTo: id)` |
| Sprejem ponudbe | `batch`: `update` povpraševanja in vseh ponudb |
| Dela izvajalca | `offers` z `where('providerId', isEqualTo: uid)`, ponudbe s statusom `accepted` se izberejo v aplikaciji |
| Podatki stranke | `get` dokumenta `users/{customerId}` |
| Označitev dela kot končanega | `update` povpraševanja: `status = completed` |
| Ocena | `runTransaction`: branje izvajalca, `update` izvajalca, `set` ocene, `update` povpraševanja (`status = closed`) |

**Odgovor** (primer dokumenta v `providers`, samo uporabljena polja):

```json
{
  "companyName": "Elektro Novak s.p.",
  "businessType": "sp",
  "categories": ["elektricar"],
  "city": "Ljubljana",
  "avgRating": 4.5,
  "reviewCount": 12,
  "isSponsored": false
}
```

**Napake:** `permission-denied` (pravila zavrnejo operacijo) in izguba povezave. Aplikacija ju pokaže kot »Napaka: ‹sporočilo›«, pri seznamih namesto vsebine. Pri neuspeli operaciji se stanje ne spremeni, uporabnik pa lahko poskusi znova.

### API-ji naprave

| API | Dovoljenje | Za kaj |
|---|---|---|
| Kamera (paket `image_picker`) | `NSCameraUsageDescription` | Slikanje za povpraševanje ali galerijo izdelkov |
| Izbirnik fotografij (paket `image_picker`) | `NSPhotoLibraryUsageDescription` | Izbira obstoječih slik |
| Lokalna shramba (paket `shared_preferences`) | brez | Shranjevanje izbire videza |

---

## 8. Dinamika

### 8.1 Registracija izvajalca

```mermaid
sequenceDiagram
    actor U as Izvajalec
    participant A as Aplikacija
    participant AU as Firebase Authentication
    participant FS as Cloud Firestore
    U->>A: izpolni obrazec in tapne »Registracija«
    A->>A: preveri e-pošto, geslo in kategorije
    alt neveljaven vnos
        A-->>U: sporočilo ob polju ali »Izberi vsaj eno kategorijo storitev.«
    else veljaven vnos
        A->>AU: createUserWithEmailAndPassword
        alt račun ustvarjen
            AU-->>A: uid
            A->>FS: batch: users/{uid} in providers/{uid}
            FS-->>A: potrjeno
            A-->>U: domači zaslon izvajalca
        else napaka
            AU-->>A: email-already-in-use ali network-request-failed
            A-->>U: sporočilo o napaki
        end
    end
```

### 8.2 Povpraševanje in ponudba

```mermaid
sequenceDiagram
    actor S as Stranka
    participant A as Aplikacija
    participant FS as Cloud Firestore
    actor I as Izvajalec
    S->>A: izpolni povpraševanje, doda slike, tapne »Oddaj povpraševanje«
    A->>FS: batch: requests/{id} in images/*
    alt uspeh
        FS-->>A: potrjeno
        A-->>S: »Povpraševanje je bilo oddano.«
    else napaka (npr. permission-denied)
        FS-->>A: napaka
        A-->>S: »Napaka: ‹sporočilo›«
    end
    I->>A: odpre zavihek »Povpraševanja«
    A->>FS: poslušaj requests, status = open
    FS-->>A: seznam
    A-->>I: povpraševanja njegovih kategorij ali poslana njemu
    I->>A: vnese ceno in dni, tapne »Pošlji ponudbo«
    A->>FS: get offers/{requestId}_{providerId}
    alt ponudba že obstaja
        A-->>I: »Ponudbo si že poslal.«
    else ne obstaja
        A->>FS: set offers/{requestId}_{providerId}
        FS-->>A: potrjeno
        A-->>I: »Ponudba je poslana.«
    end
```

### 8.3 Sprejem ponudbe, končanje dela in ocena

```mermaid
sequenceDiagram
    actor S as Stranka
    participant A as Aplikacija
    participant FS as Cloud Firestore
    actor I as Izvajalec
    S->>A: odpre povpraševanje
    A->>FS: poslušaj offers (requestId, customerId)
    FS-->>A: ponudbe
    A-->>S: ponudbe od najcenejše
    S->>A: tapne »Sprejmi ponudbo« in potrdi
    A->>FS: batch: request = accepted, izbrana ponudba = accepted, ostale = rejected
    FS-->>A: potrjeno
    A-->>S: »Ponudba je bila sprejeta.«
    I->>A: odpre zavihek »Dela« in sprejeto delo
    A->>FS: get users/{customerId}
    FS-->>A: ime, telefon, e-pošta, kraj
    A-->>I: podatki stranke in dogovorjena ponudba
    I->>A: tapne »Označi delo kot končano« in potrdi
    A->>FS: update request: status = completed
    alt izvajalec je pravi (pravila)
        FS-->>A: potrjeno
        A-->>I: »Delo je označeno kot končano. Stranka ga lahko zdaj oceni.«
    else napaka (permission-denied)
        FS-->>A: napaka
        A-->>I: »Napaka: ‹sporočilo›«
    end
    S->>A: odpre povpraševanje (status »Delo končano«), izbere zvezdice in komentar
    A->>FS: get offers/{acceptedOfferId}, da dobi providerId
    A->>FS: transakcija: branje providers/{providerId}
    A->>FS: transakcija: izvajalec (avgRating, reviewCount), reviews/{requestId}, request = closed
    alt uspeh
        FS-->>A: potrjeno
        A-->>S: »Hvala za oceno!«
    else napaka
        FS-->>A: napaka, nič se ne zapiše
        A-->>S: »Napaka: ‹sporočilo›«
    end
```

### 8.4 Stanja: povpraševanje in ponudba

```mermaid
stateDiagram-v2
    [*] --> open : stranka odda povpraševanje
    open --> accepted : stranka sprejme ponudbo
    accepted --> completed : izvajalec označi delo kot končano
    completed --> closed : stranka odda oceno
    closed --> [*]
```

```mermaid
stateDiagram-v2
    [*] --> pending : izvajalec pošlje ponudbo
    pending --> accepted : stranka jo sprejme
    pending --> rejected : stranka sprejme drugo ponudbo
    accepted --> [*]
    rejected --> [*]
```

### 8.5 Algoritem: povprečna ocena izvajalca

- **Vhod:** trenutni `avgRating` (number, 0 do 5), `reviewCount` (celo število, 0 ali več) in nova ocena `rating` (celo število, 1 do 5).
- **Izhod:** novi `avgRating` (number) in `reviewCount + 1`.
- **Pravilo:** `novoPovprečje = (avgRating × reviewCount + rating) / (reviewCount + 1)`. Branje in pisanje potekata v isti transakciji, zato hkratni oddaji ocen ne povozita druga druge.
- **Robni primeri:** pri prvi oceni (`reviewCount = 0`) je novo povprečje enako oceni. Izvajalec brez ocen se prikaže kot »Še brez ocen«. Manjkajoči polji se obravnavata kot 0.
- **Primer:** `avgRating = 4,0`, `reviewCount = 3`, nova ocena 5 → `(4,0 × 3 + 5) / 4 = 4,25`, `reviewCount = 4`.

### 8.6 Algoritem: katera povpraševanja vidi izvajalec

- **Vhod:** seznam povpraševanj s `status = open`, `id` izvajalca in njegove `categories`.
- **Izhod:** seznam povpraševanj, razvrščen od najnovejšega.
- **Pravilo:** povpraševanje je prikazano, če je `targetProviderId == id izvajalca` ali če je `targetProviderId` prazen in `categories` izvajalca vsebuje `category` povpraševanja.
- **Robni primeri:** direktno povpraševanje je vidno izvajalcu tudi, če kategorija ni med njegovimi. Direktno povpraševanje drugega izvajalca ni vidno. Zaprta in sprejeta povpraševanja se ne prikažejo.
- **Primer:** izvajalec ima kategorijo »Mizar«. Javno povpraševanje »Električar« ni prikazano, javno »Mizar« je, direktno povpraševanje »Električar«, poslano njemu, prav tako.

### 8.7 Algoritem: razvrščanje seznama izvajalcev

- **Vhod:** izvajalci izbrane kategorije (`isSponsored`, `avgRating`) in iskalni niz.
- **Izhod:** filtriran in razvrščen seznam.
- **Pravilo:** ostanejo izvajalci, pri katerih ime, kraj, opis ali ime kategorije vsebuje iskani niz (brez razlikovanja velikih in malih črk). Razvrstitev: najprej sponzorirani, nato po `avgRating` padajoče.
- **Robni primeri:** prazen niz ne filtrira. Brez zadetkov se izpiše »Ni najdenih izvajalcev.«.
- **Primer:** A (ni sponzoriran, 4,5), B (sponzoriran, 3,0), C (ni sponzoriran, 4,8) → vrstni red B, C, A.

---

## 9. Sledljivost

| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 Registracija | Must | Prijava / Registracija | ročni test po scenarijih | narejeno |
| US-02 Prijava in odjava | Must | Prijava / Registracija, Domov | ročni test po scenarijih | narejeno |
| US-03 Brskanje po kategorijah | Must | Domov stranke, Seznam izvajalcev | ročni test po scenarijih | narejeno |
| US-04 Iskanje izvajalcev | Must | Domov stranke, Seznam izvajalcev | ročni test po scenarijih | narejeno |
| US-05 Ogled profila izvajalca | Must | Podrobnosti izvajalca | ročni test po scenarijih | narejeno |
| US-06 Oddaja povpraševanja | Must | Novo povpraševanje, Moja povpraševanja | ročni test po scenarijih | narejeno |
| US-07 Slike pri povpraševanju | Should | Novo povpraševanje, Podrobnosti povpraševanja | ročni test po scenarijih | narejeno |
| US-08 Prejem povpraševanj | Must | Domov izvajalca | ročni test po scenarijih | narejeno |
| US-09 Pošiljanje ponudbe | Must | Domov izvajalca, Pošlji ponudbo | ročni test po scenarijih | narejeno |
| US-10 Sprejem ponudbe | Must | Podrobnosti povpraševanja | ročni test po scenarijih | narejeno |
| US-11 Ocena izvajalca po končanem delu | Should | Podrobnosti povpraševanja, Podrobnosti izvajalca | ročni test po scenarijih | v delu |
| US-12 Urejanje profila | Should | Moj profil | ročni test po scenarijih | narejeno |
| US-13 Galerija izdelkov | Should | Moj profil, Podrobnosti izvajalca | ročni test po scenarijih | narejeno |
| US-14 Svetel in temen videz | Could | Moj profil | ročni test po scenarijih | narejeno |
| US-15 Sponzorirani izvajalci | Could | Domov stranke, Seznam izvajalcev | ročni test (polje v konzoli) | v delu |
| US-16 Sprememba gesla | Could | Moj profil | ročni test po scenarijih | v delu |
| US-17 Pozabljeno geslo | Should | Prijava / Registracija | ročni test po scenarijih | v delu |
| US-18 Podatki stranke po sprejemu ponudbe | Must | Domov izvajalca (Dela), Podrobnosti dela | ročni test po scenarijih | v delu |
| US-19 Označitev dela kot končanega | Must | Podrobnosti dela | ročni test po scenarijih | v delu |

---

## 10. Zgodovina sprememb

| Različica | Datum | Spremembe |
|---|---|---|
| 0.1 | 15. 12. 2026 | Prva različica specifikacije |
| 0.2 | 16. 12. 2026 | Dodana ponastavitev pozabljenega gesla na prijavnem zaslonu (US-17) |
| 0.3 | 17. 12. 2026 | Izvajalec po sprejemu vidi podatke stranke (US-18) in označi delo kot končano (US-19), ocena šele po končanem delu (US-11), nov status `completed`, 15 kategorij storitev |
| 1.0 | 21. 12. 2026 | Pregledane vse funkcionalnosti in "končna aplikacija" |